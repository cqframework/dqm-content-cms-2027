"""Download VSAC's latest definitions of the value sets this IG's libraries and measures reference.

Usage, from the repo root (Python with a working certificate store, such as python.org's):

    py -3 scripts/fetch_vsac_definitions.py

The value sets are those named by a `valueset` declaration in input/cql, or by the dependency package
libraries those include (artifact_dependencies.py), and every value set their definitions include
(grouping value sets), followed recursively.

Each is fetched at VSAC's latest released version, with `GET https://cts.nlm.nih.gov/fhir/ValueSet/<oid>`,
whatever version the IG publisher chose. The definition (its `compose`, no expansion) is saved as
input/vocabulary/valueset-definitions/ValueSet-<oid>.json. VSAC doesn't serve the definition of a draft, so
the value sets a grouping value set includes are always those of its latest released version.

The latest available version, drafts included, is what VSAC expands with `includeDraft=true` and no version
(`$expand?includeDraft=true`): `draft` when the value set has a draft, else the latest released version. A
value set that exists only as a draft has no definition file.

index.json there records each value set's latest released version (`version`), its latest available
version (`latest`), the artifacts that reference it, and the value sets that include it. That folder is
ignored by git: VSAC content is licensed, and needs a UMLS licence to download. A definition and latest
version already recorded are not fetched again; --refresh fetches them all.

The API key is read from the VSAC_API_KEY environment variable or the file ~/.vsac-api-key, and is sent
only to cts.nlm.nih.gov, as HTTP basic authentication with the user name `apikey`. It is never printed.
"""
import argparse
import base64
import concurrent.futures
import glob
import json
import os
import re
import sys
import threading
import urllib.error
import urllib.parse
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from artifact_dependencies import Dependencies  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
OUT = os.path.join(ROOT, 'input', 'vocabulary', 'valueset-definitions')
VSAC = 'https://cts.nlm.nih.gov/fhir'
VSAC_PREFIX = 'http://cts.nlm.nih.gov/fhir/ValueSet/'


def api_key():
    key = os.environ.get('VSAC_API_KEY')
    path = os.path.join(os.path.expanduser('~'), '.vsac-api-key')
    if not key and os.path.isfile(path):
        with open(path, encoding='utf-8') as f:
            key = f.read().strip()
    if not key:
        sys.exit('No VSAC API key: set VSAC_API_KEY or put the key in ~/.vsac-api-key')
    return key


def referenced_value_sets():
    """{value set url: {artifact names}}: the value sets the libraries in input/cql declare, and those of the
    dependency package libraries they include (see artifact_dependencies.py)."""
    return Dependencies().all_valuesets()


def file_name(url):
    return f'ValueSet-{url.rsplit("/", 1)[-1]}.json'


