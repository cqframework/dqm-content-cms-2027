{: toc}

{: #terminology}

### CodeSystems

<table class="grid">
  <tr><th>CodeSystem</th><th>Description</th></tr>
{% include table-codesystems.xhtml %}
</table>

### ValueSets

<table class="grid">
  <tr><th>ValueSet</th><th>Description</th></tr>
{% include table-valuesets.xhtml %}
</table>

### Manifest
{: #manifest}

This guide has two testing manifests. They pin the terminology the measures are tested with: one manifest for the clinician measures, one for the hospital measures. They follow the [CMS Manifest Guidance](https://build.fhir.org/ig/cqframework/cms-qmd/manifest_guidance.html) of the CMS QMD IG, and are the "final draft" manifests for [testing](https://hl7.org/fhir/uv/cqm/en/measure-conformance.html#testing) described in the QM IG.

* [Clinician Measures Testing Manifest](Library-ClinicianMeasuresTestingManifest.html)
* [Hospital Measures Testing Manifest](Library-HospitalMeasuresTestingManifest.html)

#### Manifest Contents

Each manifest is a [CRMI manifest library](https://hl7.org/fhir/uv/crmi/StructureDefinition-crmi-manifestlibrary.html). It has these parts:

* **Measures.** A `composed-of` entry for each measure in the set, as `url|version`. The NHSN Hospital Onset Bacteremia measure is cited without a version, because its version isn't a valid canonical version ([#57](https://github.com/cqframework/dqm-content-cms-2027/issues/57)).
* **Dependencies.** A `depends-on` entry for each library, value set and code system the measures depend on. The dependencies are those in each measure's effective data requirements, which this guide's build generates from the CQL. They are what the expressions the measure evaluates use. A value set or library that a shared library declares but no evaluated expression uses isn't listed. The manifests add the following:
  * each measure's primary library;
  * the value sets that grouping value sets include;
  * the code systems that the value set definitions use.
* **Versions.**
  * Libraries are at the versions this guide includes.
  * Value sets are at their latest version in VSAC.
  * Code systems are at the latest version VSAC supports. This guide's [expansion parameters](#expansion-parameters) pin the same code system and value set versions. A few HL7 code systems use the versions the build resolved.
  * Value sets that VSAC doesn't have are unversioned ([#24](https://github.com/cqframework/dqm-content-cms-2027/issues/24)).
* **Sources.** A `crmi-referenceSource` extension on each dependency names an artifact that references it:
  * For a measure's dependency, it names the measure, with the path `library`.
  * For a value set that a grouping value set includes, it names the grouping value set, with the path `compose.include.valueSet`.
* **Expansion parameters.** A contained Parameters resource, which the `cqf-expansionParameters` extension references, has these parameters:
  * a `system-version` for each code system the value sets use;
  * a `default-valueset-version` for each value set.

The two measures whose CQL doesn't compile in this guide, CMS0136 and CMS0334 ([#21](https://github.com/cqframework/dqm-content-cms-2027/issues/21)), keep the effective data requirements MADiE packaged. Those cite the library versions before this guide updated their includes. Their manifest entries are corrected to the library versions this guide has.

#### Retrieving Expansions

The manifests pin versions, but don't carry expansions. VSAC content is licensed, so this guide doesn't include complete expansions. Expansions cut off at 1000 codes made tests fail for data that was correct. Each tester instead retrieves the complete expansions from VSAC with their own API key, at the versions a manifest pins. This needs a UMLS license and a VSAC API key.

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

### Expansion Parameters
{: #expansion-parameters}

The following expansion parameters are used when expanding value sets in this implementation guide:

> **Why every value set is pinned.** These parameters pin the code systems, and they pin every VSAC value set this guide references, with the members of the grouping value sets. Each value set is pinned at its latest version in VSAC, the same version the [testing manifests](#manifest) pin.
>
> Without these pins, the build doesn't take a value set's version from VSAC. It takes it from the `us.nlm.vsac` package that this guide's dependencies bring in. For many value sets that version is years older than VSAC's: Encounter Inpatient was 20200307, while VSAC has 20260210. In the last build without the pins, 48 value sets the measures use had an older version in the guide's published manifest than in the testing manifests. Pinning every value set keeps the published manifest in step with the versions the measures are tested against.
>
> The IG Publisher's own version pinning is turned off (`pin-canonicals` is `pin-none`). With pinning on, the build adds a pin for each unversioned reference at the version it finds in its packages, and stops with an error when the manifest already pins another version. So these parameters also pin, by hand, the versions of the profiles and HL7 code systems that the build used to pin itself. Pinning in the input manifest used to work. This is a publisher regression ([#66](https://github.com/cqframework/dqm-content-cms-2027/issues/66)), and this approach is a workaround until the publisher is fixed.
>
> The value set pins are generated together with the testing manifests, from VSAC's latest definitions.

{% include expansion-params.xhtml %}
