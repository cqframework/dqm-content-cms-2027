# dqm-content-cms-2027
This repository contains draft CMS dQM measure content (using US Quality Core v0.5.0, US Core v6.1.0-derived, and CarinBB v2.1.1 models, based on FHIR R4 v4.0.1). 

> NOTE: This repository contains draft 2027AU measure content. All content is under development and included here for the purposes of testing only.

Commits to this repository will automatically trigger a build of the continuous integration build, available here:

https://build.fhir.org/ig/cqframework/dqm-content-cms-2027

## Terminology Expectations

The measures in this repository are tested against the latest terminology in the Value Set Authority Center
(VSAC), not a published annual update package. The testing manifest in this guide,
[MeasuresTestingManifest](input/resources/library/MeasuresTestingManifest.json), pins the versions. It lists the
clinician and hospital measures, each with its intended venue (EC or EH) in a `crmi-intendedUsageContext`
extension and its identifiers in `crmi-referenceIdentifier` extensions, and the codes they reference directly
(`cqf-directReferenceCode`). These two extensions pre-adopt CRMI 3.0.0 features
([#77](https://github.com/cqframework/dqm-content-cms-2027/issues/77),
[#79](https://github.com/cqframework/dqm-content-cms-2027/issues/79)).

It is a draft manifest. It pins every value set the measures use at the latest version available in
VSAC, drafts included (`draft` for a value set with a draft), and every code system at the latest version VSAC
supports. Its expansion parameters give these versions as `default-valueset-version` and `system-version`
parameters, with `activeOnly` and `includeDraft` both `true`. The guide's own expansion parameters
([Parameters-manifest](input/resources/parameters/Parameters-manifest.json)) set the same `activeOnly`,
`includeDraft` and code system versions, and pin no value set versions.

Value set expansions are not committed to this repository. VSAC content is licensed, and expansions cut off at
1000 codes caused phantom test failures. Instead, `scripts/fetch_vsac_expansions.py` asks VSAC to expand each
value set at the versions the manifest pins, and saves the complete expansions in
`input/vocabulary/valueset/expansions`. The VS Code CQL extension finds them there, and git ignores the folder.
Running the scripts requires a UMLS license and a VSAC API key, in the `VSAC_API_KEY` environment variable or
the file `~/.vsac-api-key`, and Python with a working certificate store (such as python.org's):

```
py -3 scripts/fetch_vsac_definitions.py
py -3 scripts/fetch_vsac_expansions.py
```

* `fetch_vsac_definitions.py` downloads the latest released definitions of the value sets the libraries
  reference, and finds each one's latest available version, drafts included. `build_testing_manifests.py` uses
  them to build the manifest. It isn't needed just to fetch expansions for
  a manifest that is already built.
* `fetch_vsac_expansions.py` expands every VSAC value set the manifest lists, fetching every page, so the
  expansions are complete. Run it again after the manifest changes. It only fetches expansions whose versions
  changed, and removes those the manifest no longer lists.

Eight of the nine value sets in [#24](https://github.com/cqframework/dqm-content-cms-2027/issues/24) are in VSAC
only as drafts, and are expanded at `draft`. The ninth, `2.16.840.1.113762.1.4.1190.63`, isn't in VSAC at all,
and has no expansion.
See [scripts/readme.md](scripts/readme.md) for details of each script, and the
[Manifest](https://build.fhir.org/ig/cqframework/dqm-content-cms-2027/terminology.html#manifest) section of the
guide's Terminology page for the manifest and how to retrieve expansions with them.

## Repository Structure

This repository is setup like any HL7 FHIR IG project but also includes the CQL files and test data which means the file structure will be as follows:

```
   |-- _genonce.bat
   |-- _genonce.sh
   |-- _refresh.bat
   |-- _refresh.sh
   |-- _updatePublisher.bat
   |-- _updatePublisher.sh
   |-- _updateCQFTooling.bat
   |-- _updateCQFTooling.sh
   |-- ig.ini
   |-- bundles
       |-- mat
           |-- <bundle files>
       |-- measure
           |-- <bundles>
   |-- input
       |-- dqm-content-cms-2027.xml
       |-- cql
           |-- <library name>.cql
       |-- pagecontent
       |-- resources
           |-- library
               |-- <library name>.json
           |-- measure
               |-- <measure name>.json
       |-- tests
           |-- measure
               |-- <measure name>
                   |-- <test case patient id>
                       |-- <test case resource files>
                   |-- ...
       |-- vocabulary
           |-- valueset
               |-- expansions
```

`input/vocabulary/valueset/expansions` is not committed. See [Terminology Expectations](#terminology-expectations)
to populate it.

## Extracting MAT Packages

CQF Tooling provides support for extracting a MAT exported package into the
directories of this repository so that the measure is included in the published
implementation guide. To do this, place the MAT export files (unzipped) in a
directory in the `bundles\mat` directory, and then run the following tooling
command:

```
[tooling-jar] -ExtractMatBundle bundles\mat\[bundle-directory]\[bundle-file]
```

For example:

```
input-cache\tooling-cli-3.9.1.jar -ExtractMATBundle bundles\mat\CLONE124_v6_03-Artifacts\measure-json-bundle.json
```

## Refresh IG Processing

CQF Tooling provides a "refresh" operation that performs the following functions:

* Translates and validates all CQL source files
* Encodes CQL and ELM content in the corresponding FHIR Library resources
* Refreshes generated content for each knowledge artifact (Library, Measure, PlanDefinition, ActivityDefinition) including parameters, dependencies, and effective data requirements

Whenever changes are made to the CQL, Library, or Measure resources, run the `_refresh` command to refresh the implementation guide content with the new content, and then run `_genonce` to run the publication tooling on the implementation guide (the same process that the continuous integration build uses to publish the implementation guide when commits are made to this repository).


## Measure Package Prep Process

1. Download Measure Zip folder to `bundles\mat` directory.
2. Unzip the folder, then unzip the MeasureExport and TestCaseExport folders within it.
3. Run `_updateCQFTooling.sh` script to ensure CQF tooling jar is present.
4. Update `_extractMATBundle.sh` so that `mat_bundle` points to the JSON file within the MeasureExport directory.
5. Run `_extractMATBundle.sh` to load Measure Resources.
6. Create a directory under `input\tests\measure` with the Measure ID.
7. Copy all files from the TestCaseExport directory to this newly created directory.
8. Update `_extractBundleResources.sh` so that `mat_bundle` points to this newly created directory.
9. Run `_extractBundleResources.sh` to populate test case resources.
10. Run `_refresh.sh` to refresh IG content.
