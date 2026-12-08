"""The libraries, value sets and code systems each library and measure in this IG depends on.

Used by fetch_vsac_definitions.py and build_testing_manifests.py.

* A library in input/cql: its CQL `include`s, `valueset` and `codesystem` declarations. An include with a
  namespace (`include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1'`) is a library from a dependency
  package, found in the FHIR package cache (~/.fhir/packages/<namespace>#<version>/package/Library-<name>.json,
  the package version taken from the IG's dependsOn, else the newest cached), and its own dependencies are
  its Library's relatedArtifact depends-on entries.
* A measure: its primary library and everything that depends on, recursively.
* The value sets a VSAC value set includes are read from its definition in
  input/vocabulary/valueset-definitions (see fetch_vsac_definitions.py), when it's there.
"""
import glob
import json
import os
import re
import xml.etree.ElementTree as ET

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
CQL_DIR = os.path.join(ROOT, 'input', 'cql')
DEFS = os.path.join(ROOT, 'input', 'vocabulary', 'valueset-definitions')
BASE = 'https://madie.cms.gov'
PACKAGES = os.path.join(os.path.expanduser('~'), '.fhir', 'packages')
FHIR = '{http://hl7.org/fhir}'


def ig_package_versions():
    """{package id: version} from the IG's dependsOn."""
    tree = ET.parse(os.path.join(ROOT, 'input', 'dqm-content-cms-2027.xml'))
    out = {}
    for d in tree.getroot().iter(FHIR + 'dependsOn'):
        pid, ver = d.find(FHIR + 'packageId'), d.find(FHIR + 'version')
        if pid is not None and ver is not None:
            out[pid.get('value')] = ver.get('value')
    return out


def strip_comments(text):
    return re.sub(r'(\'(?:[^\'\\]|\\.)*\'|"(?:[^"\\]|\\.)*")|//[^\n]*|/\*.*?\*/',
                  lambda m: m.group(1) or '', text, flags=re.S)


