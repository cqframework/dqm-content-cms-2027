"""Build the testing manifest Libraries for the clinician and hospital measures.

Usage, from the repo root, after fetch_vsac_definitions.py:

    python scripts/build_testing_manifests.py

Writes input/resources/library/ClinicianMeasuresTestingManifest.json and
HospitalMeasuresTestingManifest.json: CRMI manifest libraries (crmi-manifestlibrary 2.0.0) for the testing
phase described in the cqm IG (https://hl7.org/fhir/uv/cqm/en/measure-conformance.html#testing), the
draft manifest that fixes the code system versions used to expand the value sets while the measures are
tested, and the value set versions at the latest available, drafts included. Each has:

* relatedArtifact composed-of for each measure in the set, as canonical|version (only the canonical when
  the version isn't a valid canonical version, as NHSNHOB's 'Draft based on 0.0.000' isn't). The clinician measures
  are those whose MADiE package is in bundles/mat/measures-clinician, and the hospital measures those in
  bundles/mat/measures-hospital.
* relatedArtifact depends-on for every library, value set and code system the measures depend on: those
  in each measure's effective data requirements in the IG build output (the contained Library its
  crmi-effectiveDataRequirements extension names, in output/Measure-<id>.json), which are all and only the
  dependencies of the expressions the measure evaluates (see effective_dependencies for the two measures
  whose CQL doesn't compile here), plus the measure's primary library, the value sets
  the value sets' definitions include, and the code systems the definitions use. Libraries are at the
  versions included, value sets at VSAC's latest available version, drafts included, `draft` for a value
  set with a draft (from input/vocabulary/valueset-definitions; unversioned when VSAC doesn't have the
  value set), and code systems at the version
  input/resources/parameters/Parameters-manifest.json pins (VSAC's latest), else the one the IG Publisher
  chose (output/Parameters-manifest.json), else unversioned. Each dependency has a crmi-referenceSource
  extension for each artifact that references it: for each measure that depends on it, the Measure
  canonical|version as the artifact and `library` as the path, since a measure reaches its dependencies
  through its library; and for a value set that a grouping value set includes (or excludes), the grouping
  value set's canonical|version as the artifact and `compose.include.valueSet` (or `compose.exclude.valueSet`)
  as the path. A member value set cites the measures only if they reference it directly, so the members of
  a value set, which fetch_vsac_expansions.py needs to expand it at the pinned versions, are the value sets
  that cite it.
* A contained Parameters (cqf-expansionParameters) with activeOnly and includeDraft true, a system-version
  for each code system the value sets' definitions use, and a default-valueset-version for each value set,
  at the versions above. This is a draft manifest: its value set versions are the latest available.

It also sets activeOnly and includeDraft in the IG's own expansion parameters,
input/resources/parameters/Parameters-manifest.json, which pin no value set versions (see
set_ig_expansion_flags).

Run it after a build (_genonce), so the output measures and manifest are current.
"""
import collections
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
EFFECTIVE_DATA_REQUIREMENTS = 'http://hl7.org/fhir/uv/crmi/StructureDefinition/crmi-effectiveDataRequirements'
OUTPUT = os.path.join(ROOT, 'output')
# A draft manifest: value sets are expanded at the latest version available, drafts included, active codes only
EXPANSION_FLAGS = [{'name': 'activeOnly', 'valueBoolean': True}, {'name': 'includeDraft', 'valueBoolean': True}]
IG_MANIFEST = os.path.join(ROOT, 'input', 'resources', 'parameters', 'Parameters-manifest.json')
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


def output_measures():
    """{url: Measure} from the IG build output."""
    out = {}
    for path in glob.glob(os.path.join(OUTPUT, 'Measure-*.json')):
        with open(path, encoding='utf-8') as f:
            m = json.load(f)
        out[m['url']] = m
    return out


def effective_requirements(measure):
    """The depends-on resources of a built Measure's effective data requirements."""
    ref = next((e['valueCanonical'] for e in measure.get('extension', [])
                if e['url'] == EFFECTIVE_DATA_REQUIREMENTS), None)
    edr = next((c for c in measure.get('contained', []) if ref and '#' + c.get('id', '') == ref), None)
    if edr is None:
        raise SystemExit(f'{measure["url"]} has no effective data requirements: build the IG first')
    return [ra['resource'] for ra in edr.get('relatedArtifact', []) if ra.get('type') == 'depends-on']


