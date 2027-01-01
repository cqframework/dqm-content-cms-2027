"""Extract a MADiE measure export into this IG's input folders, and unpack its test cases.

Replaces CQF Tooling's `-ExtractMatBundle` (the _extractMATBundle scripts). Usage, from the repo root:

    python scripts/extract_madie_export.py bundles/mat/shared/CQMConceptsTests-v0.1.000-FHIR.zip
    python scripts/extract_madie_export.py bundles/mat/shared/*-FHIR.zip

For each MADiE export zip it reads the transaction Bundle at the zip's root and, for each entry:

* Library -> input/resources/library/<name>.json, with id set to the name, and its CQL decoded to
  input/cql/<name>.cql. The Library's inline CQL and ELM are replaced by one `ig-loader-<name>.cql`
  attachment, so the IG Publisher compiles input/cql/<name>.cql, reports its errors and regenerates
  the ELM, dataRequirement, parameter and depends-on entries. The narrative is dropped, since it
  describes MADiE's content.
* Library and Measure: MADiE's `<br />` spacers in their markdown are dropped (#61; the ci-build's IG
  Publisher stops on raw HTML in a description).
* Measure -> input/resources/measure/<name>.json, with id set to the name and the narrative dropped
  (as -ExtractMatBundle did). A Measure titled with its bare name is retitled "<name> Measure", since
  its Library has the same title and the publisher rejects duplicate titles. A measure from
  bundles/mat/measures-clinician or measures-hospital gets one useContext for its intended venue, EC
  (eligible clinician) or EH (eligible hospital), in the cqm-publishablemeasure intendedVenue slice;
  any venue MADiE gave it is replaced (MADiE's has the display 'Venue' and the CQF Measures code
  system, issue #50).

Libraries whose canonical isn't under this IG's base (FHIRHelpers, FHIRCommon, USCoreCommon...) come
from the IG's dependency packages and are skipped; --include-external extracts them too.
CQMCommon, which this IG has retired, isn't extracted either, and a library that still includes it is
reported: its CQL has to be moved to CQMConcepts and CQMElements again (cqmcommon-migration.md).

A shared library (CQMConcepts, FHIRBuilders...) is in every package that uses it. If input/cql already
has different CQL for it (apart from line endings), at a different version or the same one, it is left
alone and reported; --force replaces it. A Library or Measure whose only change is `date` (MADiE's export
time) is not rewritten, and a Library whose CQL is unchanged keeps the JSON already in the IG (another
package may carry the same shared library with other metadata); --force replaces it.

The IG keeps one version of each library: the shared library baseline (tag shared-libraries-baseline), or
for a library outside it, the highest version any measure package carries. A measure that includes another
version older than the kept one has its `include` updated to the kept version (in its CQL and its
Library's depends-on canonicals), and the update is listed at the end of the run, to be recorded on the
"Library version issues" issue. An include of a newer version than the kept one is left alone and reported
(it won't compile in the IG). MADiE's own copies of a dependency package library (USQualityCoreCommon
0.1.000 and 0.2.000 under this IG's canonical) aren't extracted: includes of them are updated to the
package's library (fhir.onc."us-quality-core".USQualityCoreCommon 0.5.0) and listed the same way. To take a library at the kept version from a package that has it, use --only,
for example:

    python scripts/extract_madie_export.py bundles/mat/measures-clinician/CMS0050FHIR-R1-MADiE.zip --only SupplementalDataElements

Problems are marked `!` as they happen and listed again at the end, and the exit status is then 1.

The test case export next to it (<export stem>-TestCases.zip, as for the shared library test packages) is
unpacked into input/tests/<library>/ with the cqf-skills madie skill's madie_to_vscode.py, where <library>
is the Measure's primary library. Failing that, a measure's test case export in the sibling test-cases
folder (bundles/mat/test-cases-clinician/CMS0002FHIR-R1-TestCaseExport.zip for
bundles/mat/measures-clinician/CMS0002FHIR-R1-MADiE.zip) is unpacked by import_madie_test_cases.py into
input/tests/measure/<library>/, with a Group of its patients. --no-test-cases skips this; --force
replaces existing test case folders.

Unlike -ExtractMatBundle, nothing is written next to the export: the zip is read in memory.

At the end it runs build_indexes.py, which regenerates the Measures and Libraries page indexes, and
build_issue_index.py, which regenerates the tables on the Content Issues page.
"""
import argparse
import base64
import copy
import glob
import json
import os
import re
import sys
import subprocess
import xml.etree.ElementTree as ET
import zipfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
from cqf_skill import run  # noqa: E402

