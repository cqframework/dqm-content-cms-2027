# Test Case Comparison Process

This repository provides a workflow for comparing expected and actual results for measure test cases. The process generates a comparison file at `./scripts/comparison/output_results.csv` that summarizes PASS/FAIL for each population result.

## Workflow Steps

1. **Run the CQL plugin**  
   Execute the CQL plugin to generate actual test results for each measure. This will create files in the `./input/tests/results` directory.

2. **Run the scripts in order:**
   - **Step 1:** `extract_population_expected.py`  
     Parses expected results from MeasureReport files and Measure resources.  
     _Only rerun when MeasureReport expected results change._
   - **Step 2:** `extract_population_actual.py`  
     Parses actual results from the output of the CQL plugin in `./input/tests/results/{MeasureName}.txt`.  
     _Rerun whenever these result files change._
   - **Step 3:** `compare_results.py`  
     Compares expected and actual results, producing the summary file `./scripts/comparison/output_results.csv`.  
     _Rerun whenever either expected or actual results change._

## Script Descriptions

### `extract_population_expected.py`
- Reads MeasureReport JSON files and corresponding Measure resources.
- Extracts population codes and criteria expressions as display names.
- Outputs a CSV of expected results to `./scripts/comparison/expected_results.csv`.

### `extract_population_actual.py`
- Reads actual result files from `./input/tests/results`.
- Parses population results for each test case, handling boolean and list values.
- Outputs a CSV of actual results to `./scripts/comparison/actual_results.csv`.

### `compare_results.py`
- Compares expected and actual results by measure name, guid, and display name.
- Outputs a summary CSV to `./scripts/comparison/output_results.csv` with PASS/FAIL status for each population.
- Prints the number and percentage of PASS and FAIL items to the terminal.

## Reproducing Results Without Running CQL

