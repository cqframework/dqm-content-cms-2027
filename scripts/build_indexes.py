"""Build the Measures and Libraries page indexes.

Reads the Measure and Library resources in input/resources and the CQL in input/cql, and writes
the index tables that input/pagecontent/measures.md and libraries.md include:

  input/includes/index-measures.xhtml           measures, by CMS ID (measures without one last)
  input/includes/index-test-measures.xhtml      measures that test the Common libraries
  input/includes/index-libraries-common.xhtml   infrastructure libraries usable by any measure, with the same
                                                links as the measure library index
  input/includes/index-libraries-shared.xhtml   developer libraries shared by several measures, by publisher,
                                                with the same links as the measure library index
  input/includes/index-libraries-measure.xhtml  the primary library of each measure, by CMS ID, with its
                                                version linked to its CQL on GitHub (BRANCH) and a link to
                                                its diff in the Round 1 to Round 2 pull request (PULL)
  input/includes/index-libraries-test.xhtml     the primary libraries of the test measures

A library is a Measure library if it is the primary library of a measure, a Test library if that
measure is a test measure (its name ends in Tests), a Common library if it is in COMMON below, and
a Shared library otherwise. Run it after extracting measures or libraries:

  python scripts/build_indexes.py           write the indexes
  python scripts/build_indexes.py --check   exit 1 if any index is out of date
"""
import argparse
import hashlib
import glob
import html
import json
import os
import re
import sys

CMS_ID = 'https://madie.cms.gov/measure/cmsId'

# The measure library index links each library's CQL in this branch, and its diff in the draft pull
# request that shows the changes from the Round 1 content (main) to the Round 2 content (round-2)
REPO = 'https://github.com/cqframework/dqm-content-cms-2027'
BRANCH = 'round-2'
PULL = 70


def cql_link(name, text):
    return f'<a href="{REPO}/blob/{BRANCH}/input/cql/{name}.cql">{text}</a>'


def diff_link(name, version, changed=False):
    # Only a library changed from its Round 1 content has a diff: a Common library (each is at its
    # Round 2 version, or new in Round 2), or a measure or shared library with a -proposed version.
    # GitHub anchors each file in a pull request's diff at diff-<SHA-256 of its path>
    if not changed and not (version or '').endswith('-proposed'):
        return '&#8212;'
    anchor = hashlib.sha256(f'input/cql/{name}.cql'.encode('utf-8')).hexdigest()
    return f'<a href="{REPO}/pull/{PULL}/files#diff-{anchor}">Diff</a>'

# Infrastructure libraries, usable by any measure
COMMON = ['CQMConcepts', 'CQMElements', 'CQMInferences', 'ClaimCommon', 'ClaimElements',
          'MedicationCommon', 'SupplementalDataElements', 'FHIRBuilders', 'CQMUSQualityCoreCommon',
          'CQMCumulativeMedicationDuration']

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INCLUDES = os.path.join(ROOT, 'input', 'includes')


def load(folder):
    out = {}
    for f in glob.glob(os.path.join(ROOT, 'input', 'resources', folder, '*.json')):
        with open(f, encoding='utf-8') as fh:
            r = json.load(fh)
        if any(c.get('code') == 'asset-collection' for c in (r.get('type') or {}).get('coding', [])):
            continue  # manifest libraries (build_testing_manifests.py) aren't CQL libraries
        out[r['id']] = r
    return out


def cql_includes():
    """Library name -> the names of the libraries its CQL includes (ignoring namespaced ones)."""
    out = {}
    for f in glob.glob(os.path.join(ROOT, 'input', 'cql', '*.cql')):
        with open(f, encoding='utf-8') as fh:
            text = fh.read()
        m = re.search(r'^\s*library\s+("?[\w.]+"?)', text, re.M)
        if not m:
            continue
        out[m.group(1).strip('"')] = set(re.findall(r'^\s*include\s+([A-Za-z]\w*)\s+version', text, re.M))
    return out


def closure(name, includes, seen=None):
    seen = set() if seen is None else seen
    for n in includes.get(name, ()):
        if n not in seen:
            seen.add(n)
            closure(n, includes, seen)
    return seen


def cms_id(measure):
    for i in measure.get('identifier', []):
        if i.get('system') == CMS_ID:
            return 'CMS' + i['value']
    return None


def cms_key(cid):
    m = re.match(r'CMS0*(\d+)', cid or '')
    return (0, int(m.group(1))) if m else (1, 0)


def e(s):
    return html.escape(html.unescape(s or ''), quote=False)  # some publishers are stored escaped


def link(kind, rid, text=None):
    return f'<a href="{kind}-{rid}.html">{e(text or rid)}</a>'


def summary(desc):
    """The first paragraph of a description, as plain text."""
    desc = (desc or '').strip().split('\n\n')[0]
    return ' '.join(re.sub(r'<[^>]+>', '', desc).split())


def venue(measure):
    """The intended venue (EC, EH) of a Measure's venue useContexts."""
    return ', '.join(c.get('display') or c.get('code', '').upper()
                     for u in measure.get('useContext', []) if (u.get('code') or {}).get('code') == 'venue'
                     for c in (u.get('valueCodeableConcept') or {}).get('coding', []))