INPUT = os.path.join(ROOT, 'input')
LIBRARY_DIR = os.path.join(INPUT, 'resources', 'library')
MEASURE_DIR = os.path.join(INPUT, 'resources', 'measure')
CQL_DIR = os.path.join(INPUT, 'cql')
TESTS_DIR = os.path.join(INPUT, 'tests')
FHIR_NS = '{http://hl7.org/fhir}'
# The intendedVenue useContext slice of the Quality Measure IG's cqm-publishablemeasure
USAGE_CONTEXT_TYPE = 'http://terminology.hl7.org/CodeSystem/usage-context-type'
VENUE_SYSTEM = 'http://hl7.org/fhir/uv/cqm/CodeSystem/intended-venue-codes'
VENUES = {'measures-clinician': 'ec', 'measures-hospital': 'eh'}  # the measure export folders


def ig_base():
    """This IG's canonical base, from the ImplementationGuide named in ig.ini."""
    with open(os.path.join(ROOT, 'ig.ini'), encoding='utf-8') as f:
        ig = re.search(r'^\s*ig\s*=\s*(\S+)', f.read(), re.M).group(1)
    url = ET.parse(os.path.join(ROOT, ig)).getroot().find(FHIR_NS + 'url').get('value')
    return url.split('/ImplementationGuide/')[0]


def read_bundle(zf):
    """The transaction Bundle at the root of a MADiE export zip."""
    for name in zf.namelist():
        if '/' in name or not name.endswith('.json'):
            continue
        resource = json.loads(zf.read(name).decode('utf-8'))
        if resource.get('resourceType') == 'Bundle':
            if resource.get('type') != 'transaction':
                sys.exit(f'{name}: not a transaction Bundle')
            return name, resource
    sys.exit('no Bundle (.json) at the root of the zip: is this a MADiE measure export?')


WARNINGS = []  # (export, message), listed again at the end of the run
UPGRADES = []  # (export, library, included library, from version, to version), listed at the end of the run
# Libraries MADiE also exports as its own copy, under this IG's canonical, that this IG takes from a dependency
# package instead: name -> (qualified name for the include, package version, package canonical).
PACKAGE_LIBRARIES = {
    'USQualityCoreCommon': ('fhir.onc."us-quality-core".USQualityCoreCommon', '0.5.0',
                            'http://fhir.org/guides/onc/us-quality-core/Library/USQualityCoreCommon'),
}
# Libraries this IG has retired: they aren't extracted, and a library that still includes one is reported,
# since its CQL has to be moved off it again (see input/pagecontent/cqmcommon-migration.md).
RETIRED = {'CQMCommon'}
INCLUDE = re.compile(r"^(\s*include\s+)([A-Za-z_]\w*)(\s+version\s+')([^']+)(')", re.M)


def warn(log, export, message):
    log.append(f'  ! {message}')
    WARNINGS.append((os.path.relpath(export, ROOT), message))


def same_text(a, b):
    """Equal apart from line endings (git may check files out with CRLF; MADiE writes LF)."""
    return a.replace(b'\r\n', b'\n') == b.replace(b'\r\n', b'\n')


