"""List the code systems the referenced value sets' definitions use, and which have no system-version entry.

Usage, from the repo root, after fetch_vsac_definitions.py:

    python scripts/valueset_code_systems.py [--details FILE.json]

It reads the definitions in input/vocabulary/valueset-definitions (VSAC's latest versions, see
fetch_vsac_definitions.py): the `system` of each compose include and exclude, and the code system
`version` there, if any. Expansions are not used. Each code system is compared with the `system-version`
entries of output/Parameters-manifest.json.

For each code system it prints the number of value sets whose definitions use it, the code system
versions those definitions name, and whether the manifest has a system-version for it. --details writes,
for each code system, the value sets (with their latest VSAC version, the artifacts that reference them,
and the value sets that include them).
"""
import argparse
import collections
import json
import os
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
DEFS = os.path.join(ROOT, 'input', 'vocabulary', 'valueset-definitions')
MANIFEST = os.path.join(ROOT, 'output', 'Parameters-manifest.json')


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--details', help='write the value sets for each code system to this JSON file')
    args = ap.parse_args()

    with open(os.path.join(DEFS, 'index.json'), encoding='utf-8') as f:
        index = json.load(f)
    with open(MANIFEST, encoding='utf-8') as f:
        manifest = json.load(f)
    pinned = {}
    for p in manifest.get('parameter', []):
        if p.get('name') == 'system-version':
            url, _, version = (p.get('valueCanonical') or p.get('valueUri') or '').partition('|')
            pinned[url] = version

    systems = collections.defaultdict(lambda: {'valueSets': {}, 'versions': collections.Counter(),
                                                'unversioned': 0})
    for url, entry in index.items():
        with open(os.path.join(DEFS, entry['file']), encoding='utf-8') as f:
            vs = json.load(f)
        compose = vs.get('compose') or {}
        for part in compose.get('include', []) + compose.get('exclude', []):
            system = part.get('system')
            if not system:
                continue
            s = systems[system]
            if url not in s['valueSets']:
                s['valueSets'][url] = entry
            if part.get('version'):
                s['versions'][part['version']] += 1
            else:
                s['unversioned'] += 1

    def row(system):
        s = systems[system]
        versions = ', '.join(f'{v} ({n})' for v, n in sorted(s['versions'].items())) or '-'
        if s['unversioned']:
            versions += f'; no version ({s["unversioned"]})'
        return f'| `{system}` | {len(s["valueSets"])} | {versions} |'

    missing = sorted(s for s in systems if s not in pinned)
    present = sorted(s for s in systems if s in pinned)
    print(f'{len(index)} value set definitions (VSAC latest), using {len(systems)} code systems.\n')
    print(f'Code systems with no system-version in {os.path.relpath(MANIFEST, ROOT)} ({len(missing)}):\n')
    print('| Code system | Value sets | Versions named in the definitions (includes/excludes) |')
    print('| --- | --- | --- |')
    print('\n'.join(row(s) for s in missing))
    print(f'\nCode systems with a system-version ({len(present)}):\n')
    print('| Code system | Value sets | Versions named in the definitions (includes/excludes) | system-version |')
    print('| --- | --- | --- | --- |')
    print('\n'.join(f'{row(s)} {pinned[s]} |' for s in present))

    if args.details:
        with open(args.details, 'w', encoding='utf-8', newline='\n') as f:
            json.dump({s: {'systemVersion': pinned.get(s),
                           'versions': dict(systems[s]['versions']),
                           'unversioned': systems[s]['unversioned'],
                           'valueSets': dict(sorted(systems[s]['valueSets'].items()))}
                       for s in sorted(systems)}, f, indent=1)
            f.write('\n')
    return 0


if __name__ == '__main__':
    sys.exit(main())
