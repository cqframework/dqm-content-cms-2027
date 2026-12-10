{: toc}

### Measures

The measures in this guide, by CMS identifier. The NHSN measures, which have no CMS identifier, follow. The Venue column is the measure's intended venue, from its `intendedVenue` use context ([cqm-publishablemeasure](https://hl7.org/fhir/uv/cqm/StructureDefinition-cqm-publishablemeasure.html)): EC for eligible clinician measures and EH for eligible hospital measures. The clinician measures are in the Clinician Measures Testing Manifest and the hospital measures in the Hospital Measures Testing Manifest. [Content Issues](content-issues.html) lists the known problems in these measures and which measures each one affects.

{% include index-measures.xhtml %}

### Testing Manifests

These manifest libraries are draft manifests for [testing](https://hl7.org/fhir/uv/cqm/en/measure-conformance.html#testing) the measures, one for the clinician measures and one for the hospital measures. Each lists its measures, and every library, value set and code system the expressions they evaluate depend on (their effective data requirements). A `crmi-referenceSource` extension on each dependency names the measures that use it, or, for a value set that a grouping value set includes, the grouping value set. The manifests pin value sets to the latest version available in VSAC, drafts included, and code systems to the latest version VSAC supports. The contained expansion parameters carry both, and `activeOnly` and `includeDraft`. The [Manifest](terminology.html#manifest) section of the Terminology page describes the manifests and how to retrieve the expansions they pin.

* [Clinician Measures Testing Manifest](Library-ClinicianMeasuresTestingManifest.html)
* [Hospital Measures Testing Manifest](Library-HospitalMeasuresTestingManifest.html)

### Test Measures

These measures carry the tests of the [Common libraries](libraries.html#common-libraries). They are not quality measures.

{% include index-test-measures.xhtml %}
