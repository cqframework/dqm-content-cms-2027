{: toc}

The libraries in this guide fall into three levels:

* [Common libraries](#common-libraries) are infrastructure that any measure can use.
* [Shared libraries](#shared-libraries) are built by a measure developer and shared by several of that developer's measures.
* [Measure libraries](#measure-libraries) are the primary libraries of the measures.

The [test libraries](#test-libraries) test the Common libraries.

### Common Libraries

The Measures column counts the measures that use each library, directly or through another library. CQMCommon, which CQMConcepts, CQMElements and CQMInferences replace, is no longer in this guide: in Round 2 the measures that used it were moved to the newer libraries; see the [CQMCommon Migration Assessment](cqmcommon-migration.html).

**Round 2.** This version of the guide has the Round 2 versions of these libraries, the ones in the [Shared Library Index](https://build.fhir.org/ig/cqframework/cms-qmd/reference.html#shared-library-index) of the CMS QMD IG. Those versions apply the feedback from the Round 1 review; see [Changes from the Round 1 Review](https://build.fhir.org/ig/cqframework/cms-qmd/reference.html#changes-from-the-round-1-review). They are FHIRBuilders 0.2.000; CQMConcepts, CQMElements, CQMInferences, ClaimCommon and ClaimElements 0.6.000; MedicationCommon 0.3.000; SupplementalDataElements 6.2.000; and CQMUSQualityCoreCommon 0.1.000 and CQMCumulativeMedicationDuration 0.2.000, which are new. The measures include these versions in place of the Round 1 versions they were exported with ([#21](https://github.com/cqframework/dqm-content-cms-2027/issues/21)). CQMUSQualityCoreCommon and CQMCumulativeMedicationDuration replace the USQualityCoreCommon library published in US Quality Core 0.5.0 and the CumulativeMedicationDuration library published in US CQL 2.0.0. All 64 measures and libraries that included the published USQualityCoreCommon now include CQMUSQualityCoreCommon instead. What they use from it is unchanged in CQMUSQualityCoreCommon. The exception is `getId()`, which it removes: CMS0646, CMS1017 and NHSNACH used it to compare a reference with a resource id, and now use FHIRCommon's `references()` instead. NHSNACH also uses it to report the id in a diagnosis's encounter reference (`encounterReferenceId`), so it has a local copy of `getId()` for that (see below). The 15 measures and libraries that included the published CumulativeMedicationDuration include CQMCumulativeMedicationDuration instead. CMS0996 called `MedicationRequestPeriod()`, which CQMCumulativeMedicationDuration keeps only in its fluent form, so the call is written `medicationRequestPeriod()`. Unlike the USQualityCoreCommon change, this one can change results: `medicationRequestPeriod()` now converts a request's expected supply duration to days (it used the value as it was, whatever the unit), and both `medicationRequestPeriod()` and `medicationDispensePeriod()` count doses per day from timing codes, `when` and `dayOfWeek` as well as frequency, period and times of day. MADiE can't export CQMCumulativeMedicationDuration's test measure ([MADIE-2493](https://oncprojectracking.healthit.gov/support/browse/MADIE-2493)), so it and its test library and test cases were added to this guide from their development copies, with Library and Measure resources written for this guide rather than exported.

**`getId()`.** CQMUSQualityCoreCommon doesn't have the published USQualityCoreCommon's `getId()`, which returns everything after the last slash of a reference. Where a measure used it to compare a reference with a resource id, the comparison is now FHIRCommon's `references()`:

| Library | Round 1 | Round 2 |
|---|---|---|
| CMS0646FHIRIntravesicalBCGTherapy `getStagingProcedure` | `FirstBladderCancerStagingMP.id = StagingReference.reference.getId ( )` | `StagingReference.references ( FirstBladderCancerStagingMP )` |
| CMS1017FHIRHHFI `isActiveAtAdmission` | `medication.subject.reference.getId ( ) = Patient.id` | `medication.subject.references ( Patient )` |
| NHSNAcuteCareHospitalMonthlyInitialPopulation `getLocation` | `Locations.id = reference.reference.getId ( )` | `reference.references ( Locations )` |
{: .grid}

NHSNAcuteCareHospitalMonthlyInitialPopulation also uses `getId()` to report the id in a diagnosis's encounter reference (`encounterReferenceId`, in its two diagnosis definitions). That is a value it returns, not a comparison, so the library has a local copy of the published function, `define fluent function getId(uri String): Last(Split(uri, '/'))`, and those lines are as they were in Round 1. See also the [CQMCommon Migration Assessment](cqmcommon-migration.html#round-2-changes-to-the-common-libraries).

**Proposed versions.** Each measure library, and each library of a measure's own (AHAOverall, AdvancedIllnessandFrailty, Antibiotic, JCCommon and PCMaternal), that was changed from its Round 1 content to use the Round 2 libraries has a minor-incremented version with a `-proposed` suffix: 79 libraries and the 74 measures they belong to (CMS0002FHIRPCSDepScreenAndFollowUp 1.0.002 becomes 1.1.000-proposed, for example). The suffix marks the changes as proposed updates based only on the Round 2 common libraries; measure developers can use them as part of applying the Round 1 feedback. Each of these libraries has a NOTE giving the version it was submitted with for Round 1 review, and each change in its CQL has a `// Round 2:` comment that explains it and cites the related issues. NHSNHOB, exported as the draft `Draft based on 0.0.000` ([#57](https://github.com/cqframework/dqm-content-cms-2027/issues/57)), has `0.1.000-proposed` for both its library and its measure. The measures keep their version-specific identifiers from MADiE.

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
