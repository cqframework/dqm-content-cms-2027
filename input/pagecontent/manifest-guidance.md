{: toc}

This guide has two testing manifests. They pin the terminology the measures are tested with: one manifest for the clinician measures, one for the hospital measures. They follow the [CMS Manifest Guidance](https://build.fhir.org/ig/cqframework/cms-qmd/manifest_guidance.html) of the CMS QMD IG, and are the "final draft" manifests for [testing](https://hl7.org/fhir/uv/cqm/en/measure-conformance.html#testing) described in the QM IG.

* [Clinician Measures Testing Manifest](Library-ClinicianMeasuresTestingManifest.html)
* [Hospital Measures Testing Manifest](Library-HospitalMeasuresTestingManifest.html)

### Manifest Contents

Each manifest is a [CRMI manifest library](https://hl7.org/fhir/uv/crmi/StructureDefinition-crmi-manifestlibrary.html). It has these parts:

* **Measures.** A `composed-of` entry for each measure in the set, as `url|version`. The NHSN Hospital Onset Bacteremia measure is cited without a version, because its version isn't a valid canonical version ([#57](https://github.com/cqframework/dqm-content-cms-2027/issues/57)).
* **Dependencies.** A `depends-on` entry for each library, value set and code system the measures depend on. The dependencies are those in each measure's effective data requirements, which this guide's build generates from the CQL. They are what the expressions the measure evaluates use. A value set or library that a shared library declares but no evaluated expression uses isn't listed. The manifests add the following:
  * each measure's primary library;
  * the value sets that grouping value sets include;
  * the code systems that the value set definitions use.
* **Versions.**
  * Libraries are at the versions this guide includes.
  * Value sets are at their latest version in VSAC.
  * Code systems are at the latest version VSAC supports, which this guide's [expansion parameters](terminology.html#expansion-parameters) also pin. A few HL7 code systems use the versions the build resolved.
  * Value sets that VSAC doesn't have are unversioned ([#24](https://github.com/cqframework/dqm-content-cms-2027/issues/24)).
* **Sources.** A `crmi-referenceSource` extension on each dependency names an artifact that references it:
  * For a measure's dependency, it names the measure, with the path `library`.
  * For a value set that a grouping value set includes, it names the grouping value set, with the path `compose.include.valueSet`.
* **Expansion parameters.** A contained Parameters resource, which the `cqf-expansionParameters` extension references, has these parameters:
  * a `system-version` for each code system the value sets use;
  * a `default-valueset-version` for each value set.

The two measures whose CQL doesn't compile in this guide, CMS0136 and CMS0334 ([#21](https://github.com/cqframework/dqm-content-cms-2027/issues/21)), keep the effective data requirements MADiE packaged. Those cite the library versions before this guide updated their includes. Their manifest entries are corrected to the library versions this guide has.

### Retrieving Expansions

The manifests pin versions, but don't carry expansions. VSAC content is licensed, so this guide and its repository don't include complete expansions. Expansions cut off at 1000 codes made tests fail for data that was correct. Each tester instead retrieves the complete expansions from VSAC with their own API key, at the versions a manifest pins. This needs a UMLS license and a VSAC API key.

For each value set with a `default-valueset-version` parameter, request VSAC's expansion with these parameters:

```
GET https://cts.nlm.nih.gov/fhir/ValueSet/[oid]/$expand
    ?valueSetVersion=[the value set's default-valueset-version]
    &system-version=[each system-version parameter]
    &canonicalVersion=[each member's default-valueset-version, for a grouping value set]
    &count=1000&offset=[0, 1000, ...]
```

* **Grouping value set members.** A grouping value set's members are the value set dependencies whose `crmi-referenceSource` names it. VSAC takes their versions as `canonicalVersion`; it rejects `default-valueset-version`. Without them, VSAC expands the members at their latest versions, whatever the manifest pins.
* **Paging.** VSAC returns at most 1000 codes a request. Request pages until the codes received reach the expansion's `total`.

The [CMS Manifest Guidance](https://build.fhir.org/ig/cqframework/cms-qmd/manifest_guidance.html#nlm-manifest-guidance) covers these parameters in more detail.

In the repository, [`scripts/fetch_vsac_expansions.py`](https://github.com/cqframework/dqm-content-cms-2027/blob/main/scripts/fetch_vsac_expansions.py) does this for both manifests.
* **Where it saves them.** It saves each expansion to `input/vocabulary/valueset/expansions`, where the VS Code CQL extension finds them when it runs the measures. Git ignores that folder.
* **API key.** It reads the key from the `VSAC_API_KEY` environment variable or the file `~/.vsac-api-key`.
* **Re-runs.** It only fetches expansions whose versions changed, and removes those the manifests no longer list.

```
py -3 scripts/fetch_vsac_expansions.py
```

### Building the Manifests

[`scripts/build_testing_manifests.py`](https://github.com/cqframework/dqm-content-cms-2027/blob/main/scripts/build_testing_manifests.py) builds the manifests. It reads two things:
* the measures' effective data requirements in the build output;
* the latest VSAC value set definitions, which [`scripts/fetch_vsac_definitions.py`](https://github.com/cqframework/dqm-content-cms-2027/blob/main/scripts/fetch_vsac_definitions.py) downloads.

To rebuild them:
1. Build the guide.
2. Fetch the definitions.
3. Run the manifest script.
4. Fetch the expansions again.

```
py -3 scripts/fetch_vsac_definitions.py
py -3 scripts/build_testing_manifests.py
py -3 scripts/fetch_vsac_expansions.py
```