To quickly reproduce the comparison results without running the CQL plugin:
- Extract `./scripts/results-connectathon-2025-09-13.zip` to `./input/tests/results`.
- This will populate the results directory with sample data, allowing you to run the scripts and generate `./scripts/comparison/output_results.csv
# Packaging and checking test cases

These use the cqf-skills skills' scripts, found in the Claude Code plugin cache or in a cqf-skills
clone named by the `CQF_SKILLS` environment variable (see `cqf_skill.py`).

`import_madie_test_cases.py` unpacks MADiE measure test case exports into
`input/tests/measure/<library>/`, one folder per test case with one FHIR resource per file, and
writes `Group-<library>.json` there with each test case patient as a member. It finds the measure
from the test cases' MeasureReports. It also sets each measure's Measurement Period in
`input/tests/config.jsonc` to the period its test cases were run with in MADiE (`--config-only` rewrites
just that). The test cases are brought in as exported, not checked:

```
python scripts/import_madie_test_cases.py bundles/mat/test-cases-clinician/*.zip bundles/mat/test-cases-hospital/*.zip
```

`extract_madie_export.py` runs it for a measure package whose test case export is in the matching
`test-cases-*` folder.

`make_test_case_zip.py` packages a folder of CQL test cases (one subfolder per case, one FHIR
resource per JSON file, as the CQL VS Code extension reads them) as a zip for MADiE's test case
import, in the layout of a MADiE export, and checks it against MADiE's import rules. It writes the
zip into the test case folder, next to its README:

```
python scripts/make_test_case_zip.py input/tests/ClaimElementsTests
```

Its warnings about references to resources the case doesn't contain are real: MADiE leaves those
resources out of execution.

`cqf_skill.py <skill> <script>` runs any of the skills' scripts, for example checking a measure's
results against its test cases' expected counts the way MADiE does:

```
python scripts/cqf_skill.py madie check_results input/tests/HOB input/tests/results/HOB.txt --populations input/tests/HOB/populations.json
```

# Measures and Libraries page indexes

`build_indexes.py` writes the index tables that `input/pagecontent/measures.md` and `libraries.md`
include, into `input/includes/index-*.xhtml`: the measures by CMS ID, the test measures, and the
Common, Shared (by publisher), Measure and Test libraries. The Common libraries are listed in the
script's `COMMON`; a library that is no measure's primary library and isn't Common is Shared.
`extract_madie_export.py` runs it at the end of each extraction. To run it by hand, or to check
that the indexes are current:

```
python scripts/build_indexes.py
python scripts/build_indexes.py --check
```

# Content Issues page tables

`build_issue_index.py` writes the two tables that `input/pagecontent/content-issues.md` includes:
`input/includes/index-issues.xhtml` (each open issue, who can address it, and how many measures it
affects) and `input/includes/index-measure-issues.xhtml` (each measure and the issues that affect it).
Most issues are detected from the extracted resources and CQL; those that come from translator
messages or from reading the logic are listed by hand in the script's `LISTED`. When a new issue is
logged, add it to `COLUMNS` with either a detector or its measures in `LISTED`.
`extract_madie_export.py` runs it after `build_indexes.py`. To run it by hand, or to check it:

```
python scripts/build_issue_index.py
python scripts/build_issue_index.py --check
python scripts/build_issue_index.py --list
```

# Value set definitions and their code systems

`fetch_vsac_definitions.py` downloads VSAC's latest released definition (its `compose`, not an expansion) of
every value set the libraries and measures reference, and of every value set those include, into
`input/vocabulary/valueset-definitions/`. VSAC doesn't serve a draft's definition, so it also asks VSAC for each
value set's latest available version, drafts included (`$expand?includeDraft=true`), which is `draft` when the
value set has one. `index.json` records both, as `version` and `latest`. That folder is not in the repository, because VSAC content
needs a UMLS licence. The script reads a VSAC API key from `VSAC_API_KEY` or `~/.vsac-api-key`. It needs
a Python with a working certificate store, such as python.org's (`py -3`).

`valueset_code_systems.py` lists the code systems those definitions use, and which of them have no
`system-version` entry in `output/Parameters-manifest.json`:

```
py -3 scripts/fetch_vsac_definitions.py
python scripts/valueset_code_systems.py
```

`build_testing_manifests.py` writes the testing manifest library
(`input/resources/library/MeasuresTestingManifest.json`), a CRMI manifest library for testing the clinician and
hospital measures. It lists the measures (composed-of), each with a `crmi-intendedUsageContext` extension for
its intended venue (the measure's own venue `useContext`, EC or EH), a `crmi-referenceIdentifier` extension for
each of its identifiers (a proposed CRMI 3.0.0 extension, #79), and its short-name identifier as the
`label`, and every library, value set and code system they depend on (depends-on), each with a `crmi-referenceSource`
for every measure that uses it. The shared libraries' test measures (`*Tests`) aren't part of the AU and are left out, but the libraries they test (<X> for <X>Tests, with its includes) are listed even where no measure uses them yet. Every entry has a `cqf-resourceType` extension on its `resource` naming the type of the artifact (Measure, Library, ValueSet or CodeSystem). A value set that a grouping value set includes cites the grouping value set
instead, with the path `compose.include.valueSet`, so the manifest records each grouping value set's members. A measure's dependencies are those in its effective data requirements in the
build output (`output/Measure-<id>.json`), the dependencies of the expressions it evaluates, with its primary
library and the code systems its value sets' definitions use. The codes the measures reference directly, from
the same effective data requirements, are `cqf-directReferenceCode` extensions on the manifest, each with a
`crmi-referenceSource` on its `valueCoding` for every measure that uses it (which pre-adopts CRMI 3.0.0-ballot,
#77). It is a draft manifest:
value sets are at the latest version available in VSAC, drafts included, and code systems at the versions the
expansion manifest pins, else those in `output/Parameters-manifest.json`. The contained expansion parameters
carry `activeOnly` and `includeDraft` (both true), a `system-version` for each value set code system and a
`default-valueset-version` for each value set. The script also sets `activeOnly` and `includeDraft` in the
guide's own expansion parameters (`input/resources/parameters/Parameters-manifest.json`) and removes any
`default-valueset-version` there, keeping the other entries, so the build expands the latest versions too. The
guide sets `pin-canonicals` to `pin-none`, because the publisher's own pinning would pin value sets at the
`us.nlm.vsac` package's versions, often years older than VSAC's, and doesn't honour other versions pinned in the
manifest ([#66](https://github.com/cqframework/dqm-content-cms-2027/issues/66)). So the profile
(`default-canonical-version`) and HL7 code system pins it used to add are kept in that file by hand, until the
publisher is fixed. Run it after `fetch_vsac_definitions.py` and a build:

```
python scripts/build_testing_manifests.py
```

# Value set expansions

`fetch_vsac_expansions.py` expands, with VSAC's `$expand`, every VSAC value set the testing manifest lists, at the
version their `default-valueset-version` parameters pin and with their `system-version` code system versions. For a
grouping value set it also passes each member's pinned version, as `canonicalVersion` (VSAC's name for it; VSAC
doesn't take `default-valueset-version`), and it passes `activeOnly`. VSAC doesn't take `includeDraft` with
`valueSetVersion`, nor a draft as a `canonicalVersion`: a value set pinned at `draft` is expanded with
`valueSetVersion=draft`, and a grouping value set with a member pinned at `draft` with `includeDraft=true` and no
version, checking that VSAC expands the pinned version. The members are the value sets whose `crmi-referenceSource` in the
manifest names the grouping value set. It fetches every page, so the expansions are complete, not cut off at 1000
codes. It writes them to `input/vocabulary/valueset/expansions` (ignored by git), where the VS Code CQL extension
finds them. Run it after `build_testing_manifests.py`,
with the VSAC API key in `VSAC_API_KEY` or `~/.vsac-api-key`:

```
py -3 scripts/fetch_vsac_expansions.py [--refresh]
```
