"""Expand the VSAC value sets the testing manifests list, at the versions they pin, for running the measures.

Usage, from the repo root (Python with a working certificate store, such as python.org's):

    py -3 scripts/fetch_vsac_expansions.py [--refresh] [--workers N]

The value sets and versions come from the testing manifests (build_testing_manifests.py,
input/resources/library/*TestingManifest.json): each `default-valueset-version` parameter of their contained
expansion parameters names a value set and its version, and the `system-version` parameters the code system
versions to expand with. The manifests list every value set the measures use, with every value set those
include, so each member of a grouping value set is expanded too.

Each value set is expanded by VSAC, `GET https://cts.nlm.nih.gov/fhir/ValueSet/<oid>/$expand` with
`valueSetVersion` and a `system-version` for each pinned code system, page by page (VSAC returns at most 1000
codes a page), so the expansion is complete. VSAC expands a grouping value set's members itself, at their
latest versions; the script warns when a member's latest version (from input/vocabulary/valueset-definitions,
see fetch_vsac_definitions.py) isn't the version the manifest pins.

Each expansion is saved as input/vocabulary/valueset/expansions/ValueSet-<oid>.json, where the VS Code CQL
extension finds it (the IG Publisher doesn't read subfolders of input/vocabulary/valueset). That folder is
ignored by git: VSAC content is licensed, so complete expansions aren't committed. An expansion already there
at the same value set version and code system versions isn't fetched again (--refresh fetches them all), and
files for value sets the manifests no longer list are removed.

The API key is read from the VSAC_API_KEY environment variable or the file ~/.vsac-api-key, and is sent only
to cts.nlm.nih.gov, as HTTP basic authentication with the user name `apikey`. It is never printed.
"""
import argparse
import base64
import concurrent.futures
import glob
import json
import os
import sys
import threading
import urllib.error
import urllib.parse
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fetch_vsac_definitions import api_key, VSAC, VSAC_PREFIX  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
OUT = os.path.join(ROOT, 'input', 'vocabulary', 'valueset', 'expansions')
DEFS = os.path.join(ROOT, 'input', 'vocabulary', 'valueset-definitions')
MANIFESTS = os.path.join(ROOT, 'input', 'resources', 'library', '*TestingManifest.json')
PAGE = 1000


def manifest_parameters():
    """({value set url: version}, [system-version canonicals], [problems], {unversioned value set urls}) from
    the testing manifests."""
    valuesets, systems, problems, unversioned = {}, {}, [], set()
    paths = sorted(glob.glob(MANIFESTS))
    if not paths:
        sys.exit('No testing manifests: run build_testing_manifests.py first')
    for path in paths:
        with open(path, encoding='utf-8') as f:
            library = json.load(f)
        ref = next((e['valueReference']['reference'] for e in library.get('extension', [])
                    if e['url'].endswith('/cqf-expansionParameters')), None)
        unversioned |= {ra['resource'] for ra in library.get('relatedArtifact', [])
                        if ra['type'] == 'depends-on' and '/ValueSet/' in ra['resource'] and '|' not in ra['resource']}
        params = next((c for c in library.get('contained', []) if ref == '#' + c.get('id', '')), {})
        for p in params.get('parameter', []):
            url, _, version = p.get('valueCanonical', '').partition('|')
            target = {'default-valueset-version': valuesets, 'system-version': systems}.get(p['name'])
            if target is None:
                continue
            if target.get(url, version) != version:
                problems.append(f'{url} is pinned at both {target[url]} and {version}')
            target[url] = version
    return valuesets, sorted(f'{s}|{v}' for s, v in systems.items()), problems, unversioned - set(valuesets)


def file_name(url):
    return f'ValueSet-{url.rsplit("/", 1)[-1]}.json'


def check_members(valuesets):
    """Warnings for grouping value set members whose latest VSAC version isn't the one the manifests pin."""
    index_path = os.path.join(DEFS, 'index.json')
    if not os.path.isfile(index_path):
        return ['no value set definitions: grouping value set members not checked (run fetch_vsac_definitions.py)']
    with open(index_path, encoding='utf-8') as f:
        index = json.load(f)
    out = []
    for url, entry in sorted(index.items()):
        if entry.get('includedBy') and url in valuesets and entry.get('version') != valuesets[url]:
            out.append(f'{url} is pinned at {valuesets[url]}, but VSAC expands it at {entry.get("version")} '
                       f'within {", ".join(entry["includedBy"])}')
    return out