def table(headers, rows):
    out = ['<table class="grid">', '  <tr>' + ''.join(f'<th>{h}</th>' for h in headers) + '</tr>']
    for r in rows:
        out.append('  <tr>' + ''.join(f'<td>{c}</td>' for c in r) + '</tr>')
    out.append('</table>')
    return '\n'.join(out) + '\n'


def build():
    measures = load('measure')
    libraries = load('library')
    includes = cql_includes()

    lib_name = lambda url: url.rstrip('/').split('/')[-1].split('|')[0]
    primary = {mid: lib_name(m['library'][0]) for mid, m in measures.items() if m.get('library')}
    measure_of = {lib: mid for mid, lib in primary.items()}
    is_test = lambda mid: mid.endswith('Tests')
    cid = {mid: cms_id(m) for mid, m in measures.items()}
    label = lambda mid: cid[mid] or mid
    order = lambda mid: (cms_key(cid[mid]), mid.lower())

    real = sorted((mid for mid in measures if not is_test(mid)), key=order)
    tests = sorted((mid for mid in measures if is_test(mid)), key=str.lower)

    # which real measures use each library, directly or through another library
    used_by = {}
    for mid in real:
        for n in closure(primary[mid], includes):
            used_by.setdefault(n, []).append(mid)

    def version(r):
        return e(r.get('version'))

    files = {}
    files['index-measures.xhtml'] = table(
        ['CMS ID', 'Measure', 'Venue', 'Version', 'Primary Library', 'Steward'],
        [[e(cid[mid]) or '&#8212;', link('Measure', mid, measures[mid].get('title') or mid),
          e(venue(measures[mid])) or '&#8212;', version(measures[mid]),
          link('Library', primary[mid]) if primary[mid] in libraries else e(primary[mid]),
          e(measures[mid].get('publisher'))] for mid in real])
    files['index-test-measures.xhtml'] = table(
        ['Measure', 'Version', 'Primary Library', 'Description'],
        [[link('Measure', mid, measures[mid].get('title') or mid), version(measures[mid]),
          link('Library', primary[mid]), e(summary(measures[mid].get('description')))] for mid in tests])

    missing = [n for n in COMMON if n not in libraries]
    if missing:
        sys.exit(f'Common libraries not found in input/resources/library: {missing}')
    common = sorted(COMMON, key=str.lower)
    files['index-libraries-common.xhtml'] = table(
        ['Library', 'Version', 'Diff', 'Description', 'Measures'],
        [[link('Library', n), cql_link(n, version(libraries[n])), diff_link(n, libraries[n].get('version'), True),
          e(summary(libraries[n].get('description'))),
          str(len(used_by.get(n, [])))] for n in common])

    shared = [n for n in libraries if n not in measure_of and n not in COMMON]
    by_publisher = {}
    for n in shared:
        by_publisher.setdefault(libraries[n].get('publisher') or 'Unknown publisher', []).append(n)
    parts = []
    for pub in sorted(by_publisher, key=str.lower):
        parts.append(f'<h4>{e(pub)}</h4>\n')
        parts.append(table(
            ['Library', 'Version', 'Diff', 'Description', 'Used by'],
            [[link('Library', n), cql_link(n, version(libraries[n])), diff_link(n, libraries[n].get('version')),
              e(summary(libraries[n].get('description'))),
              ', '.join(link('Measure', mid, label(mid)) for mid in sorted(used_by.get(n, []), key=order))
              or '&#8212;'] for n in sorted(by_publisher[pub], key=str.lower)]))
    files['index-libraries-shared.xhtml'] = '\n'.join(parts)

    files['index-libraries-measure.xhtml'] = table(
        ['CMS ID', 'Library', 'Version', 'Diff', 'Measure'],
        [[e(cid[mid]) or '&#8212;', link('Library', primary[mid]),
          cql_link(primary[mid], version(libraries[primary[mid]])),
          diff_link(primary[mid], libraries[primary[mid]].get('version')),
          link('Measure', mid, measures[mid].get('title') or mid)] for mid in real if primary[mid] in libraries])
    files['index-libraries-test.xhtml'] = table(
        ['Library', 'Version', 'Tests', 'Measure'],
        [[link('Library', primary[mid]), version(libraries[primary[mid]]),
          ', '.join(link('Library', n) for n in sorted(includes.get(primary[mid], ())) if n in COMMON) or '&#8212;',
          link('Measure', mid)] for mid in tests if primary[mid] in libraries])
    return files


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--check', action='store_true', help='report indexes that are out of date and exit 1')
    args = ap.parse_args()
    stale = []
    for name, text in build().items():
        path = os.path.join(INCLUDES, name)
        old = open(path, encoding='utf-8').read() if os.path.exists(path) else None
        if old == text:
            continue
        stale.append(name)
        if not args.check:
            with open(path, 'w', encoding='utf-8', newline='\n') as fh:
                fh.write(text)
    if args.check:
        if stale:
            print('Out of date (run python scripts/build_indexes.py):', ', '.join(stale))
            sys.exit(1)
        print('Indexes are up to date')
    else:
        print('Wrote', ', '.join(stale) if stale else 'nothing (indexes are up to date)')


if __name__ == '__main__':
    main()
