"""Build the tables on the Content Issues page.

For each open content issue in https://github.com/cqframework/dqm-content-cms-2027/issues, works out which
measures it affects, and writes the two tables that input/pagecontent/content-issues.md includes:

  input/includes/index-issues.xhtml           each issue, who can address it, and how many measures it affects
  input/includes/index-measure-issues.xhtml   each measure, and the issues that affect it

Most issues are detected from the extracted content: the Measure and Library resources in input/resources
and the CQL in input/cql. A measure is affected directly (its own Measure, primary Library or CQL has the
problem) or through a library it includes, directly or indirectly. The rest are listed by hand in LISTED,
from the issue and its comments, because they come from translator messages or were found by reading the
logic. Update LISTED when an issue gains or loses a measure.

Issues that affect every measure are left out of the measure table and named in a note under it.
Add a new issue to COLUMNS, with a detector in library_issues or measure_issues, or its measures in LISTED.

  python scripts/build_issue_index.py           write the tables
  python scripts/build_issue_index.py --check   exit 1 if a table is out of date
  python scripts/build_issue_index.py --list    print each issue's measures
"""
import argparse
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_indexes as b  # noqa: E402

ISSUES = 'https://github.com/cqframework/dqm-content-cms-2027/issues/'
SUMMARY = os.path.join(b.INCLUDES, 'index-issues.xhtml')
OUT = os.path.join(b.INCLUDES, 'index-measure-issues.xhtml')

# Who can address each issue
MADIE, DEV, LIB, USQC, PUB, VSAC = ('MADiE team', 'Measure developer', 'Shared library developer',
                                   'US Quality Core', 'IG Publisher', 'VSAC')

# The issues in the table, in column order: number, short title, who can address it
COLUMNS = [
    (4, 'Malformed depends-on canonicals', [MADIE]),
    (5, "Publisher can't process US Quality Core result types", [PUB]),
    (6, 'Libraries without a contact', [MADIE]),
    (7, 'Measures without linkId extensions', [MADIE]),
    (8, 'Made-up identifier systems', [MADIE]),
    (9, 'Leading or trailing whitespace', [MADIE, DEV]),
    (13, 'CQL code name exported as the display', [MADIE]),
    (14, 'Made-up displays for the POA codes', [LIB]),
    (15, "ClaimCommon typo and hidden operand", [LIB]),
    (20, 'CQFMeasures profiles and extensions, not cqm 2.0.0', [MADIE]),
    (21, 'Older shared library versions', [DEV]),
    (22, "Wrong display for task-code fulfill", [USQC]),
    (24, 'Value sets the terminology server lacks', [VSAC, DEV]),
    (27, 'Citation URL with unencoded < and >', [DEV]),
    (31, 'Stratifiers without a code', [MADIE]),
    (32, 'Stratifiers all use Initial Population', [DEV]),
    (38, "Wrong SNOMED code for 'Entire right breast'", [DEV]),
    (40, 'Groups without a code', [MADIE]),
    (42, "'lte' in place of '<=' in a LOINC display", [DEV]),
    (46, 'Organization URLs without a scheme', [MADIE]),
    (48, 'Inactive SNOMED CT codes', [DEV]),
    (49, 'Operands that hide other identifiers', [DEV, LIB]),
    (50, 'Venue useContext', [MADIE]),
    (51, 'Duplicate supplemental data ids', [MADIE]),
    (52, "improvementNotation display 'decrease'", [MADIE]),
    (53, 'Code displays that differ from the code system', [DEV]),
    (56, 'UCUM system with a trailing slash', [MADIE]),
    (57, "Version 'Draft based on 0.0.000'", [DEV]),
    (58, "Names that don't follow CMS####FHIR", [DEV]),
    (60, 'Markup and escaping problems in text', [MADIE, DEV]),
    (61, 'HTML in markdown fields', [MADIE]),
    (63, 'Inconsistent measurement periods in the test data', [DEV]),
    (64, "v3-RoleCode versions VSAC lists that THO doesn't publish", [VSAC]),
    (65, "Latest VSAC code system versions tx.fhir.org doesn't have (tracking only)", [PUB]),
    (67, "Days supplied computed without CMD's dose casts", [DEV]),
    (68, "Supplemental data definitions not listed", [DEV]),
    (69, "Hospitalization start from First() of encounters ordered by end", [LIB, DEV]),
    (66, "Publisher won't keep the manifest's value set pins (worked around with pin-none)", [PUB]),
]

