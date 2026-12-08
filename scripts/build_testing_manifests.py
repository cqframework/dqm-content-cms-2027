"""Build the testing manifest Libraries for the clinician and hospital measures.

Usage, from the repo root, after fetch_vsac_definitions.py:

    python scripts/build_testing_manifests.py

Writes input/resources/library/ClinicianMeasuresTestingManifest.json and
HospitalMeasuresTestingManifest.json: CRMI manifest libraries (crmi-manifestlibrary 2.0.0) for the testing
phase described in the cqm IG (https://hl7.org/fhir/uv/cqm/en/measure-conformance.html#testing), the
"final draft" manifest that fixes the code system versions used to expand the value sets while the
measures are tested. Each has:

* relatedArtifact composed-of for each measure in the set, as canonical|version (only the canonical when
  the version isn't a valid canonical version, as NHSNHOB's 'Draft based on 0.0.000' isn't). The clinician measures
  are those whose MADiE package is in bundles/mat/measures-clinician, and the hospital measures those in
  bundles/mat/measures-hospital.
* relatedArtifact depends-on for every library, value set and code system the measures depend on
  (artifact_dependencies.py): libraries at the versions included, value sets at VSAC's latest version (from
  input/vocabulary/valueset-definitions; unversioned when VSAC doesn't have the value set), and code systems
  at the version input/resources/parameters/Parameters-manifest.json pins (VSAC's latest), else the one the
  IG Publisher chose (output/Parameters-manifest.json), else unversioned. Each dependency has a
  crmi-referenceSource extension for each measure that depends on it: the Measure canonical|version as the
  artifact, and `library` as the path, since a measure reaches its dependencies through its library.
* A contained Parameters (cqf-expansionParameters) with a system-version for each code system the value
  sets' definitions use, at the version above.
"""
import datetime
import glob
import json
import os
import re
import sys
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from artifact_dependencies import Dependencies, ROOT, BASE  # noqa: E402
import build_indexes as b  # noqa: E402

LIBRARY_DIR = os.path.join(ROOT, 'input', 'resources', 'library')
PROFILE = 'http://hl7.org/fhir/uv/crmi/StructureDefinition/crmi-manifestlibrary|2.0.0'
REFERENCE_SOURCE = 'http://hl7.org/fhir/uv/crmi/StructureDefinition/crmi-referenceSource'
EXPANSION_PARAMETERS = 'http://hl7.org/fhir/StructureDefinition/cqf-expansionParameters'
SETS = [
    ('ClinicianMeasuresTestingManifest', 'Clinician Measures Testing Manifest', 'measures-clinician',
     'clinician'),
    ('HospitalMeasuresTestingManifest', 'Hospital Measures Testing Manifest', 'measures-hospital', 'hospital'),
]


def ig_version():
    import xml.etree.ElementTree as ET
    root = ET.parse(os.path.join(ROOT, 'input', 'dqm-content-cms-2027.xml')).getroot()
    return root.find('{http://hl7.org/fhir}version').get('value')


def package_measure_urls(folder):
    """The Measure urls in the MADiE packages in bundles/mat/<folder>."""
    urls = set()
    for path in glob.glob(os.path.join(ROOT, 'bundles', 'mat', folder, '*.zip')):
        if 'TestCase' in os.path.basename(path):
            continue
        with zipfile.ZipFile(path) as z:
            for name in z.namelist():
                if '/' in name or not name.endswith('.json'):
                    continue
                bundle = json.loads(z.read(name).decode('utf-8', errors='replace'))
                for e in bundle.get('entry', []):
                    r = e.get('resource') or {}
                    if r.get('resourceType') == 'Measure':
                        urls.add(r['url'])
    return urls


def system_versions():
    """{code system: version}: the IG's own pins first, then the publisher's output manifest."""
    out = {}
    for path in (os.path.join(ROOT, 'output', 'Parameters-manifest.json'),
                 os.path.join(ROOT, 'input', 'resources', 'parameters', 'Parameters-manifest.json')):
        if not os.path.isfile(path):
            continue
        with open(path, encoding='utf-8') as f:
            for p in json.load(f).get('parameter', []):
                if p.get('name') == 'system-version':
                    url, _, version = (p.get('valueCanonical') or p.get('valueUri') or '').partition('|')
                    out[url] = version
    return out


def reference_source(measure_canonical):
    return {'url': REFERENCE_SOURCE, 'extension': [
        {'url': 'artifact', 'valueCanonical': measure_canonical},
        {'url': 'path', 'valueString': 'library'},
    ]}


