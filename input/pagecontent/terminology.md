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

This guide has one testing manifest. It pins the terminology the measures are tested with, for the clinician and hospital measures alike. It follows the [CMS Manifest Guidance](https://build.fhir.org/ig/cqframework/cms-qmd/manifest_guidance.html) of the CMS QMD IG, and is a draft manifest for [testing](https://hl7.org/fhir/uv/cqm/en/measure-conformance.html#testing) as described in the QM IG. As a draft manifest, it pins each value set at the latest version available in VSAC, drafts included.

* [Measures Testing Manifest](Library-MeasuresTestingManifest.html)

#### Manifest Contents

The manifest is a [CRMI manifest library](https://hl7.org/fhir/uv/crmi/StructureDefinition-crmi-manifestlibrary.html). It has these parts:

* **Measures.** A `composed-of` entry for each measure, as `url|version`. A [`crmi-intendedUsageContext`](https://hl7.org/fhir/uv/crmi/StructureDefinition-crmi-intendedUsageContext.html) extension on the entry gives the measure's intended venue: EC for an eligible clinician measure, EH for an eligible hospital measure. It is the same use context as the measure's `intendedVenue`, so a tester can select the clinician or hospital measures from the manifest. The entry's `label` is the measure's short name, from its `short-name` identifier (such as `CMS0002FHIR`). A `crmi-referenceIdentifier` extension on the entry gives each of the measure's identifiers, as the measure has them: its short name, version-independent and version-specific ids, CMS id, and CBE id where it has one. So a tester can find a measure in the manifest by any of them. `crmi-referenceIdentifier` is proposed in a CRMI 3.0.0 ballot comment and isn't defined yet, so the build reports an error for each identifier, which its QA report explains ([#79](https://github.com/cqframework/dqm-content-cms-2027/issues/79)). The NHSN Hospital Onset Bacteremia measure is cited without a version, because its version isn't a valid canonical version ([#57](https://github.com/cqframework/dqm-content-cms-2027/issues/57)).
* **Dependencies.** A `depends-on` entry for each library, value set and code system the measures depend on. The dependencies are those in each measure's effective data requirements, which this guide's build generates from the CQL. They are what the expressions the measure evaluates use. A value set or library that a shared library declares but no evaluated expression uses isn't listed. The manifest adds the following:
  * each measure's primary library;
  * the value sets that grouping value sets include;
  * the code systems that the value set definitions use;
  * the [Common libraries](libraries.html#common-libraries) that the test measures test, with the libraries they include, even where no measure uses them yet.

  The test measures themselves, and their test libraries, aren't in the manifest: they aren't part of the AU.
* **Direct reference codes.** A [`cqf-directReferenceCode`](https://hl7.org/fhir/extensions/StructureDefinition-cqf-directReferenceCode.html) extension for each code the measures reference directly (a CQL `code` declaration), from each measure's effective data requirements. A `depends-on` entry can't cite a code, so the manifest lists them as the measures' effective data requirements do. Each code's system is a code system dependency. Where measures give a code different displays (such as `Male` and `Male (finding)`), the manifest uses the one most of them give.
* **Versions.**
  * Libraries are at the versions this guide includes.
  * Value sets are at the latest version available in VSAC, drafts included. A value set with a draft is pinned at `draft`, VSAC's version for it. This includes value sets that exist in VSAC only as drafts ([#24](https://github.com/cqframework/dqm-content-cms-2027/issues/24)).
  * Code systems are at the latest version VSAC supports. This guide's [expansion parameters](#expansion-parameters) pin the same code system versions. A few HL7 code systems use the versions the build resolved.
  * A value set that VSAC doesn't have at all is unversioned ([#24](https://github.com/cqframework/dqm-content-cms-2027/issues/24)).
* **Resource types.** Every `composed-of` and `depends-on` entry has a [`cqf-resourceType`](https://hl7.org/fhir/extensions/StructureDefinition-cqf-resourceType.html) extension on its `resource` element. It names the type of the artifact cited: `Measure`, `Library`, `ValueSet` or `CodeSystem`. A canonical alone doesn't always show the type: a code system's canonical can be a URL such as `http://loinc.org` or an OID.
* **Sources.** A `crmi-referenceSource` extension on each dependency names an artifact that references it:
  * For a measure's dependency, it names the measure, with the path `library`.
  * For a value set that a grouping value set includes, it names the grouping value set, with the path `compose.include.valueSet`.
  * For a direct reference code, a `crmi-referenceSource` extension on the code (its `valueCoding`) names each measure that uses it, with the path `library`. This pre-adopts CRMI 3.0.0-ballot, which allows the extension on a Coding. CRMI 2.0.0, which this guide uses, allows it only on a RelatedArtifact, so the build reports an error for each code, which its QA report explains ([#77](https://github.com/cqframework/dqm-content-cms-2027/issues/77)).
* **Expansion parameters.** A contained Parameters resource, which the `cqf-expansionParameters` extension references, has these parameters:
  * `activeOnly` and `includeDraft`, both `true`: expansions include active codes only, and drafts are used;
  * a `system-version` for each code system the value sets use;
  * a `default-valueset-version` for each value set.

The two measures whose CQL doesn't compile in this guide, CMS0136 and CMS0334 ([#21](https://github.com/cqframework/dqm-content-cms-2027/issues/21)), keep the effective data requirements MADiE packaged. Those cite the library versions before this guide updated their includes. Their manifest entries are corrected to the library versions this guide has.

#### Retrieving Expansions

The manifest pins versions, but doesn't carry expansions. VSAC content is licensed, so this guide doesn't include complete expansions. Expansions cut off at 1000 codes made tests fail for data that was correct. Each tester instead retrieves the complete expansions from VSAC with their own API key, at the versions the manifest pins. This needs a UMLS license and a VSAC API key.

For each value set with a `default-valueset-version` parameter, request VSAC's expansion with these parameters:

```
GET https://cts.nlm.nih.gov/fhir/ValueSet/[oid]/$expand
    ?valueSetVersion=[the value set's default-valueset-version]
    &activeOnly=[the activeOnly parameter]
    &system-version=[each system-version parameter]
    &canonicalVersion=[each member's default-valueset-version, for a grouping value set]
    &count=1000&offset=[0, 1000, ...]
```

* **Drafts.** VSAC expands a draft with `valueSetVersion=draft`. VSAC doesn't accept `includeDraft` together with `valueSetVersion`, and doesn't accept a draft as a `canonicalVersion`. So when a grouping value set has a member pinned at `draft`, leave out `valueSetVersion` and that member's `canonicalVersion`, and pass `includeDraft=true`. VSAC then expands the grouping value set's latest version, using its members' drafts. Check that the version it expands is the one the manifest pins. Without `includeDraft`, VSAC uses only released versions. Its default for `activeOnly` is `true`.
* **Grouping value set members.** A grouping value set's members are the value set dependencies whose `crmi-referenceSource` names it. VSAC takes their versions as `canonicalVersion`; it rejects `default-valueset-version`. Without them, VSAC expands the members at their latest versions, whatever the manifest pins.
* **Paging.** VSAC returns at most 1000 codes a request. Request pages until the codes received reach the expansion's `total`.

The [CMS Manifest Guidance](https://build.fhir.org/ig/cqframework/cms-qmd/manifest_guidance.html#nlm-manifest-guidance) covers these parameters in more detail.

### Expansion Parameters
{: #expansion-parameters}

The following expansion parameters are used when expanding value sets in this implementation guide:

> **Why no value set is pinned.** These parameters set `activeOnly` and `includeDraft` to `true`, as the [testing manifest](#manifest) does, and pin the code system versions. They don't pin value set versions. So each value set is expanded at the latest version available, drafts included. The testing manifest records those versions as its pins.
>
> The IG Publisher's own version pinning is turned off (`pin-canonicals` is `pin-none`). With pinning on, the build would pin each value set at the version in the `us.nlm.vsac` package that this guide's dependencies bring in, not VSAC's. For many value sets that version is years older: Encounter Inpatient is 20200307 in the package, while VSAC has 20260210. The publisher also stops with an error when the manifest pins a different version from the package's. That is a publisher regression: pinning in the input manifest used to work ([#66](https://github.com/cqframework/dqm-content-cms-2027/issues/66)). Until the publisher is fixed, these parameters pin by hand the versions of the profiles and HL7 code systems that the build used to pin itself.

{% include expansion-params.xhtml %}