# Issues found from translator messages or by reading the logic: library or measure name -> issues.
LISTED = {
    # 21: the extraction script updated an older include (comments on #21)
    21: ['CMS0002FHIRPCSDepScreenAndFollowUp', 'CMS0022FHIRPCSBPScreeningFollowUp',
         'CMS0050FHIRReceiptofSpecialistReport', 'CMS0056FHIRFuncStatHipReplacement',
         'CMS0069FHIRPCSBMIScreenAndFollowUp', 'CMS0090FHIRFSAforHeartFailure', 'CMS0117FHIRChildImmunStatus',
         'CMS0122FHIRDiabetesAssessGT9Pct', 'CMS0128FHIRAntidepressantMgmt', 'CMS0129FHIRProstCaBoneScanUse',
         'CMS0131FHIRDiabetesEyeExam', 'CMS0133FHIRCataracts2040BCVA90Days', 'CMS0135FHIRACEIorARBorARNIforHF',
         'AHAOverall', 'CMS0136FHIRChildADHDMedFollowUp', 'CMS0137FHIRSUDTxInitEngagement',
         'CMS0139FHIRFallRiskScreening', 'CMS0142FHIRCommWithDrManagingDiab', 'CMS0143FHIRPOAGOpticNerveEval', 'CMS0144FHIRHFBetaBlockerForLVSD',
         'CMS0146FHIRApproTestPharyngitis', 'Antibiotic', 'CMS0149FHIRDementiaCognitiveAssess',
         'CMS0154FHIRAppropriateTxforURI', 'CMS0159FHIRDepRemissionat12Months', 'CMS0165FHIRControllingHighBP',
         'CMS0177FHIRChildMDDSuicideAssmt', 'CMS0314FHIRHIVViralSuppression', 'CMS0347FHIRStatinPreventionTxCVD',
         'CMS0645FHIRBoneDensityPCADTherapy', 'CMS0646FHIRIntravesicalBCGTherapy',
         'CMS0771FHIRUrinarySymptomScoreBPH', 'CMS0951FHIRKidneyHealthEvalforDiabetesOrHtn',
         'CMS1154ScreeningPrediabetesFHIR', 'CMS1157FHIRHIVRetention', 'CMS1188FHIRHIVSTITesting', 'JCCommon',
         'CMS0334FHIRPCCesareanBirth', 'CMS506FHIRSafeUseofOpioids', 'CMSFHIR0529HybridHospitalWideReadmission',
         'CMS816FHIRHHHypo', 'CMS819FHIRHHORAE', 'CMS826FHIRHHPI', 'CMSFHIR0844HybridHospitalWideMortality',
         'CMS877HHARMBFHIR', 'CMS986FHIRMalnutritionScore', 'CMS0996AptTxforSTEMIinED', 'CMS1017FHIRHHFI',
         'CMS1028FHIRPCSevereOBComps', 'PostopVTEFHIR', 'CMS1218FHIRHHRF', 'CMS1244FHIRECATHOQR',
         'CMS1264FHIRECATREHQR', 'CMS1317AdvancedCarePlanningFHIR', 'TobaccoCessationFHIR'],
    # 32, 38, 42, 27: found by reading the measure
    # 15: ClaimCommon's own CQL
    15: ['ClaimCommon'],
    # 14: CMS1028's own POA codes are exported with the same displays (comment on #14)
    14: ['CMS1028FHIRPCSevereOBComps'],
    27: ['CMS0056FHIRFuncStatHipReplacement'],
    32: ['CMS0074FHIRDentalCariesPrevention'],
    38: ['CMS0125FHIRBreastCancerScreen'],
    42: ['CMS0129FHIRProstCaBoneScanUse'],
    # 49: translator warnings ('An operand identifier ... is hiding another identifier')
    49: ['CMS0646FHIRIntravesicalBCGTherapy', 'AlaraCommonFunctions', 'PCMaternal', 'CMS506FHIRSafeUseofOpioids',
         'CMS832FHIRHHAKI', 'CMS871FHIRHHHyper', 'CMS1218FHIRHHRF', 'CMS1244FHIRECATHOQR',
         'CQMElements'],
    # 50: the MADiE packages with a venue useContext (the extraction script replaces it with a correct one)
    50: ['CMS1154ScreeningPrediabetesFHIR', 'CMSFHIR0529HybridHospitalWideReadmission',
         'CMSFHIR0844HybridHospitalWideMortality', 'CMS1317AdvancedCarePlanningFHIR'],
    # 53: code displays reported wrong (the code itself is wrong in CMS0877 and CMS1061)
    53: ['CMSFHIR0529HybridHospitalWideReadmission', 'CMSFHIR0844HybridHospitalWideMortality', 'CMS877HHARMBFHIR',
         'CMS1028FHIRPCSevereOBComps', 'PostopVTEFHIR', 'CMS1317AdvancedCarePlanningFHIR'],
    # 60: list and emphasis problems found once the fields render as markdown (comment on #60)
    60: ['CMS1028FHIRPCSevereOBComps', 'CMS819FHIRHHORAE', 'CMS1339FHIRGermline', 'NHSNHOB'],
    # 64: the 'Intensive Care Unit' value set (1029.206, including 1029.394) uses v3-RoleCode
    64: ['CQMConcepts'],
    # 63: test case periods other than 2028, or CQL defaults that disagree with the test cases
    63: ['CMS0022FHIRPCSBPScreeningFollowUp', 'CMS0951FHIRKidneyHealthEvalforDiabetesOrHtn',
         'CMS1173FHIRDiagnosticDelayVTE', 'CMSFHIR0529HybridHospitalWideReadmission',
         'CMSFHIR0844HybridHospitalWideMortality', 'NHSNAcuteCareHospitalMonthlyInitialPopulation', 'NHSNHOB',
         'CMS0156FHIRHighRiskMedsElderly'],
    # 67: CMS0156's medicationRequestPeriodInDays drops CMD's Range / SimpleQuantity casts on the dose
    67: ['CMS0156FHIRHighRiskMedsElderly'],
    # 68: restored SDE definitions the Measure doesn't list as supplemental data
    68: ['CMS1028FHIRPCSevereOBComps', 'CMS819FHIRHHORAE'],
    # 69: start of First(includedEncounters()) now that CQMElements 0.6.000 orders them by end
    69: ['CQMElements', 'CMS1017FHIRHHFI', 'CMS1218FHIRHHRF', 'CMS506FHIRSafeUseofOpioids', 'CMS816FHIRHHHypo',
         'CMS819FHIRHHORAE', 'CMS826FHIRHHPI', 'CMS877HHARMBFHIR', 'PostopVTEFHIR', 'TobaccoCessationFHIR'],
}