def write_json(path, resource):
    """Write the resource unless the file already has it. `date` (MADiE's export time) is ignored in the
    comparison, so re-exporting an unchanged library doesn't rewrite it."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if os.path.exists(path):
        with open(path, encoding='utf-8-sig') as f:
            existing = json.load(f)
        strip = lambda r: {k: v for k, v in r.items() if k != 'date'}  # noqa: E731
        if strip(existing) == strip(resource):
            return 'unchanged'
        status = 'updated'
    else:
        status = 'new'
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write(json.dumps(resource, indent=2, ensure_ascii=False) + '\n')
    return status


def cql_version(path):
    with open(path, encoding='utf-8-sig') as f:
        m = re.search(r"^\s*library\s+\S+\s+version\s+'([^']+)'", f.read(), re.M)
    return m.group(1) if m else None


def version_key(version):
    return tuple(int(p) if p.isdigit() else p for p in re.split(r'[.-]', version))


def update_includes(lib, data, base, log, export):
    """Point includes of an older version of a library this IG keeps (in input/cql) at the kept version,
    in the CQL and in the Library's depends-on canonicals. Returns the CQL."""
    name = lib['name']
    text = data.decode('utf-8')
    changed = {}

    def sub(m):
        included, version = m.group(2), m.group(4)
        if included in RETIRED:
            warn(log, export, f'Library {name}: includes {included} {version}, which this IG has retired; '
                 "move it off the library (it won't compile)")
            return m.group(0)
        if included in PACKAGE_LIBRARIES:
            qualified, kept, canonical = PACKAGE_LIBRARIES[included]
            changed[included] = (version, kept, canonical)
            UPGRADES.append((os.path.relpath(export, ROOT), name, included, version, f'{qualified} {kept}'))
            log.append(f'      Library {name}: include {included} {version} (MADiE copy) updated to {qualified} {kept}')
            return m.group(1) + qualified + m.group(3) + kept + m.group(5)
        kept_path = os.path.join(CQL_DIR, included + '.cql')
        kept = cql_version(kept_path) if included != name and os.path.exists(kept_path) else None
        if kept is None or kept == version:
            return m.group(0)
        if version_key(version) > version_key(kept):
            warn(log, export, f'Library {name}: includes {included} {version}, newer than the {kept} this IG '
                 "keeps; left alone (it won't compile)")
            return m.group(0)
        changed[included] = (version, kept, f'{base}/Library/{included}')
        UPGRADES.append((os.path.relpath(export, ROOT), name, included, version, kept))
        log.append(f'      Library {name}: include {included} {version} updated to {kept}')
        return m.group(1) + included + m.group(3) + kept + m.group(5)

    text = INCLUDE.sub(sub, text)
    for ra in lib.get('relatedArtifact', []):
        for included, (old, new, canonical) in changed.items():
            if ra.get('resource') == f'{base}/Library/{included}|{old}':
                ra['resource'] = f'{canonical}|{new}'
    return text.encode('utf-8')


def drop_valueless_copyright(resource, log):
    """MADiE writes a copyright it doesn't have as `_copyright` with a data-absent-reason extension and no
    value. IG Publisher 3.0.9 then fails on the null copyright (NullPointerException in
    PublisherIGLoader.loadResourceContent), so leave it out."""
    if 'copyright' not in resource and '_copyright' in resource:
        del resource['_copyright']
        log.append(f'      {resource["resourceType"]} {resource["name"]}: dropped _copyright (no value; '
                   'the publisher fails on it)')


BR_SPACER = re.compile(r'[ \t]*<br\s*/?>[ \t]*', re.IGNORECASE)


def drop_br_spacers(resource, log):
    """MADiE's editor puts `<br />` spacers between and after blocks of its markdown, and as empty table cells
    (#61). Markdown in FHIR can't have HTML, so the pages show them as text, and on the ci-build the IG
    Publisher stops the build when a description has any (DESCRIPTION_RAW_HTML). Each stands on a line of its
    own or in an otherwise empty cell, where the blank lines and cell borders already do its job, so drop
    them all, and the whitespace they leave at the start or end of a text."""
    count = 0

    def drop(text):
        # a spacer at the start or end of the text would leave blank lines there, which FHIR doesn't allow
        new, n = BR_SPACER.subn('', text)
        return (new.strip() if n else new), n

    def clean(x):
        nonlocal count
        if isinstance(x, dict):
            for k, v in x.items():
                if isinstance(v, str):
                    new, n = drop(v)
                    if n:
                        x[k], count = new, count + n
                else:
                    clean(v)
        elif isinstance(x, list):
            for i, v in enumerate(x):
                if isinstance(v, str):
                    new, n = drop(v)
                    if n:
                        x[i], count = new, count + n
                else:
                    clean(v)
    clean(resource)
    if count:
        log.append(f'      {resource["resourceType"]} {resource["name"]}: dropped {count} <br /> spacers (#61)')
    return count


