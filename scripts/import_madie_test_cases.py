"""Unpack MADiE test case exports into the layout the VS Code CQL extension runs, with a Group per measure.

Usage, from the repo root:

    python scripts/import_madie_test_cases.py bundles/mat/test-cases-clinician/*.zip bundles/mat/test-cases-hospital/*.zip

For each MADiE test case export zip:

* The measure is the one whose url is the `measure` of the test cases' MeasureReports, matched against
  input/resources/measure/*.json. Its primary library (the Library named in Measure.library) names the
  test folder.
* The cqf-skills madie skill's madie_to_vscode.py unpacks it into input/tests/measure/<library>/: one
  folder per test case, named with the patient's id, with each resource of its bundle in its own
  <ResourceType>-<id>.json file. The `.madie` file (titles and series) is copied alongside.
* input/tests/measure/<library>/Group-<library>.json is written: a Group of every test case patient in
  the folder, with an artifact-testArtifact extension naming the Measure. Each member's display is the
  patient's name (MADiE sets it from the test case's series and title).

* input/tests/config.jsonc gets a `parameters` entry for each library under input/tests/measure: the
  Measurement Period its test cases' MeasureReports have (the period MADiE ran them with), as
  Interval[@<start>T00:00:00.000, @<end>T23:59:59.999]. Other entries in the file are kept, but its
  comments are not. A library whose test cases have different periods gets none, and is reported.

The test cases are brought in as exported: nothing is validated or corrected. --force replaces test
case folders that already exist (the Group is always rewritten from the folders present).
--config-only rewrites only the config.jsonc entries, from the test cases already unpacked.
"""
import argparse
import glob
import json
import os
import re
import sys
import zipfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cqf_skill import run  # noqa: E402