def library_canonicals(built):
    """{library name: the canonical|version the most built measures' effective data requirements cite}."""
    counts = collections.Counter(r for m in built.values() for r in effective_requirements(m) if '/Library/' in r)
    out = {}
    for ref, _ in counts.most_common():
        out.setdefault(ref.split('|')[0].rsplit('/', 1)[-1], ref)
    return out


def effective_dependencies(deps, measure, canonicals):
    """{'libraries','valuesets','codesystems'} from a built Measure's effective data requirements, with its
    primary library (which they don't list).

    The IG Publisher regenerates these from the CQL; when a measure's CQL doesn't compile in this guide (#21:
    CMS0136 and CMS0334), it keeps the ones MADiE packaged, which cite the library versions the measure
    included before the extraction script updated its includes, some as BASE + '/' + another canonical, and
    some ModelInfo libraries at other canonicals. So a library of this guide is cited at the version this guide
    has, a canonical with BASE prefixed to it loses that prefix, and any other library is cited at the
    canonical most measures cite it at."""
    primary = measure['library'][0].split('|')[0]
    name = primary.rsplit('/', 1)[-1]
    out = {'libraries': {f'{primary}|{deps.cql[name]["version"]}' if name in deps.cql else primary},
           'valuesets': set(), 'codesystems': set()}
    for ref in effective_requirements(measure):
        url = ref.split('|')[0]
        if '/Library/' in url:
            if url.startswith(BASE + '/http'):
                ref, url = ref[len(BASE) + 1:], url[len(BASE) + 1:]
            name = url.rsplit('/', 1)[-1]
            if url == f'{BASE}/Library/{name}' and name in deps.cql:
                ref = f'{url}|{deps.cql[name]["version"]}'
            else:
                ref = canonicals.get(name, ref)
            out['libraries'].add(ref)
        elif '/ValueSet/' in url:
            out['valuesets'].add(url)
        else:
            out['codesystems'].add(url)
    return out


def reference_source(artifact, path):
    return {'url': REFERENCE_SOURCE, 'extension': [
        {'url': 'artifact', 'valueCanonical': artifact},
        {'url': 'path', 'valueString': path},
    ]}


def valueset_key(deps, url):
    """url|version at VSAC's latest available version, drafts included ('draft' when the value set has a
    draft), or url when VSAC doesn't have the value set."""
    entry = deps.valueset_index.get(url) or {}
    version = entry.get('latest') or entry.get('version')
    return f'{url}|{version}' if version else url