def extract_library(lib, zf, force, log, export, base):
    lib = copy.deepcopy(lib)
    name, version = lib['name'], lib.get('version')
    cql = [c for c in lib.get('content', []) if c.get('contentType', '').split(';')[0].strip() == 'text/cql']
    if not cql or 'data' not in cql[0]:
        warn(log, export, f'Library {name}: no inline text/cql content, skipped')
        return
    data = base64.b64decode(cql[0]['data'])

    # MADiE also writes the CQL as cql/<name>-<version>.cql; they should agree.
    loose = f'cql/{name}-{version}.cql'
    if loose in zf.namelist() and not same_text(zf.read(loose), data):
        warn(log, export, f'Library {name}: the bundle CQL differs from {loose} in the zip; used the bundle')
    # A shared library is in every package that uses it. An older version than the one input/cql keeps is
    # left alone (before its includes are looked at, so they aren't reported as updated).
    cql_path = os.path.join(CQL_DIR, name + '.cql')
    existing = cql_version(cql_path) if os.path.exists(cql_path) else None
    if not force and existing and version and version_key(version) < version_key(existing):
        log.append(f'    Library {name} {version}: input/cql keeps the newer {existing}; left alone')
        return
    data = update_includes(lib, data, base, log, export)

    # Keep what input/cql has unless the export's CQL is the same (apart from line endings), or --force.
    cql_status = 'new'
    if os.path.exists(cql_path):
        with open(cql_path, 'rb') as f:
            existing_data = f.read()
        if same_text(existing_data, data):
            cql_status = 'unchanged'
        elif not force:
            if existing != version:
                warn(log, export, f'Library {name}: input/cql has version {existing}, the export has '
                     f'{version}; left alone (use --force to replace)')
            else:
                warn(log, export, f'Library {name}: input/cql has the same version ({version}) but different '
                     'CQL; left alone (use --force to replace)')
            return
        else:
            cql_status = 'updated'

    out = copy.deepcopy(lib)
    out['id'] = name
    out.pop('text', None)
    out['content'] = [{'id': f'ig-loader-{name}.cql'}]
    drop_valueless_copyright(out, log)
    drop_br_spacers(out, log)

    if cql_status != 'unchanged':
        os.makedirs(CQL_DIR, exist_ok=True)
        with open(cql_path, 'wb') as f:
            f.write(data)
    lib_path = os.path.join(LIBRARY_DIR, name + '.json')
    if cql_status == 'unchanged' and os.path.exists(lib_path) and not force:
        # The same CQL in another package (a shared library) may come with other Library metadata; keep the
        # Library already in the IG.
        lib_status = 'kept'
    else:
        lib_status = write_json(lib_path, out)
    log.append(f'    Library {name} {version}: library/{name}.json ({lib_status}), cql/{name}.cql ({cql_status})')


def venue_of(export):
    """'ec' or 'eh' for an export in bundles/mat/measures-clinician or measures-hospital, else None."""
    return VENUES.get(os.path.basename(os.path.dirname(os.path.abspath(export))))


def set_intended_venue(measure, venue):
    """Give the Measure one intendedVenue useContext (cqm-publishablemeasure), replacing any other venue.
    A new useContext goes where FHIR orders it, after description."""
    context = {
        'code': {'system': USAGE_CONTEXT_TYPE, 'code': 'venue', 'display': 'Clinical Venue'},
        'valueCodeableConcept': {'coding': [{'system': VENUE_SYSTEM, 'code': venue, 'display': venue.upper()}]},
    }
    kept = [u for u in measure.get('useContext', []) if (u.get('code') or {}).get('code') != 'venue']
    if 'useContext' in measure:
        measure['useContext'] = [context] + kept
        return measure
    after = next((k for k in ('description', 'contact', 'publisher', 'date', 'experimental', 'status')
                  if k in measure), None)
    out = {}
    for k, v in measure.items():
        out[k] = v
        if k == after:
            out['useContext'] = [context]
    out.setdefault('useContext', [context])
    measure.clear()
    measure.update(out)
    return measure


def extract_measure(measure, log, venue=None):
    name = measure['name']
    out = copy.deepcopy(measure)
    out['id'] = name
    out.pop('text', None)
    drop_valueless_copyright(out, log)
    drop_br_spacers(out, log)
    if venue:
        set_intended_venue(out, venue)
    # A MADiE test package titles the Measure and its Library both with the name, and the publisher
    # rejects two resources with the same title. A descriptive title is left as it is.
    if out.get('title', name) == name:
        out['title'] = f'{name} Measure'
    status = write_json(os.path.join(MEASURE_DIR, name + '.json'), out)
    log.append(f'    Measure {name} {measure.get("version")}: measure/{name}.json ({status})')
    libs = measure.get('library', [])
    return libs[0].split('|')[0].rstrip('/').split('/')[-1] if libs else None