# 24: value sets the terminology server doesn't have
MISSING_VALUE_SETS = ['2.16.840.1.113762.1.4.1248.492', '2.16.840.1.113762.1.4.1248.477',
                      '2.16.840.1.113762.1.4.1248.479', '2.16.840.1.113762.1.4.1248.498',
                      '2.16.840.1.113762.1.4.1248.493', '2.16.840.1.113762.1.4.1248.495',
                      '2.16.840.1.113762.1.4.1248.478', '2.16.840.1.113762.1.4.1029.396',
                      '2.16.840.1.113762.1.4.1190.63']
# 65: code systems pinned to a version VSAC has and tx.fhir.org doesn't yet (direct-reference codes warn)
TX_LAGGING = {'http://hl7.org/fhir/sid/icd-10-cm', 'http://www.cms.gov/Medicare/Coding/ICD10',
              'http://www.ama-assn.org/go/cpt', 'http://www.cms.gov/Medicare/Coding/HCPCSReleaseCodeSets',
              'http://hl7.org/fhir/sid/cvx', 'urn:oid:2.16.840.1.113883.6.238'}
# 48: SNOMED CT codes inactive in the terminology server's release
INACTIVE_SNOMED = ['169331000', '258232002', '183944003']


# Issues with a Library resource's metadata, which don't pass to the measures that include the library
METADATA = {4, 6, 8, 9, 13}