class Dependencies:
    def __init__(self):
        self.package_versions = ig_package_versions()
        self.cql = {}            # library name -> parsed CQL
        for path in glob.glob(os.path.join(CQL_DIR, '*.cql')):
            with open(path, encoding='utf-8') as f:
                parsed = self.parse_cql(strip_comments(f.read()))
            if parsed:
                self.cql[parsed['name']] = parsed
        self.package_libraries = {}   # canonical|version -> Library resource or None
        self.valueset_index = {}
        index = os.path.join(DEFS, 'index.json')
        if os.path.isfile(index):
            with open(index, encoding='utf-8') as f:
                self.valueset_index = json.load(f)
        self.definitions = {}

    @staticmethod
    def parse_cql(text):
        m = re.search(r'^\s*library\s+(?:[\w.]+\.)?"?([\w-]+)"?\s+version\s+\'([^\']+)\'', text, re.M)
        if not m:
            return None
        includes = re.findall(r'^\s*include\s+((?:[\w"-]+\.)*)"?([\w-]+)"?\s+version\s+\'([^\']+)\'', text, re.M)
        return {
            'name': m.group(1), 'version': m.group(2),
            'includes': [(ns.rstrip('.').replace('"', ''), n, v) for ns, n, v in includes],
            'valuesets': [u.split('|')[0] for u in
                          re.findall(r"^\s*valueset\s+\"[^\"]+\"\s*:\s*'([^']+)'", text, re.M)],
            'codesystems': [u.split('|')[0] for u in
                            re.findall(r"^\s*codesystem\s+\"[^\"]+\"\s*:\s*'([^']+)'", text, re.M)],
        }

    def package_library(self, namespace, name, version):
        """(canonical, Library resource or None) for a library from a dependency package."""
        candidates = sorted(glob.glob(os.path.join(PACKAGES, namespace + '#*', 'package', f'Library-{name}.json')))
        preferred = self.package_versions.get(namespace)
        if preferred:
            candidates.sort(key=lambda p: f'#{preferred}{os.sep}' in p)
        for path in reversed(candidates):
            with open(path, encoding='utf-8') as f:
                lib = json.load(f)
            if lib.get('version') == version:
                return lib['url'], lib
        return None, None

    def library_dependencies(self, canonical_or_name, version=None, namespace=None, out=None):
        """Walk a library's dependencies, adding to out: {'libraries': {canonical|version},
        'valuesets': {url}, 'codesystems': {url}, 'missing': {description}}."""
        out = out if out is not None else {'libraries': set(), 'valuesets': set(), 'codesystems': set(),
                                           'missing': set()}
        if namespace:
            url, lib = self.package_library(namespace, canonical_or_name, version)
            key = f'{url or namespace + "." + canonical_or_name}|{version}'
            if key in out['libraries']:
                return out
            out['libraries'].add(key)
            if lib is None:
                out['missing'].add(f'package library {namespace}.{canonical_or_name} {version}')
                return out
            self.package_dependencies(lib, out)
            return out
        parsed = self.cql.get(canonical_or_name)
        key = f'{BASE}/Library/{canonical_or_name}|{parsed["version"] if parsed else version}'
        if key in out['libraries']:
            return out
        out['libraries'].add(key)
        if parsed is None:
            out['missing'].add(f'library {canonical_or_name} {version} (no CQL in input/cql)')
            return out
        out['valuesets'].update(parsed['valuesets'])
        out['codesystems'].update(parsed['codesystems'])
        for ns, n, v in parsed['includes']:
            self.library_dependencies(n, v, ns or None, out)
        return out

    def package_dependencies(self, lib, out):
        for ra in lib.get('relatedArtifact', []):
            if ra.get('type') != 'depends-on':
                continue
            ref = ra.get('resource', '')
            url, _, ver = ref.partition('|')
            if '/ValueSet/' in url:
                out['valuesets'].add(url)
            elif '/CodeSystem/' in url or not re.search(r'/(Library|ValueSet|CodeSystem)/', url):
                out['codesystems'].add(url)
            elif '/Library/' in url:
                key = f'{url}|{ver}'
                if key in out['libraries']:
                    continue
                out['libraries'].add(key)
                name = url.rsplit('/', 1)[-1]
                package = next((p for p in self.package_versions
                                if glob.glob(os.path.join(PACKAGES, p + '#*', 'package', f'Library-{name}.json'))), None)
                found = self.package_library(package, name, ver)[1] if package else None
                if found is not None:
                    self.package_dependencies(found, out)
                elif not name.endswith('ModelInfo'):
                    out['missing'].add(f'package library {url}|{ver}')

    def definition(self, url):
        """The downloaded VSAC definition of a value set, or None."""
        if url not in self.definitions:
            entry = self.valueset_index.get(url)
            vs = None
            if entry and entry.get('file') and os.path.isfile(os.path.join(DEFS, entry['file'])):
                with open(os.path.join(DEFS, entry['file']), encoding='utf-8') as f:
                    vs = json.load(f)
            self.definitions[url] = vs
        return self.definitions[url]

    def expand_valuesets(self, urls):
        """{url: set of code systems} for the value sets and everything their definitions include."""
        out, todo = {}, list(urls)
        while todo:
            url = todo.pop()
            if url in out:
                continue
            systems = set()
            out[url] = systems
            vs = self.definition(url)
            if vs is None:
                continue
            compose = vs.get('compose') or {}
            for part in compose.get('include', []) + compose.get('exclude', []):
                if part.get('system'):
                    systems.add(part['system'])
                todo.extend(r.split('|')[0] for r in part.get('valueSet', []))
        return out

    def measure_dependencies(self, measure):
        """Dependencies of a Measure resource (its primary library, recursively)."""
        primary = measure['library'][0].split('|')[0].rsplit('/', 1)[-1]
        return self.library_dependencies(primary)

    def all_valuesets(self):
        """{value set url: {artifact names}} for every library in input/cql and its package dependencies."""
        found = {}
        for name in self.cql:
            deps = self.library_dependencies(name)
            for url in self.cql[name]['valuesets']:
                found.setdefault(url, set()).add(name)
            for url in deps['valuesets']:
                found.setdefault(url, set())
        return found