def build(deps, measures, built, canonicals, versions, name, title, kind):
    composed, users = [], {}   # users: (kind, dependency canonical) -> {(artifact canonical, path)}
    vs_systems, displays = set(), {}
    for m in sorted(measures, key=lambda m: (b.cms_key(b.cms_id(m) or m['name']), m['url'])):
        # a version that isn't a valid canonical version (NHSNHOB's 'Draft based on 0.0.000', #57) is left off
        canonical = m['url'] if re.search(r'\s', m.get('version') or ' ') else f'{m["url"]}|{m["version"]}'
        cid = b.cms_id(m)
        composed.append({'type': 'composed-of', 'display': f'{cid + " - " if cid else ""}{m.get("title") or m["name"]}, '
                                                            f'{m["version"]}', 'resource': canonical})
        found = effective_dependencies(deps, built[m['url']], canonicals)
        expanded = deps.expand_valuesets(found['valuesets'])
        systems = set(found['codesystems'])
        for url, used in expanded.items():
            vs_systems |= used
            systems |= used
            vs = deps.definition(url)
            key = valueset_key(deps, url)
            if vs is not None and vs.get('title'):
                displays[key] = f'Value set {vs["title"]}'
            users.setdefault(('2-valueset', key), set())
            if url in found['valuesets']:
                users[('2-valueset', key)].add((canonical, 'library'))
            # the value sets this one's definition includes or excludes cite it as their source
            compose = (vs or {}).get('compose') or {}
            for part_name in ('include', 'exclude'):
                for part in compose.get(part_name, []):
                    for ref in part.get('valueSet', []):
                        member = valueset_key(deps, ref.split('|')[0])
                        users.setdefault(('2-valueset', member), set()).add((key, f'compose.{part_name}.valueSet'))
        for lib in found['libraries']:
            users.setdefault(('1-library', lib), set()).add((canonical, 'library'))
            displays.setdefault(lib, 'Library ' + lib.split('|')[0].rsplit('/', 1)[-1])
        for system in systems:
            key = f'{system}|{versions[system]}' if versions.get(system) else system
            users.setdefault(('3-codesystem', key), set()).add((canonical, 'library'))
            displays.setdefault(key, 'Code system ' + system)

    dependencies = []
    for (kind_order, key), measures_using in sorted(users.items()):
        entry = {'extension': [reference_source(a, path) for a, path in sorted(measures_using)],
                 'type': 'depends-on'}
        if key in displays:
            entry['display'] = displays[key]
        entry['resource'] = key
        dependencies.append(entry)

    params = {'resourceType': 'Parameters', 'id': 'exp-params', 'parameter': EXPANSION_FLAGS + [
        {'name': 'system-version', 'valueCanonical': f'{s}|{versions[s]}'}
        for s in sorted(vs_systems) if versions.get(s)] + [
        {'name': 'default-valueset-version', 'valueCanonical': key}
        for kind_order, key in sorted(users) if kind_order == '2-valueset' and '|' in key]}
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
                        "the latest version available in VSAC, drafts included, expanded with active codes only, "
                        "and code systems at the latest version VSAC supports, as of "
                        f'{today}. The dependencies are those of the expressions each measure evaluates (its effective '
                        'data requirements), and each names the measures that use it (crmi-referenceSource).'),
        'relatedArtifact': composed + dependencies,
    }
    return library, missing_versions


def main():
    deps = Dependencies()
    if not deps.valueset_index:
        sys.exit('No value set definitions: run fetch_vsac_definitions.py first')
    versions = system_versions()
    built = output_measures()
    canonicals = library_canonicals(built)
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
        library, missing = build(deps, chosen, built, canonicals, versions, name, title, kind)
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
              + ', ' + ', '.join(f'{n} {k}' for k, n in sorted(collections.Counter(
                  p['name'] for p in library['contained'][0]['parameter']).items())))
        if missing:
            print(f'  ! no version for {", ".join(missing)}')
    shared = package_measure_urls('shared')   # the shared libraries' test measures: in neither manifest
    for u in sorted(set(measures) - assigned - shared):
        print(f'! {u} is in neither set')
        status = 1
    set_ig_expansion_flags()
    return status


def set_ig_expansion_flags():
    """Set activeOnly and includeDraft in the IG's own expansion parameters,
    input/resources/parameters/Parameters-manifest.json, as in the testing manifests, and remove any
    default-valueset-version: the build expands each value set at the latest version available, drafts
    included, which the testing manifests record as their pins. The other parameters are kept.

    The IG's pin-canonicals is pin-none. With pin-all or pin-multiples, the publisher would pin each value set
    at the version in the us.nlm.vsac package its dependencies bring in, often years older than VSAC's, and it
    doesn't honour a different version pinned in the manifest (#66). The system-version and
    default-canonical-version parameters it would otherwise add are kept in the file by hand."""
    with open(IG_MANIFEST, encoding='utf-8') as f:
        manifest = json.load(f)
    names = {'default-valueset-version'} | {p['name'] for p in EXPANSION_FLAGS}
    kept = [p for p in manifest.get('parameter', []) if p.get('name') not in names]
    manifest['parameter'] = EXPANSION_FLAGS + kept
    with open(IG_MANIFEST, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False, separators=(',', ' : '))
        f.write('\n')
    print(f'{os.path.relpath(IG_MANIFEST, ROOT)}: activeOnly, includeDraft and {len(kept)} other parameters')


if __name__ == '__main__':
    sys.exit(main())