def strings(node, path=''):
    """Every string in a resource, with its path."""
    if isinstance(node, dict):
        for k, v in node.items():
            yield from strings(v, f'{path}.{k}')
    elif isinstance(node, list):
        for i, v in enumerate(node):
            yield from strings(v, f'{path}[{i}]')
    elif isinstance(node, str):
        yield path, node


def cql_text(name):
    path = os.path.join(b.ROOT, 'input', 'cql', name + '.cql')
    if not os.path.exists(path):
        return ''
    with open(path, encoding='utf-8') as fh:
        text = fh.read()
    # drop comments, keeping strings (which can contain //, as URLs do)
    return re.sub(r'(\'(?:[^\'\\]|\\.)*\'|"(?:[^"\\]|\\.)*")|//[^\n]*|/\*.*?\*/', lambda m: m.group(1) or '', text,
                  flags=re.S)


def lagging_codes(resource):
    """Whether a resource has a direct-reference code from a TX_LAGGING code system."""
    return any(x.get('url', '').endswith('cqf-directReferenceCode')
               and x.get('valueCoding', {}).get('system') in TX_LAGGING for x in resource.get('extension', []))


def code_declarations(cql):
    """(name, code, declared display) for each code declaration."""
    return re.findall(r'^\s*code\s+"([^"]+)"\s*:\s*\'([^\']+)\'\s+from\s+(?:"[^"]+"|\w+)(?:\s+display\s+\'([^\']*)\')?',
                      cql, re.M)


def library_issues(lib, cql):
    """Issues found in one Library resource and its CQL."""
    found = set()
    if lib is not None:
        if any('madie.cms.gov/http' in r.get('resource', '') for r in lib.get('relatedArtifact', [])):
            found.add(4)
        if not lib.get('contact'):
            found.add(6)
        if any(i.get('system', '').startswith('https://madie.cms.gov/') for i in lib.get('identifier', [])):
            found.add(8)
        decls = {(c, n): d for n, c, d in code_declarations(cql)}
        for x in lib.get('extension', []):
            if x.get('url', '').endswith('cqf-directReferenceCode'):
                c = x.get('valueCoding', {})
                d = decls.get((c.get('code'), c.get('display')))
                if d is not None and d != c.get('display'):
                    found.add(13)  # the display is the CQL name, which differs from the declared display
        if any(s != s.strip() for p, s in strings(lib) if not p.startswith('.content')):
            found.add(9)
        if lagging_codes(lib):
            found.add(65)
    if re.search(r'^\s*using\s+USQualityCore\b', cql, re.M):
        found.add(5)
    if re.search(r'display\s+\'POA-', cql):
        found.add(14)
    if re.search(r'\."Fulfill"|^\s*code\s+"Fulfill"\s*:\s*\'fulfill\'', cql, re.M):
        found.add(22)
    if any(oid in cql for oid in MISSING_VALUE_SETS):
        found.add(24)
    if any(re.search(r"'" + c + r"'\s+from", cql) for c in INACTIVE_SNOMED):
        found.add(48)
    return found


