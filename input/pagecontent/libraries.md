{: toc}

The libraries in this guide fall into three levels:

* [Common libraries](#common-libraries) are infrastructure that any measure can use.
* [Shared libraries](#shared-libraries) are built by a measure developer and shared by several of that developer's measures.
* [Measure libraries](#measure-libraries) are the primary libraries of the measures.

The [test libraries](#test-libraries) test the Common libraries.

### Common Libraries

The Measures column counts the measures that use each library, directly or through another library. CQMCommon is being replaced by CQMConcepts, CQMElements and CQMInferences; see the [CQMCommon Migration Assessment](cqmcommon-migration.html).

**Round 2.** This version of the guide is being updated to the Round 2 versions of these libraries, the ones in the [Shared Library Index](https://build.fhir.org/ig/cqframework/cms-qmd/reference.html#shared-library-index) of the CMS QMD IG. Those versions apply the feedback from the Round 1 review; see [Changes from the Round 1 Review](https://build.fhir.org/ig/cqframework/cms-qmd/reference.html#changes-from-the-round-1-review). FHIRBuilders (0.2.000), CQMConcepts (0.6.000), CQMElements (0.6.000), CQMInferences (0.6.000), ClaimCommon (0.6.000), ClaimElements (0.6.000), MedicationCommon (0.3.000) and SupplementalDataElements (6.2.000) are at their Round 2 versions. The other libraries stay at their Round 1 versions until their Round 2 test packages are loaded.

{% include index-libraries-common.xhtml %}

### Shared Libraries

Grouped by publisher. Used by lists the measures that use each library, directly or through another library.

{% include index-libraries-shared.xhtml %}

### Measure Libraries

The primary library of each measure, by CMS identifier.

{% include index-libraries-measure.xhtml %}

### Test Libraries

FHIRBuildersTests is a MADiE draft, so its Measure has the version `Draft based on 0.0.000` ([#57](https://github.com/cqframework/dqm-content-cms-2027/issues/57)). It can't be released until MADiE's engine has the fix for [MADIE-2450](https://oncprojectracking.healthit.gov/support/projects/MADIE/issues/MADIE-2450) ([cql-execution#391](https://github.com/cqframework/cql-execution/issues/391)), which makes some of its tests fail in MADiE.

{% include index-libraries-test.xhtml %}