def build(deps, measures, versions, name, title, kind):
    composed, users = [], {}   # users: dependency canonical -> {measure canonical}
    vs_systems, displays = set(), {}
    for m in sorted(measures, key=lambda m: b.cms_key(b.cms_id(m) or m['name'])):
        # a version that isn't a valid canonical version (NHSNHOB's 'Draft based on 0.0.000', #57) is left off
        canonical = m['url'] if re.search(r'\s', m.get('version') or ' ') else f'{m["url"]}|{m["version"]}'
        cid = b.cms_id(m)
        composed.append({'type': 'composed-of', 'display': f'{cid + " - " if cid else ""}{m.get("title") or m["name"]}, '
                                                            f'{m["version"]}', 'resource': canonical})
        found = deps.measure_dependencies(m)
        expanded = deps.expand_valuesets(found['valuesets'])
        systems = set(found['codesystems'])
        for url, used in expanded.items():
            vs_systems |= used
            systems |= used
            vs = deps.definition(url)
            entry = deps.valueset_index.get(url)
            key = f'{url}|{entry["version"]}' if entry and entry.get('version') else url
            if vs is not None and vs.get('title'):
                displays[key] = f'Value set {vs["title"]}'
            users.setdefault(('2-valueset', key), set()).add(canonical)
        for lib in found['libraries']:
            users.setdefault(('1-library', lib), set()).add(canonical)
            displays.setdefault(lib, 'Library ' + lib.split('|')[0].rsplit('/', 1)[-1])
        for system in systems:
            key = f'{system}|{versions[system]}' if versions.get(system) else system
            users.setdefault(('3-codesystem', key), set()).add(canonical)
            displays.setdefault(key, 'Code system ' + system)

    dependencies = []
    for (kind_order, key), measures_using in sorted(users.items()):
        entry = {'extension': [reference_source(c) for c in sorted(measures_using)],
                 'type': 'depends-on'}
        if key in displays:
            entry['display'] = displays[key]
        entry['resource'] = key
        dependencies.append(entry)

    params = {'resourceType': 'Parameters', 'id': 'exp-params', 'parameter': [
        {'name': 'system-version', 'valueCanonical': f'{s}|{versions[s]}'}
        for s in sorted(vs_systems) if versions.get(s)]}
    missing_versions = sorted(s for s in vs_systems if not versions.get(s))
    today = datetime.date.today().isoformat()
    library = {
        'resourceType': 'Library',
        'id': name,
        'meta': {'profile': [PROFILE]},
        'contained': [params],
        'extension': [{'url': EXPANSION_PARAMETERS, 'valueReference': {'reference': '#exp-params'}}],
        'url': f'{BASE}/Library/{name}',
        'version': ig_version(),
        'name': name,
        'title': title,
        'status': 'draft',
        'experimental': True,
        'type': {'coding': [{'system': 'http://terminology.hl7.org/CodeSystem/library-type',
                             'code': 'asset-collection'}]},
        'date': today,
        'publisher': 'cqframework',
        'description': (f'Testing manifest for the {len(measures)} {kind} measures in this implementation guide: '
                        'the measures, every library, value set and code system they depend on, and the code '
                        'system versions to expand the value sets with while the measures are tested (the final '
                        'draft manifest of the testing phase, see '
                        'https://hl7.org/fhir/uv/cqm/en/measure-conformance.html#testing). Value sets are at '
                        "VSAC's latest version and code systems at the latest version VSAC supports, as of "
                        f'{today}. Each dependency names the measures that use it (crmi-referenceSource).'),
        'relatedArtifact': composed + dependencies,
    }
    return library, missing_versions


def main():
    deps = Dependencies()
    if not deps.valueset_index:
        sys.exit('No value set definitions: run fetch_vsac_definitions.py first')
    versions = system_versions()
    measures = {}
    for path in glob.glob(os.path.join(ROOT, 'input', 'resources', 'measure', '*.json')):
        with open(path, encoding='utf-8') as f:
            m = json.load(f)
        measures[m['url']] = m
    status = 0
    assigned = set()
    for name, title, folder, kind in SETS:
        urls = package_measure_urls(folder)
        chosen = [measures[u] for u in urls if u in measures]
        for u in sorted(urls - set(measures)):
            print(f'! {folder}: {u} is not in input/resources/measure')
            status = 1
        assigned |= urls
        library, missing = build(deps, chosen, versions, name, title, kind)
        path = os.path.join(LIBRARY_DIR, name + '.json')
        with open(path, 'w', encoding='utf-8', newline='\n') as f:
            json.dump(library, f, indent=2, ensure_ascii=False)
            f.write('\n')
        kinds = {}
        for ra in library['relatedArtifact']:
            if ra['type'] == 'depends-on':
                k = '/Library/' in ra['resource'] and 'libraries' or '/ValueSet/' in ra['resource'] and 'value sets' \
                    or 'code systems'
                kinds[k] = kinds.get(k, 0) + 1
        print(f'{os.path.relpath(path, ROOT)}: {len(chosen)} measures, '
              + ', '.join(f'{n} {k}' for k, n in sorted(kinds.items()))
              + f', {len(library["contained"][0]["parameter"])} system-version parameters')
        if missing:
            print(f'  ! no version for {", ".join(missing)}')
    shared = package_measure_urls('shared')   # the shared libraries' test measures: in neither manifest
    for u in sorted(set(measures) - assigned - shared):
        print(f'! {u} is in neither set')
        status = 1
    return status


if __name__ == '__main__':
    sys.exit(main())
