{: toc}

The libraries in this guide fall into three levels:

* [Common libraries](#common-libraries) are infrastructure that any measure can use.
* [Shared libraries](#shared-libraries) are built by a measure developer and shared by several of that developer's measures.
* [Measure libraries](#measure-libraries) are the primary libraries of the measures.

The [test libraries](#test-libraries) test the Common libraries.

### Common Libraries

The Measures column counts the measures that use each library, directly or through another library. CQMCommon, which CQMConcepts, CQMElements and CQMInferences replace, is no longer in this guide: in Round 2 the measures that used it were moved to the newer libraries; see the [CQMCommon Migration Assessment](cqmcommon-migration.html).

**Round 2.** This version of the guide has the Round 2 versions of the common libraries, the ones in the [Shared Library Index](https://build.fhir.org/ig/cqframework/cms-qmd/reference.html#shared-library-index) of the CMS QMD IG. Those versions apply the feedback from the Round 1 review; see [Changes from the Round 1 Review](https://build.fhir.org/ig/cqframework/cms-qmd/reference.html#changes-from-the-round-1-review). FHIRBuilders 0.3.000, CQMElements 0.9.000 and CQMInferences 0.8.000 are later than the versions in that index: they work around a translator issue that MADiE's next release would hit, with no change in results ([Round 2 changes to the Common libraries](cqmcommon-migration.html#round-2-changes-to-the-common-libraries)). The measures include these versions in place of the Round 1 versions they were exported with ([#21](https://github.com/cqframework/dqm-content-cms-2027/issues/21)), and include CQMUSQualityCoreCommon and CQMCumulativeMedicationDuration in place of the libraries published in US Quality Core 0.5.0 and US CQL 2.0.0; see [Round 2 changes to the Common libraries](cqmcommon-migration.html#round-2-changes-to-the-common-libraries). MADiE can't export CQMCumulativeMedicationDuration's test measure ([MADIE-2493](https://oncprojectracking.healthit.gov/support/browse/MADIE-2493)), so it and its test library and test cases were added to this guide from their development copies, with Library and Measure resources written for this guide rather than exported.

**Proposed versions.** Each measure and shared library in this repository that was updated to use the Round 2 common libraries has a minor-incremented version with a `-proposed` suffix (e.g. CMS0002FHIRPCSDepScreenAndFollowUp 1.0.002 becomes 1.1.000-proposed). The suffix marks the changes as proposed updates based only on the Round 2 common libraries; measure developers can use them as part of applying the Round 1 feedback. Each of these libraries has a NOTE giving the version it was submitted with for Round 1 review, and each change in its CQL has a `// Round 2:` comment that explains it and cites the related issues. NHSNHOB, exported as the draft `Draft based on 0.0.000` ([#57](https://github.com/cqframework/dqm-content-cms-2027/issues/57)), has `0.1.000-proposed` for its library and its measure. The measures keep their version-specific identifiers from MADiE.

In the indexes below, the version links to the library's CQL in the `round-2` branch on GitHub, and Diff links to its changes from the Round 1 content in the [Round 2 pull request](https://github.com/cqframework/dqm-content-cms-2027/pull/70). CQMUSQualityCoreCommon and CQMCumulativeMedicationDuration are new in Round 2, so their diffs show the whole library.

{% include index-libraries-common.xhtml %}

### Shared Libraries

Grouped by publisher. Used by lists the measures that use each library, directly or through another library. Only the libraries changed for the Round 2 common libraries, those with a `-proposed` version, have a diff.

**Round 2 hospitalization logic.** Two shared libraries build their encounter populations with `CQMElements."Inpatient Hospitalization Encounters"`, which keeps each inpatient encounter as the population member, with its linked encounters, so that CQMElements' `hospitalization()` can be used ([CQMCommon Migration Assessment](cqmcommon-migration.html#status)):

* **JCCommon** (CMS0071 and CMS0072): `"Ischemic Stroke Encounter"` comes from the nonelective inpatient encounters with their ED and observation encounters, in place of `"Hospitalization Encounters"` over all three with a filter on the type of each group's last encounter.
* **PCMaternal** (CMS0334 and CMS1028): its drafted logic is enabled. The delivery encounters come from the inpatient encounters with their ED, OB triage and observation encounters, and `hospitalizationWithEDOBTriageObservation()` is `hospitalization()`, in place of linking at most one observation and one ED or OB triage visit from raw retrieves. CMS0334 now compiles, for the first time in this guide.

{% include index-libraries-shared.xhtml %}

### Measure Libraries

The primary library of each measure, by CMS identifier.

**Round 2 hospitalization logic.** Seven measures had a local `hospitalizationWithPriorEDAndObservation()`, which grouped each inpatient encounter with the ED and observation encounters that started before it, again on every call: CMS0506, CMS0816, CMS0819, CMS0826, CMS0877, CMS1336 (TobaccoCessationFHIR) and CMS1017. Each now builds its inpatient population once with `CQMElements."Inpatient Hospitalization Encounters"`, as the shared libraries above do, uses CQMElements' `hospitalization()` in place of the helper, and no longer has the helper ([CQMCommon Migration Assessment](cqmcommon-migration.html#measures-with-a-local-hospitalization-helper)). PostopVTE (CMS1061) and CMS1218 had local helpers of the same kind, linking ED and outpatient surgery encounters, and observation and outpatient surgery encounters, and are migrated the same way. CMS0871, CMS0832 and CMS0986 build their populations the same way, in their move off CQMCommon.

{% include index-libraries-measure.xhtml %}

### Test Libraries

FHIRBuildersTests is a MADiE draft, so its Measure has the version `Draft based on 0.0.000` ([#57](https://github.com/cqframework/dqm-content-cms-2027/issues/57)). It can't be released until MADiE's engine has the fix for [MADIE-2450](https://oncprojectracking.healthit.gov/support/projects/MADIE/issues/MADIE-2450) ([cql-execution#391](https://github.com/cqframework/cql-execution/issues/391)), which makes some of its tests fail in MADiE.

{% include index-libraries-test.xhtml %}