def measure_issues(m):
    """Issues found in one Measure resource."""
    found = {66}   # 66: every measure's value set versions are pinned through the pin-none workaround
    if any(r.get('resource', '').find('madie.cms.gov/http') >= 0
           for c in m.get('contained', []) for r in c.get('relatedArtifact', [])):
        found.add(4)
    if any(lagging_codes(c) for c in m.get('contained', [])):
        found.add(65)
    groups = m.get('group', [])
    link = lambda e: any(x.get('url', '').endswith('linkId') for x in e.get('extension', []))
    if any(not link(g) or any(not link(p) for p in g.get('population', [])) for g in groups):
        found.add(7)
    if any(i.get('system', '').startswith('https://madie.cms.gov/') for i in m.get('identifier', [])):
        found.add(8)
    for path, s in strings({k: v for k, v in m.items() if k not in ('contained', 'text')}):
        if s != s.strip():
            found.add(9)
        if '++' in s:
            found.add(60)
        if re.search(r'<(br|p|ul|li|a)\b', s):
            found.add(61)
    if any('cqfmeasures' in p for p in m.get('meta', {}).get('profile', [])):
        found.add(20)
    if any(len(g.get('population', [])) > 1 and any('code' not in s for s in g.get('stratifier', []))
           for g in groups):
        found.add(31)
    if len(groups) > 1 and any('code' not in g for g in groups):
        found.add(40)
    for c in m.get('contact', []) + m.get('author', []):
        for t in c.get('telecom', []):
            if t.get('system') == 'url' and not re.match(r'\s*https?://', t.get('value', '')):
                found.add(46)
    ids = [s.get('id') for s in m.get('supplementalData', [])]
    if len(ids) != len(set(ids)):
        found.add(51)
    for g in groups:
        for x in g.get('extension', []) + m.get('extension', []):
            c = x.get('valueCodeableConcept', {}).get('coding', [{}])[0]
            if c.get('code') == 'decrease' and c.get('display') == 'decrease':
                found.add(52)
        for x in g.get('extension', []):
            c = x.get('valueCodeableConcept', {}).get('coding', [{}])[0]
            if c.get('system') == 'http://unitsofmeasure.org/':
                found.add(56)
    if m.get('improvementNotation', {}).get('coding', [{}])[0].get('display') == 'decrease':
        found.add(52)
    # NHSNHOB was exported as a draft; this guide gives it a proposed version (libraries.md)
    if not re.match(r'\d', m.get('version', '0')) or m['name'] == 'NHSNHOB':
        found.add(57)
    if not re.match(r'CMS\d{4}FHIR', m['name']) or (b.cms_id(m) or '').replace('CMS', '') != \
            next((i['value'].replace('CMS', '') for i in m.get('identifier', [])
                  if i.get('system', '').endswith('/shortName')), (b.cms_id(m) or '').replace('CMS', '')):
        found.add(58)
    title, pub = m.get('title', ''), m.get('publisher', '')
    if '\\&' in title or re.search(r'\S(FHIR)$', title) or '&amp;' in pub or any(
            '\\&' in r.get('display', '') for r in m.get('relatedArtifact', [])):
        found.add(60)
    return found


def build():
    measures = b.load('measure')
    libraries = b.load('library')
    includes = b.cql_includes()
    lib_name = lambda url: url.rstrip('/').split('/')[-1].split('|')[0]
    real = sorted((mid for mid in measures if not mid.endswith('Tests')),
                  key=lambda mid: (b.cms_key(b.cms_id(measures[mid])), mid.lower()))
    columns = [n for n, *_ in COLUMNS]

    lib_found = {}
    for name in set(libraries) | set(includes):
        found = library_issues(libraries.get(name), cql_text(name))
        for n, names in LISTED.items():
            if name in names:
                found.add(n)
        lib_found[name] = found

    direct, through = {}, {}
    for mid in real:
        m = measures[mid]
        primary = lib_name(m['library'][0])
        d = measure_issues(m) | lib_found.get(primary, set())
        for n, names in LISTED.items():
            if mid in names:
                d.add(n)
        t = set()
        for inc in b.closure(primary, includes):
            if inc in b.COMMON or inc in libraries or inc in includes:
                t |= lib_found.get(inc, set()) - METADATA
        direct[mid] = d & set(columns)
        through[mid] = (t - d) & set(columns)
    return measures, real, direct, through