MEASURES_DIR = os.path.join(ROOT, 'input', 'resources', 'measure')
TESTS_DIR = os.path.join(ROOT, 'input', 'tests', 'measure')
CONFIG = os.path.join(ROOT, 'input', 'tests', 'config.jsonc')
TEST_ARTIFACT ='http://hl7.org/fhir/StructureDefinition/artifact-testArtifact'
UUID_RE = re.compile(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')


def measures_by_url():
    out = {}
    for path in glob.glob(os.path.join(MEASURES_DIR, '*.json')):
        with open(path, encoding='utf-8') as f:
            m = json.load(f)
        out[m['url']] = m
    return out


def measure_urls(zip_path):
    """The measure canonicals (without versions) the export's MeasureReports name."""
    urls = set()
    with zipfile.ZipFile(zip_path) as z:
        for name in z.namelist():
            parts = name.split('/')
            if len(parts) < 2 or not UUID_RE.match(parts[0]) or not name.endswith('.json'):
                continue
            bundle = json.loads(z.read(name).decode('utf-8', errors='replace'))
            for e in bundle.get('entry', []):
                r = e.get('resource') or {}
                if r.get('resourceType') == 'MeasureReport' and r.get('measure'):
                    urls.add(r['measure'].split('|')[0])
    return urls


def library_name(measure):
    return measure['library'][0].split('|')[0].rsplit('/', 1)[-1]


def patient_display(patient):
    for n in patient.get('name', []):
        text = n.get('text') or ' '.join(n.get('given', []) + ([n['family']] if n.get('family') else []))
        if text.strip():
            return text.strip()
    return None


def write_group(measure, library):
    folder = os.path.join(TESTS_DIR, library)
    members = []
    for case in sorted(os.listdir(folder)):
        path = os.path.join(folder, case, f'Patient-{case}.json')
        if not os.path.isfile(path):
            continue
        with open(path, encoding='utf-8') as f:
            patient = json.load(f)
        entity = {'reference': f'Patient/{patient["id"]}'}
        display = patient_display(patient)
        if display:
            entity['display'] = display
        members.append({'entity': entity})
    group = {
        'resourceType': 'Group',
        'id': library,
        'extension': [{'url': TEST_ARTIFACT, 'valueCanonical': measure['url']}],
        'active': True,
        'type': 'person',
        'actual': True,
        'member': members,
    }
    with open(os.path.join(folder, f'Group-{library}.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(group, f, indent=2, ensure_ascii=False)
        f.write('\n')
    return len(members)


def strip_jsonc(text):
    """JSONC to JSON: drop // and /* */ comments outside strings, and trailing commas."""
    text = re.sub(r'("(?:[^"\\]|\\.)*")|//[^\n]*|/\*.*?\*/', lambda m: m.group(1) or '', text, flags=re.S)
    return re.sub(r',(\s*[}\]])', r'\1', text)


def measurement_periods(library):
    """{(start, end)} of the library's test case MeasureReports."""
    periods = set()
    for path in glob.glob(os.path.join(TESTS_DIR, library, '*', 'MeasureReport-*.json')):
        with open(path, encoding='utf-8') as f:
            p = json.load(f).get('period') or {}
        periods.add((p.get('start'), p.get('end')))
    return periods


def write_config(problems):
    config = {}
    if os.path.isfile(CONFIG):
        with open(CONFIG, encoding='utf-8') as f:
            config = json.loads(strip_jsonc(f.read()) or '{}')
    entries = {e.get('library'): e for e in config.get('parameters', [])}
    for library in sorted(os.listdir(TESTS_DIR)):
        if not os.path.isdir(os.path.join(TESTS_DIR, library)):
            continue
        periods = measurement_periods(library)
        if len(periods) != 1 or None in next(iter(periods), (None,)):
            problems.append(f'{library}: test case MeasureReport periods {sorted(map(str, periods))}; '
                            'no Measurement Period written to config.jsonc')
            continue
        start, end = next(iter(periods))
        value = f'Interval[@{start[:10]}T00:00:00.000, @{end[:10]}T23:59:59.999]'
        entry = entries.setdefault(library, {'library': library})
        others = [p for p in entry.get('parameters', []) if p.get('name') != 'Measurement Period']
        entry['parameters'] = [{'name': 'Measurement Period', 'type': 'Interval<DateTime>', 'value': value}] + others
    config['parameters'] = sorted(entries.values(), key=lambda e: e.get('library') or '')
    with open(CONFIG, 'w', encoding='utf-8', newline='\n') as f:
        f.write('// The Measurement Period entries are written by scripts/import_madie_test_cases.py from the\n'
                "// test cases' MeasureReports: the period MADiE ran each measure's test cases with.\n")
        json.dump(config, f, indent=2, ensure_ascii=False)
        f.write('\n')
    print(f'{os.path.relpath(CONFIG, ROOT)}: Measurement Period for {len(entries)} libraries', flush=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('exports', nargs='*', help='MADiE test case export zip(s)')
    ap.add_argument('--force', action='store_true', help='replace test case folders that already exist')
    ap.add_argument('--config-only', action='store_true', help='only rewrite the config.jsonc entries')
    args = ap.parse_args()

    measures = measures_by_url()
    problems = []
    if args.config_only:
        args.exports = []
    for export in args.exports:
        name = os.path.basename(export)
        urls = measure_urls(export)
        found = [measures[u] for u in urls if u in measures]
        if len(urls) != 1 or len(found) != 1:
            problems.append(f'{name}: MeasureReports name {sorted(urls) or "no measure"}; '
                            f'{len(found)} of them in input/resources/measure')
            print(f'! {problems[-1]}', flush=True)
            continue
        measure = found[0]
        library = library_name(measure)
        print(f'{name} -> input/tests/measure/{library}/', flush=True)
        status = run('madie', 'madie_to_vscode',
                     [export, '--library', library, '--tests', TESTS_DIR] + (['--force'] if args.force else []))
        if status:
            problems.append(f'{name}: madie_to_vscode exited with {status}')
            print(f'! {problems[-1]}', flush=True)
        count = write_group(measure, library)
        print(f'  Group-{library}.json: {count} patients', flush=True)
    write_config(problems)

    if problems:
        print('\nProblems:')
        print('\n'.join(f'  {p}' for p in problems))
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
