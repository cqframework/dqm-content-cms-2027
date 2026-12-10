"""Expand the VSAC value sets the testing manifests list, at the versions they pin, for running the measures.

Usage, from the repo root (Python with a working certificate store, such as python.org's):

    py -3 scripts/fetch_vsac_expansions.py [--refresh] [--workers N]

Everything comes from the testing manifest (build_testing_manifests.py,
input/resources/library/MeasuresTestingManifest.json, or every *TestingManifest.json there):

* the value sets, and their versions: the `default-valueset-version` parameters of the contained expansion
  parameters, the latest available version, `draft` for a value set with a draft;
* the code system versions to expand with: the `system-version` parameters;
* `activeOnly` and `includeDraft`, passed to VSAC (both true);
* the members of a grouping value set: the value set dependencies whose crmi-referenceSource names the grouping
  value set as the artifact, with the path `compose.include.valueSet` (or `compose.exclude.valueSet`).

Each value set is expanded by VSAC, `GET https://cts.nlm.nih.gov/fhir/ValueSet/<oid>/$expand` with
`activeOnly`, a `system-version` for each pinned code system, and, for a grouping value set, a
`canonicalVersion` for each of its members (and theirs), at the versions the manifests pin. VSAC doesn't take
`default-valueset-version`, but takes the member versions as `canonicalVersion`; without them it expands the
members at their latest versions. Passing only a value set's own members keeps the request short.

VSAC doesn't take `includeDraft` with `valueSetVersion`, nor a draft as a `canonicalVersion`. So:

* a value set pinned at `draft` is expanded with `valueSetVersion=draft`;
* a grouping value set with a member pinned at `draft` is expanded with `includeDraft` and no version, the
  other members pinned with `canonicalVersion`, and the version VSAC expands is checked against the pin;
* any other value set is expanded with `valueSetVersion` (no draft can then be reached, so includeDraft
  makes no difference).

VSAC returns at most 1000 codes a page, so each expansion is fetched page by page, and is complete. The
expansion's parameters record the versions it was made with, the member versions as
`default-valueset-version`, and activeOnly and includeDraft.

Each expansion is saved as input/vocabulary/valueset/expansions/ValueSet-<oid>.json, where the VS Code CQL
extension finds it (the IG Publisher doesn't read subfolders of input/vocabulary/valueset). That folder is
ignored by git: VSAC content is licensed, so complete expansions aren't committed. An expansion already there
with the same parameters (value set, member and code system versions) isn't fetched again (--refresh fetches
them all again), and files for value sets the manifests no longer list are removed.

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
MANIFESTS = os.path.join(ROOT, 'input', 'resources', 'library', '*TestingManifest.json')
REFERENCE_SOURCE = 'http://hl7.org/fhir/uv/crmi/StructureDefinition/crmi-referenceSource'
MEMBER_PATHS = {'compose.include.valueSet': 'include', 'compose.exclude.valueSet': 'exclude'}
PAGE = 1000


class Manifests:
    """The value sets, code system versions and grouping value set members the testing manifests pin."""

    def __init__(self):
        self.valuesets = {}      # value set url -> pinned version
        self.systems = {}        # code system url -> pinned version
        self.members = {}        # grouping value set url -> {(member url, 'include' or 'exclude')}
        self.flags = {}          # activeOnly, includeDraft -> value
        self.unversioned = set()
        self.problems = []
        paths = sorted(glob.glob(MANIFESTS))
        if not paths:
            sys.exit('No testing manifests: run build_testing_manifests.py first')
        for path in paths:
            with open(path, encoding='utf-8') as f:
                self.read(json.load(f))
        self.unversioned -= set(self.valuesets)

    def pin(self, target, canonical):
        url, _, version = canonical.partition('|')
        if target.get(url, version) != version:
            self.problems.append(f'{url} is pinned at both {target[url]} and {version}')
        target[url] = version

    def read(self, library):
        ref = next((e['valueReference']['reference'] for e in library.get('extension', [])
                    if e['url'].endswith('/cqf-expansionParameters')), None)
        params = next((c for c in library.get('contained', []) if ref == '#' + c.get('id', '')), {})
        for p in params.get('parameter', []):
            if p['name'] in ('activeOnly', 'includeDraft'):
                if self.flags.get(p['name'], p['valueBoolean']) != p['valueBoolean']:
                    self.problems.append(f'{p["name"]} is both true and false')
                self.flags[p['name']] = p['valueBoolean']
                continue
            target = {'default-valueset-version': self.valuesets, 'system-version': self.systems}.get(p['name'])
            if target is not None:
                self.pin(target, p.get('valueCanonical', ''))
        for ra in library.get('relatedArtifact', []):
            if ra['type'] != 'depends-on' or '/ValueSet/' not in ra['resource']:
                continue
            member = ra['resource'].split('|')[0]
            if '|' not in ra['resource']:
                self.unversioned.add(member)
            for ext in ra.get('extension', []):
                if ext['url'] != REFERENCE_SOURCE:
                    continue
                sub = {e['url']: e.get('valueCanonical') or e.get('valueString') for e in ext['extension']}
                if sub.get('path') in MEMBER_PATHS and '/ValueSet/' in sub.get('artifact', ''):
                    self.members.setdefault(sub['artifact'].split('|')[0], set()).add(
                        (member, MEMBER_PATHS[sub['path']]))

    def system_versions(self):
        return sorted(f'{s}|{v}' for s, v in self.systems.items())

    def descendants(self, url, path=()):
        """The value sets a value set is made from, its members and theirs."""
        out = set()
        for member, _ in self.members.get(url, ()):
            if member in path or member == url:
                self.problems.append(f'{member} includes itself')
                continue
            out |= {member} | self.descendants(member, path + (url,))
        return out


def file_name(url):
    return f'ValueSet-{url.rsplit("/", 1)[-1]}.json'


def read_expansion(url):
    path = os.path.join(OUT, file_name(url))
    if not os.path.isfile(path):
        return None
    with open(path, encoding='utf-8') as f:
        return json.load(f)


def write_expansion(url, vs):
    with open(os.path.join(OUT, file_name(url)), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(vs, f, indent=2, ensure_ascii=False)
        f.write('\n')


class Expander:
    def __init__(self, key, manifests, refresh):
        self.auth = 'Basic ' + base64.b64encode(f'apikey:{key}'.encode()).decode()
        self.manifests = manifests
        self.systems = manifests.system_versions()
        self.refresh = refresh
        self.lock = threading.Lock()
        self.counts = {'expanded': 0, 'already there': 0}

    def count(self, what):
        with self.lock:
            self.counts[what] += 1

    def get(self, path, params):
        request = urllib.request.Request(f'{VSAC}/{path}?{urllib.parse.urlencode(params)}',
                                         headers={'Authorization': self.auth, 'Accept': 'application/fhir+json'})
        with urllib.request.urlopen(request, timeout=300) as response:
            return json.load(response)

    def flags(self):
        return [{'name': n, 'valueBoolean': v} for n, v in sorted(self.manifests.flags.items())]

    def parameters(self, url):
        """The expansion parameters a value set's expansion is made with."""
        version = self.manifests.valuesets[url]
        members = sorted(self.manifests.descendants(url))
        return [{'name': 'valueSetVersion', 'valueString': version}] + self.flags() + [
            {'name': 'system-version', 'valueCanonical': s} for s in self.systems] + [
            {'name': 'default-valueset-version', 'valueCanonical': f'{m}|{self.manifests.valuesets[m]}'}
            for m in members if m in self.manifests.valuesets]

    def expand(self, url):
        """Expand a value set into the folder; None, or an error string."""
        version = self.manifests.valuesets[url]
        existing = read_expansion(url)
        if existing and not self.refresh and existing.get('version') == version and \
                existing.get('expansion', {}).get('parameter') == self.parameters(url):
            self.count('already there')
            return None
        try:
            return self.vsac_expand(url, version)
        except urllib.error.HTTPError as e:
            return f'HTTP {e.code}'
        except (urllib.error.URLError, TimeoutError) as e:
            return f'{type(e).__name__}: {e}'

    def query(self, url, version):
        """The $expand parameters, but for paging: see the module docstring for the drafts."""
        members = {m: self.manifests.valuesets[m] for m in self.manifests.descendants(url)
                   if m in self.manifests.valuesets}
        flags = self.manifests.flags
        draft_member = any(v == 'draft' for v in members.values())
        if draft_member and flags.get('includeDraft') and version != 'draft':
            first = [('includeDraft', 'true')]
        else:
            first = [('valueSetVersion', version)]
        if 'activeOnly' in flags:
            first.append(('activeOnly', str(flags['activeOnly']).lower()))
        return first + [('system-version', s) for s in self.systems] + [
            ('canonicalVersion', f'{m}|{v}') for m, v in sorted(members.items()) if v != 'draft']

    def vsac_expand(self, url, version):
        oid = url.rsplit('/', 1)[-1]
        contains, vs, total = [], None, 0
        query = self.query(url, version)
        while True:
            page = self.get(f'ValueSet/{urllib.parse.quote(oid)}/$expand',
                            query + [('count', PAGE), ('offset', len(contains))])
            if page.get('resourceType') != 'ValueSet':
                return f'not a ValueSet: {page.get("resourceType")}'
            vs = vs or page
            got = page.get('expansion', {}).get('contains', [])
            contains += got
            total = page.get('expansion', {}).get('total', len(contains))
            if not got or len(contains) >= total:
                break
        if len(contains) != total:
            return f'expansion has {len(contains)} codes, but VSAC reports {total}'
        if vs.get('version') != version:
            return f'VSAC expanded version {vs.get("version")}, not {version}'
        vs.pop('compose', None)
        vs['expansion'].update({'total': total, 'parameter': self.parameters(url), 'contains': contains})
        write_expansion(url, vs)
        self.count('expanded')
        return None


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--refresh', action='store_true', help='make expansions already in the folder again')
    ap.add_argument('--workers', type=int, default=4, help='value sets to expand at once (default 4)')
    args = ap.parse_args()

    manifests = Manifests()
    order = sorted(u for u in manifests.valuesets if u.startswith(VSAC_PREFIX))
    others = sorted(u for u in manifests.valuesets if not u.startswith(VSAC_PREFIX))
    os.makedirs(OUT, exist_ok=True)
    wanted = {file_name(u) for u in order}
    removed = 0
    for path in glob.glob(os.path.join(OUT, '*.json')):
        if os.path.basename(path) not in wanted:
            os.remove(path)
            removed += 1

    expander = Expander(api_key(), manifests, args.refresh)
    failures = []
    with concurrent.futures.ThreadPoolExecutor(args.workers) as pool:
        for n, (url, error) in enumerate(zip(order, pool.map(expander.expand, order)), 1):
            if error:
                failures.append(f'{url}|{manifests.valuesets[url]}: {error}')
            if n % 100 == 0:
                print(f'  {n} of {len(order)}', flush=True)

    print(f'{len(order)} value sets in {os.path.relpath(OUT, ROOT)}, {len(manifests.members)} of them grouping value sets ('
          + ', '.join(f'{n} {k}' for k, n in expander.counts.items())
          + f', {removed} no longer listed removed), with {len(expander.systems)} code system versions')
    for problem in manifests.problems:
        print(f'! {problem}')
    if manifests.unversioned:
        print(f"{len(manifests.unversioned)} value sets have no version in the manifests (VSAC doesn't have them) "
              'and were not expanded:')
        print('\n'.join(f'  {u}' for u in sorted(manifests.unversioned)))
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