def render(measures, real, direct, through):
    """The issue summary table and the measure-by-issue table."""
    every = [n for n, *_ in COLUMNS if all(n in direct[mid] for mid in real)]
    count = lambda n, which: sum(1 for mid in real if n in which[mid])
    link = lambda n: f'<a href="{ISSUES}{n}">#{n}</a>'

    rows = []
    for n, title, who in COLUMNS:
        d, t = count(n, direct), count(n, through)
        affected = ('all' if n in every else f'{t} through a library' if not d
                    else str(d) + (f' (+{t} through a library)' if t else ''))
        rows.append([link(n), b.e(title), ', '.join(who), affected])
    summary = b.table(['Issue', 'Problem', 'Who can address it', 'Measures affected'], rows)

    # matrix columns, grouped by who can address the issue (by the first party named)
    parties = [MADIE, DEV, LIB, USQC, VSAC, PUB]
    cols = sorted(((n, title, who) for n, title, who in COLUMNS
                   if n not in every and any(n in direct[mid] or n in through[mid] for mid in real)),
                  key=lambda c: (parties.index(c[2][0]), c[0]))
    groups = []
    for n, title, who in cols:
        if groups and groups[-1][0] == who[0]:
            groups[-1][1] += 1
        else:
            groups.append([who[0], 1])
    out = ['<table class="grid">',
           '  <tr><th rowspan="2">Measure</th>' + ''.join(
               f'<th colspan="{span}">{b.e(party)}</th>' for party, span in groups) + '<th rowspan="2">Issues</th></tr>',
           '  <tr>' + ''.join(f'<th><a href="{ISSUES}{n}" title="{b.e(title)}">{n}</a></th>'
                              for n, title, _ in cols) + '</tr>']
    for mid in real:
        cells = ''.join('<td style="text-align: center">'
                        + ('&#9679;' if n in direct[mid] else '&#9675;' if n in through[mid] else '') + '</td>'
                        for n, *_ in cols)
        total = len(direct[mid] | through[mid])
        out.append(f'  <tr><td>{b.link("Measure", mid, b.cms_id(measures[mid]) or mid)}</td>{cells}'
                   f'<td style="text-align: center">{total}</td></tr>')
    out.append('</table>')
    matrix = '\n'.join(out) + '\n'
    if every:
        matrix += ('<p>Not shown as columns, because every measure has them: '
                   + ', '.join(link(n) for n in every) + '. The Issues column counts them.</p>\n')
    return {SUMMARY: summary, OUT: matrix}


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--check', action='store_true', help='report whether the tables are out of date and exit 1 if so')
    ap.add_argument('--list', action='store_true', help="print each issue's measures")
    args = ap.parse_args()
    measures, real, direct, through = build()
    if args.list:
        for n, title, _ in COLUMNS:
            d = [b.cms_id(measures[m]) or m for m in real if n in direct[m]]
            t = [b.cms_id(measures[m]) or m for m in real if n in through[m]]
            print(f'#{n} {title}: {len(d)} direct {d}' + (f'; {len(t)} through a library {t}' if t else ''))
        return
    stale = []
    for path, text in render(measures, real, direct, through).items():
        old = open(path, encoding='utf-8').read() if os.path.exists(path) else None
        if old == text:
            continue
        stale.append(os.path.basename(path))
        if not args.check:
            with open(path, 'w', encoding='utf-8', newline='\n') as fh:
                fh.write(text)
    if args.check:
        if stale:
            print('Out of date (run python scripts/build_issue_index.py):', ', '.join(stale))
            sys.exit(1)
        print('Issue tables are up to date')
    else:
        print('Wrote', ', '.join(stale) if stale else 'nothing (the issue tables are up to date)')


if __name__ == '__main__':
    main()
