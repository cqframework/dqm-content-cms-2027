"""Download VSAC's latest definitions of the value sets this IG's libraries and measures reference.

Usage, from the repo root (Python with a working certificate store, such as python.org's):

    py -3 scripts/fetch_vsac_definitions.py

The value sets are those named by a `valueset` declaration in input/cql, or by a ValueSet canonical in
input/resources/library or input/resources/measure, and every value set their definitions include
(grouping value sets), followed recursively.

Each is fetched at VSAC's latest version, with `GET https://cts.nlm.nih.gov/fhir/ValueSet/<oid>`,
whatever version the IG publisher chose. The definition (its `compose`, no expansion) is saved as
input/vocabulary/valueset-definitions/ValueSet-<oid>.json, and index.json there records each value set's
latest version, the artifacts that reference it, and the value sets that include it. That folder is
ignored by git: VSAC content is licensed, and needs a UMLS licence to download. A definition already in
the folder is not fetched again; --refresh fetches them all.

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
    """{value set url: {artifact names}} from the CQL and the Library and Measure resources."""
    found = {}
    for path in glob.glob(os.path.join(ROOT, 'input', 'cql', '*.cql')):
        with open(path, encoding='utf-8') as f:
            text = f.read()
        for url in re.findall(r"^\s*valueset\s+\"[^\"]+\"\s*:\s*'([^']+)'", text, re.M):
            found.setdefault(url.split('|')[0], set()).add(os.path.basename(path)[:-4])
    for folder in ('library', 'measure'):
        for path in glob.glob(os.path.join(ROOT, 'input', 'resources', folder, '*.json')):
            with open(path, encoding='utf-8') as f:
                text = f.read()
            for url in re.findall(r'"(https?://[^"]*/ValueSet/[^"|]+)(?:\|[^"]*)?"', text):
                found.setdefault(url, set()).add(os.path.basename(path)[:-5])
    return found


def file_name(url):
    return f'ValueSet-{url.rsplit("/", 1)[-1]}.json'


class Fetcher:
    def __init__(self, key, refresh):
        self.auth = 'Basic ' + base64.b64encode(f'apikey:{key}'.encode()).decode()
        self.refresh = refresh
        self.lock = threading.Lock()
        self.fetched = self.cached = 0

    def get(self, url):
        """VSAC's latest definition of url, from the folder or VSAC, or an error string."""
        path = os.path.join(OUT, file_name(url))
        if os.path.isfile(path) and not self.refresh:
            with open(path, encoding='utf-8') as f:
                vs = json.load(f)
            with self.lock:
                self.cached += 1
            return vs
        request = urllib.request.Request(f'{VSAC}/ValueSet/{urllib.parse.quote(url.rsplit("/", 1)[-1])}',
                                         headers={'Authorization': self.auth, 'Accept': 'application/fhir+json'})
        try:
            with urllib.request.urlopen(request, timeout=120) as response:
                vs = json.load(response)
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
    seen, index, included_by, problems = set(), {}, {}, []
    with concurrent.futures.ThreadPoolExecutor(args.workers) as pool:
        while todo:
            batch = sorted(todo - seen)
            seen |= todo
            todo = set()
            for url, vs in zip(batch, pool.map(fetcher.get, batch)):
                if isinstance(vs, str):
                    problems.append((url, vs))
                    continue
                index[url] = vs.get('version')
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
        json.dump({u: {'version': v, 'file': file_name(u),
                       'referencedBy': sorted(referenced.get(u, [])),
                       'includedBy': sorted(included_by.get(u, []))} for u, v in sorted(index.items())},
                  f, indent=1)
        f.write('\n')
    print(f'{len(index)} definitions in {os.path.relpath(OUT, ROOT)} '
          f'({fetcher.fetched} downloaded, {fetcher.cached} already here)')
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