class Fetcher:
    def __init__(self, key, refresh):
        self.auth = 'Basic ' + base64.b64encode(f'apikey:{key}'.encode()).decode()
        self.refresh = refresh
        self.lock = threading.Lock()
        self.fetched = self.cached = 0

    def request(self, path, params=()):
        query = f'?{urllib.parse.urlencode(params)}' if params else ''
        request = urllib.request.Request(f'{VSAC}/{path}{query}',
                                         headers={'Authorization': self.auth, 'Accept': 'application/fhir+json'})
        with urllib.request.urlopen(request, timeout=120) as response:
            return json.load(response)

    def latest(self, url, known):
        """The latest available version of url, drafts included ('draft' when it has one), or an error string.
        known is the one index.json recorded, kept unless --refresh."""
        if known and not self.refresh:
            return known
        try:
            vs = self.request(f'ValueSet/{urllib.parse.quote(url.rsplit("/", 1)[-1])}/$expand',
                              [('includeDraft', 'true'), ('count', 1)])
        except urllib.error.HTTPError as e:
            return f'HTTP {e.code}'
        except (urllib.error.URLError, TimeoutError) as e:
            return f'{type(e).__name__}: {e}'
        return vs.get('version') or 'no version'

    def get(self, url):
        """VSAC's latest released definition of url, from the folder or VSAC, or an error string."""
        path = os.path.join(OUT, file_name(url))
        if os.path.isfile(path) and not self.refresh:
            with open(path, encoding='utf-8') as f:
                vs = json.load(f)
            with self.lock:
                self.cached += 1
            return vs
        try:
            vs = self.request(f'ValueSet/{urllib.parse.quote(url.rsplit("/", 1)[-1])}')
        except urllib.error.HTTPError as e:
            return f'HTTP {e.code}'
        except (urllib.error.URLError, TimeoutError) as e:
            return f'{type(e).__name__}: {e}'
        if vs.get('resourceType') != 'ValueSet':
            return f'not a ValueSet: {vs.get("resourceType")}'
        vs.pop('expansion', None)
        with open(path, 'w', encoding='utf-8', newline='\n') as f:
            json.dump(vs, f, indent=2, ensure_ascii=False)
            f.write('\n')
        with self.lock:
            self.fetched += 1
        return vs


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--refresh', action='store_true', help='fetch definitions already in the folder again')
    ap.add_argument('--workers', type=int, default=4, help='requests to run at once (default 4)')
    args = ap.parse_args()

    os.makedirs(OUT, exist_ok=True)
    fetcher = Fetcher(api_key(), args.refresh)
    referenced = referenced_value_sets()
    others = sorted(u for u in referenced if not u.startswith(VSAC_PREFIX))
    todo = {u for u in referenced if u.startswith(VSAC_PREFIX)}
    old_index = {}
    if os.path.isfile(os.path.join(OUT, 'index.json')):
        with open(os.path.join(OUT, 'index.json'), encoding='utf-8') as f:
            old_index = json.load(f)
    seen, index, latest, included_by, problems = set(), {}, {}, {}, []
    with concurrent.futures.ThreadPoolExecutor(args.workers) as pool:
        while todo:
            batch = sorted(todo - seen)
            seen |= todo
            todo = set()
            known = [(old_index.get(u) or {}).get('latest') for u in batch]
            for url, vs, newest in zip(batch, pool.map(fetcher.get, batch), pool.map(fetcher.latest, batch, known)):
                if newest.startswith(('HTTP', 'URLError', 'TimeoutError', 'no version')):
                    newest = None
                if isinstance(vs, str):
                    if newest:          # only a draft: no definition to read
                        index[url], latest[url] = None, newest
                    else:
                        problems.append((url, vs))
                    continue
                index[url], latest[url] = vs.get('version'), newest or vs.get('version')
                compose = vs.get('compose') or {}
                for part in compose.get('include', []) + compose.get('exclude', []):
                    for ref in part.get('valueSet', []):
                        ref_url = ref.split('|')[0]
                        included_by.setdefault(ref_url, set()).add(url)
                        if ref_url.startswith(VSAC_PREFIX) and ref_url not in seen:
                            todo.add(ref_url)
            print(f'  {len(seen)} value sets so far ({fetcher.fetched} downloaded, {fetcher.cached} already here)',
                  flush=True)

    with open(os.path.join(OUT, 'index.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump({u: {'version': v, 'latest': latest[u], 'file': file_name(u) if v else None,
                       'referencedBy': sorted(referenced.get(u, [])),
                       'includedBy': sorted(included_by.get(u, []))} for u, v in sorted(index.items())},
                  f, indent=1)
        f.write('\n')
    print(f'{len(index)} value sets in {os.path.relpath(OUT, ROOT)} '
          f'({fetcher.fetched} definitions downloaded, {fetcher.cached} already here); '
          f'{sum(1 for v in latest.values() if v == "draft")} have a draft, '
          f'{sum(1 for v in index.values() if not v)} of them only a draft')
    if others:
        print(f'{len(others)} referenced value sets are not VSAC value sets and were not fetched:')
        print('\n'.join(f'  {u}' for u in others))
    if problems:
        print(f'{len(problems)} could not be fetched:')
        print('\n'.join(f'  {u}: {p}' for u, p in sorted(problems)))
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