def extract(export, base, args):
    log = [f'{os.path.relpath(export, ROOT)}']
    with zipfile.ZipFile(export) as zf:
        bundle_name, bundle = read_bundle(zf)
        log.append(f'  bundle: {bundle_name}')
        seen, measures = set(), []
        for entry in bundle.get('entry', []):
            r = entry.get('resource', {})
            rtype = r.get('resourceType')
            if args.only is not None:
                # Only the named libraries: no Measure and no test cases.
                if rtype == 'Library' and r.get('name') in args.only and r.get('name') not in seen:
                    seen.add(r.get('name'))
                    extract_library(r, zf, args.force, log, export, base)
                continue
            if rtype == 'Library':
                key = (r.get('url'), r.get('version'))
                if key in seen:
                    continue
                seen.add(key)
                if (r.get('name') in PACKAGE_LIBRARIES and not args.include_external
                        and (r.get('url') or '').startswith(base + '/')):
                    log.append(f'    skipped {r.get("name")} {r.get("version")} ({r.get("url")}): MADiE copy of a '
                               'dependency package library; includes of it point to the package')
                    continue
                if r.get('name') in RETIRED:
                    log.append(f'    skipped {r.get("name")} {r.get("version")}: retired in this IG')
                    continue
                if not args.include_external and not (r.get('url') or '').startswith(base + '/'):
                    log.append(f'    skipped {r.get("name")} {r.get("version")} ({r.get("url")}): '
                               'from a dependency package')
                    continue
                extract_library(r, zf, args.force, log, export, base)
            elif rtype == 'Measure':
                measures.append(r)
            else:
                warn(log, export, f'{rtype}/{r.get("id")}: not a Library or Measure, skipped')
        primary = [extract_measure(m, log, venue_of(export)) for m in measures]
        if args.only is not None:
            for missing in sorted(set(args.only) - seen):
                warn(log, export, f'Library {missing}: not in this export')
    print('\n'.join(log), flush=True)

    if args.no_test_cases or args.only is not None:
        return 0
    stem = os.path.splitext(export)[0]
    cases = stem + '-TestCases.zip'
    library = next((p for p in primary if p), None)
    if not os.path.exists(cases):
        folder, base = os.path.split(stem)
        measure_stem = re.sub(r'-MADiE.*$', '', base)
        kind = os.path.basename(folder)
        found = sorted(glob.glob(os.path.join(os.path.dirname(folder), kind.replace('measures-', 'test-cases-', 1),
                                              glob.escape(measure_stem) + '-TestCaseExport*.zip')))
        if not kind.startswith('measures-') or not found:
            print(f'  no test case export ({os.path.basename(cases)} or {measure_stem}-TestCaseExport.zip)')
            return 0
        print(f'  test cases: {os.path.basename(found[-1])} -> input/tests/measure/', flush=True)
        return subprocess.call([sys.executable, os.path.join(ROOT, 'scripts', 'import_madie_test_cases.py'),
                                found[-1]] + (['--force'] if args.force else []))
    if not library:
        msg = 'no Measure with a library, so the test cases were not unpacked'
        print(f'  ! {msg}')
        WARNINGS.append((os.path.relpath(export, ROOT), msg))
        return 1
    print(f'  test cases: {os.path.basename(cases)} -> input/tests/{library}/', flush=True)
    tool_args = [cases, '--library', library, '--tests', TESTS_DIR] + (['--force'] if args.force else [])
    return run('madie', 'madie_to_vscode', tool_args)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0],
                                 formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__)
    ap.add_argument('exports', nargs='+', help='MADiE measure export zip(s) (not the -TestCases zips)')
    ap.add_argument('--force', action='store_true',
                    help='replace shared libraries at a different version, and existing test case folders')
    ap.add_argument('--include-external', action='store_true',
                    help='also extract libraries from outside this IG (FHIRHelpers, FHIRCommon...)')
    ap.add_argument('--no-test-cases', action='store_true', help="don't unpack the -TestCases zip")
    ap.add_argument('--only', metavar='NAME[,NAME...]',
                    type=lambda s: {n.strip() for n in s.split(',') if n.strip()},
                    help='extract only these libraries (by name), not the Measure or its test cases; '
                         'used to take a shared library at the version the IG keeps from a package that has it')
    args = ap.parse_args()

    base = ig_base()
    rc = 0
    for export in args.exports:
        export = os.path.abspath(export)
        if export.endswith('-TestCases.zip'):
            continue
        rc |= extract(export, base, args) or 0
    for script in ('build_indexes.py', 'build_issue_index.py'):
        subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), script)])
    if UPGRADES:
        print(f'\n{len(UPGRADES)} include(s) updated to the version this IG keeps '
              '(record them on the "Library version issues" issue):')
        for export, name, included, old, new in UPGRADES:
            print(f'  {export}: {name} includes {included} {old} -> {new}')
    if WARNINGS:
        print(f'\n{len(WARNINGS)} warning(s):')
        for export, message in WARNINGS:
            print(f'  {export}: {message}')
        rc = rc or 1
    return rc


if __name__ == '__main__':
    sys.exit(main())