class Expander:
    def __init__(self, key, systems, refresh):
        self.auth = 'Basic ' + base64.b64encode(f'apikey:{key}'.encode()).decode()
        self.systems = systems
        self.refresh = refresh
        self.lock = threading.Lock()
        self.fetched = self.cached = 0

    def request(self, oid, version, offset):
        query = urllib.parse.urlencode([('valueSetVersion', version)] + [('system-version', s) for s in self.systems]
                                       + [('count', PAGE), ('offset', offset)])
        request = urllib.request.Request(f'{VSAC}/ValueSet/{urllib.parse.quote(oid)}/$expand?{query}',
                                         headers={'Authorization': self.auth, 'Accept': 'application/fhir+json'})
        with urllib.request.urlopen(request, timeout=300) as response:
            return json.load(response)

    def used_parameters(self, version):
        return [{'name': 'valueSetVersion', 'valueString': version}] + [
            {'name': 'system-version', 'valueCanonical': s} for s in self.systems]

    def expand(self, item):
        """Expand (url, version) into the folder; None, or an error string."""
        url, version = item
        path = os.path.join(OUT, file_name(url))
        if os.path.isfile(path) and not self.refresh:
            with open(path, encoding='utf-8') as f:
                vs = json.load(f)
            if vs.get('version') == version and vs.get('expansion', {}).get('parameter') == \
                    self.used_parameters(version):
                with self.lock:
                    self.cached += 1
                return None
        oid = url.rsplit('/', 1)[-1]
        contains, vs = [], None
        try:
            while True:
                page = self.request(oid, version, len(contains))
                if page.get('resourceType') != 'ValueSet':
                    return f'not a ValueSet: {page.get("resourceType")}'
                vs = vs or page
                got = page.get('expansion', {}).get('contains', [])
                contains += got
                total = page.get('expansion', {}).get('total', len(contains))
                if not got or len(contains) >= total:
                    break
        except urllib.error.HTTPError as e:
            return f'HTTP {e.code}'
        except (urllib.error.URLError, TimeoutError) as e:
            return f'{type(e).__name__}: {e}'
        if len(contains) != total:
            return f'expansion has {len(contains)} codes, but VSAC reports {total}'
        if vs.get('version') != version:
            return f'VSAC expanded version {vs.get("version")}, not {version}'
        expansion = vs['expansion']
        expansion['total'] = total
        expansion['parameter'] = self.used_parameters(version)
        expansion['contains'] = contains
        vs.pop('compose', None)
        with open(path, 'w', encoding='utf-8', newline='\n') as f:
            json.dump(vs, f, indent=2, ensure_ascii=False)
            f.write('\n')
        with self.lock:
            self.fetched += 1
        return None


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--refresh', action='store_true', help='expand value sets already in the folder again')
    ap.add_argument('--workers', type=int, default=4, help='value sets to expand at once (default 4)')
    args = ap.parse_args()

    valuesets, systems, problems, unversioned = manifest_parameters()
    others = sorted(u for u in valuesets if not u.startswith(VSAC_PREFIX))
    todo = sorted((u, v) for u, v in valuesets.items() if u.startswith(VSAC_PREFIX))
    os.makedirs(OUT, exist_ok=True)
    wanted = {file_name(u) for u, _ in todo}
    removed = 0
    for path in glob.glob(os.path.join(OUT, '*.json')):
        if os.path.basename(path) not in wanted:
            os.remove(path)
            removed += 1

    expander = Expander(api_key(), systems, args.refresh)
    failures = []
    with concurrent.futures.ThreadPoolExecutor(args.workers) as pool:
        for n, ((url, version), error) in enumerate(zip(todo, pool.map(expander.expand, todo)), 1):
            if error:
                failures.append(f'{url}|{version}: {error}')
            if n % 100 == 0:
                print(f'  {n} of {len(todo)}', flush=True)

    print(f'{len(todo)} value sets in {os.path.relpath(OUT, ROOT)} ({expander.fetched} expanded, '
          f'{expander.cached} already there, {removed} no longer listed removed), with {len(systems)} '
          'code system versions')
    for warning in problems + check_members(valuesets):
        print(f'! {warning}')
    if unversioned:
        print(f"{len(unversioned)} value sets have no version in the manifests (VSAC doesn't have them) and "
              'were not expanded:')
        print('\n'.join(f'  {u}' for u in sorted(unversioned)))
    if others:
        print(f'{len(others)} value sets are not VSAC value sets and were not expanded:')
        print('\n'.join(f'  {u}' for u in others))
    if failures:
        print(f'{len(failures)} could not be expanded:')
        print('\n'.join(f'  {f}' for f in failures))
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
