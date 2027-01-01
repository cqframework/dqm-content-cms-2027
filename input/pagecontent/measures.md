{: toc}

### Measures

The measures in this guide, by CMS identifier. The NHSN measures, which have no CMS identifier, follow. The Venue column is the measure's intended venue, from its `intendedVenue` use context ([cqm-publishablemeasure](https://hl7.org/fhir/uv/cqm/StructureDefinition-cqm-publishablemeasure.html)): EC for eligible clinician measures and EH for eligible hospital measures. The [testing manifest](#testing-manifests) records the same venue for each measure. [Content Issues](content-issues.html) lists the known problems in these measures and which measures each one affects.

{% include index-measures.xhtml %}

### Testing Manifests

This manifest library is a draft manifest for [testing](https://hl7.org/fhir/uv/cqm/en/measure-conformance.html#testing) the measures, clinician and hospital alike. It lists the measures, each with its intended venue (EC or EH) in a `crmi-intendedUsageContext` extension and its identifiers in `crmi-referenceIdentifier` extensions, every library, value set and code system the expressions they evaluate depend on (their effective data requirements), and the codes those expressions reference directly (`cqf-directReferenceCode`). A `crmi-referenceSource` extension on each dependency and each direct reference code names the measures that use it, or, for a value set that a grouping value set includes, the grouping value set. The manifest pins value sets to the latest version available in VSAC, drafts included, and code systems to the latest version VSAC supports. The contained expansion parameters carry both, and `activeOnly` and `includeDraft`. The [Manifest](terminology.html#manifest) section of the Terminology page describes the manifest and how to retrieve the expansions it pins.

* [Measures Testing Manifest](Library-MeasuresTestingManifest.html)

### Test Measures

These measures carry the tests of the [Common libraries](libraries.html#common-libraries). They are not quality measures and not part of the AU, so the [testing manifest](terminology.html) leaves them out. It lists the libraries they test.

{% include index-test-measures.xhtml %}
