{: toc}

### Status

CQMCommon is deprecated. In Round 2 this guide removed it and moved every library that used it to CQMConcepts and CQMElements. The rest of this page is the assessment as it was written before that work, with the Round 2 notes added. The measures are authored in MADiE, so their developers need to make the same changes there. A measure extracted again from a package that still includes CQMCommon would bring it back, so the extraction script reports any library that includes it, and doesn't extract CQMCommon itself.

| Library | Change made |
|---|---|
| The 36 libraries that included CQMCommon without using it: the 35 listed [below](#libraries-that-include-cqmcommon-without-using-it) (CMS0334 among them) and CMS0142 | The include is deleted |
| NHSNACH | The `Encounter Inpatient`, `Emergency Department Visit` and `Observation Services` value sets come from CQMConcepts |
| CMS1017, CMS1061 (PostopVTE) | The include is deleted: `lengthInDays()` now resolves to the identical function in CQMConcepts |
| CMS0136 | `ToDateInterval` is CQMConcepts' `toDateInterval()`, and `GetLocation` is a lookup in the query. The assessment missed one more function CQMCommon 5.2.000 removed, `hasPrincipalDiagnosisOf()`; CMS0136 now defines it locally, as CMS1244 and CMS1264 do, from the claim diagnosis or the encounter's billing diagnosis of rank 1. CMS0136 now compiles, for the first time in this guide |
| JCCommon, CMS0071, CMS0072 | JCCommon's `"Ischemic Stroke Encounter"` population is built with `CQMElements."Inpatient Hospitalization Encounters"`, over the nonelective inpatient encounters and the ED and observation encounters, in place of `"Hospitalization Encounters"` over all three filtered on the type of each group's last encounter ([below](#approach)). `hospitalizationWithObservation()` is `hospitalization()`, and CMS0072's `hospitalizationWithObservation().lengthInDays()` is `hospitalizationLengthOfStay()`. JCCommon's unused `fromDayOfStartOfHospitalizationToDayAfterAdmission()` takes a US Quality Core Encounter, and its duplicate definition in the export is removed |
| CMS0871, CMS0832, CMS0986 | The inpatient population is built with `CQMElements."Inpatient Hospitalization Encounters"` (new in 0.6.000), over the inpatient encounters and the ED and observation encounters, and `hospitalizationWithObservation()` is `hospitalization()`. That function keeps each inpatient encounter as the population member, with the encounters linked to it, so the measures' existing filters and episode selection don't change |
| CMS0529, CMS0844 | Their `"Hospitalization Encounters"` grouping adds observation and outpatient surgery encounters to the inpatient and ED ones. The episode selection is unchanged (groups whose last encounter is inpatient). `hospitalizationWithObservationAndOutpatientSurgeryService()` is `hospitalization()`, its `lengthInDays()` is `hospitalizationLengthOfStay()`, and `edVisit()` is CQMElements' |
| PCMaternal, CMS0334, CMS1028 | PCMaternal doesn't use CQMCommon, but its `hospitalizationWithEDOBTriageObservation()` used the same approach, so it is migrated too ([below](#pcmaternal-cms0334-and-cms1028)). Its drafted logic is enabled: `"Encounter With Age Range"` is built with `CQMElements."Inpatient Hospitalization Encounters"`, over the inpatient encounters and the ED, OB triage and observation encounters, and the helper, which keeps its name, is `hospitalization()`. Its own `Encounter Inpatient` and `Observation Services` value sets, the same as CQMConcepts', are no longer used and are removed. CMS1028 doesn't change. CMS0334's `lastGravida()`, `lastHistoryPretermBirth()`, `lastHistoryTermBirth()` and `lastParity()` take a US Quality Core Encounter, so that they can call PCMaternal's `lastTimeOfDelivery()`. CMS0334 now compiles, for the first time in this guide |
| CMS0506, CMS0816, CMS0819, CMS0826, CMS0877, CMS1336 (TobaccoCessation), CMS1017 | These don't use CQMCommon, but each had a local `hospitalizationWithPriorEDAndObservation()` built partly on CQMElements, so they are migrated too ([below](#measures-with-a-local-hospitalization-helper)). The inpatient population is built with `CQMElements."Inpatient Hospitalization Encounters"`, as for CMS0871, the 76 helper calls are `hospitalization()`, and the helper is deleted |
| CMS1061 (PostopVTE), CMS1218 | Local hospitalization helpers of the same kind, which the assessment didn't list ([below](#measures-with-a-local-hospitalization-helper)). PostopVTE's two inpatient populations are built with `CQMElements."Inpatient Hospitalization Encounters"` over the ED and outpatient surgery encounters; its `hospitalizationWithPriorOutpatientSurgeryAndED()` is `hospitalization()` and its length-of-stay helper is `hospitalizationLengthOfStay()`. CMS1218's elective inpatient population is built the same way over the observation and outpatient surgery encounters (not ED); its `hospitalizationWithPriorObservationAndOutpatientSurgery()` is `hospitalization()`, its ED-visit exclusion uses the start of `hospitalization()`, and its procedural location check uses the grouped encounter. Their helpers are deleted |
{: .grid}

Results can change where encounters overlap or are linked, as [below](#why-results-will-change). That is the intended correction, but no measure test cases were run for this change. Two things to know:

* **Hospitalization start ([#69](https://github.com/cqframework/dqm-content-cms-2027/issues/69)).** From CQMElements 0.8.000, `hospitalization()` starts at the earliest start of the linked encounters. In 0.6.000 it took the start of the first one in order of end, which came out late when one linked encounter lay inside another. In the local-helper measures, PostopVTE and CMS1218 the linked encounters can now include an ED, observation or outpatient surgery encounter inside the inpatient stay, which their helpers didn't link, because they took only those that started before the admission. With the earliest start, such an encounter doesn't change the start of the hospitalization. In CMS1218 the start also decides its ED-visit exclusion.
* **Outpatient surgery status.** CQMElements counts only finished outpatient surgery encounters, where CQMCommon's outpatient surgery variant (CMS0529 and CMS0844) accepted any status.

**Proposed versions.** The measure and shared library changes are proposals, based on the Round 2 common libraries, that measure developers may use as part of applying the Round 1 feedback. Measures and libraries with proposed changes have a minor version increment plus a `-proposed` suffix (see [Libraries](libraries.html)). Each library has a NOTE giving the version it was submitted with for Round 1 review. Each change in the CQL has a `// Round 2:` comment that explains it and cites the related issues: [#21](https://github.com/cqframework/dqm-content-cms-2027/issues/21) for all of them, and also [#69](https://github.com/cqframework/dqm-content-cms-2027/issues/69) for the hospitalization changes. The Common library changes that don't come from the CQMCommon removal are described [below](#round-2-changes-to-the-common-libraries). The libraries refactored above are:

| Library | Round 1 version | Proposed version |
|---|---|---|
| NHSNAcuteCareHospitalMonthlyInitialPopulation | 0.1.002 | 0.2.000-proposed |
| CMS1017FHIRHHFI | 1.0.006 | 1.1.000-proposed |
| PostopVTEFHIR (CMS1061) | 0.0.026 | 0.1.000-proposed |
| CMS1218FHIRHHRF | 1.0.008 | 1.1.000-proposed |
| CMS0136FHIRChildADHDMedFollowUp | 1.0.002 | 1.1.000-proposed |
| JCCommon | 8.39.000 | 8.40.000-proposed |
| CMS71FHIRSTKAnticoagAFFlutter | 1.0.002 | 1.1.000-proposed |
| CMS72FHIRSTKAntithromboticDay2 | 1.0.001 | 1.1.000-proposed |
| CMS871FHIRHHHyper | 1.0.001 | 1.1.000-proposed |
| CMS832FHIRHHAKI | 1.0.001 | 1.1.000-proposed |
| CMS986FHIRMalnutritionScore | 1.0.003 | 1.1.000-proposed |
| CMSFHIR0529HybridHospitalWideReadmission | 0.7.002 | 0.8.000-proposed |
| CMSFHIR0844HybridHospitalWideMortality | 0.7.002 | 0.8.000-proposed |
| CMS506FHIRSafeUseofOpioids | 1.0.003 | 1.1.000-proposed |
| CMS816FHIRHHHypo | 1.0.002 | 1.1.000-proposed |
| CMS819FHIRHHORAE | 1.0.004 | None: the measure developer's Round 2 draft (`Draft based on 1.0.004`), [below](#measures-with-a-local-hospitalization-helper) |
| CMS826FHIRHHPI | 1.0.002 | 1.1.000-proposed |
| CMS877HHARMBFHIR | 0.3.009 | 0.4.000-proposed |
| TobaccoCessationFHIR (CMS1336) | 0.4.005 | 0.5.000-proposed |
| PCMaternal | 5.33.000 | 5.34.000-proposed |
| CMS0334FHIRPCCesareanBirth | 1.0.003 | 1.1.000-proposed |
| CMS1028FHIRPCSevereOBComps | 1.0.005 | 1.1.000-proposed |
{: .grid}

### Summary

This page assesses moving the measures and libraries in this guide from CQMCommon to the newer Common libraries, [CQMConcepts](Library-CQMConcepts.html), [CQMElements](Library-CQMElements.html) and [CQMInferences](Library-CQMInferences.html). The aim is that every library uses the hospitalization logic in CQMElements, which handles overlapping and linked encounters.

| Group | Libraries | Change |
|---|---|---|
| [Use CQMCommon](#libraries-that-use-cqmcommon) | 12 | Move to CQMConcepts and CQMElements |
| [Use a local helper built partly on CQMElements](#measures-with-a-local-hospitalization-helper) | 7 | Move to the population-level pattern |
| [PCMaternal and its measures](#pcmaternal-cms0334-and-cms1028) | 3 | Enable the migration already drafted in PCMaternal |
| [Include CQMCommon without using it](#libraries-that-include-cqmcommon-without-using-it) | 35 | Delete the include |
{: .grid}

The groups overlap: CMS1017 both uses CQMCommon and has the local helper, and eight of the 35 libraries with an unused include are in the second or third group.

17 measures should see their results change: 8 from the first group, the 7 in the second, and CMS0334 and CMS1028. The CQL changes are about 6–8 days of work, and the test cases to verify them about 8.5–17 days: roughly **3–5 person-weeks** in all, most of it test cases. When the migration is done, nothing in this guide uses CQMCommon and it can be retired.

The measures are authored in MADiE, so their developers make these changes there. A change made only in this guide is overwritten at the next extraction.

### Why results will change

Encounter data in EHRs overlaps. An emergency department (ED) visit often ends after the inpatient admission starts, observation stays overlap inpatient stays, and a single stay can be recorded as several inpatient encounters (a transfer, or a split encounter). CQMCommon's hospitalization functions don't see most of this:

* **One link of each kind, in a fixed order.** They link at most one observation stay and one ED visit to an inpatient stay, in the order ED, observation, inpatient.
* **No overlap.** A prior visit is linked only if it *ends* in the hour before the next encounter *starts*. A visit that overlaps the admission is dropped, so the hospitalization starts late.
* **Raw retrieves.** Each call queries the encounters again, so a measure that has already grouped its encounters doesn't get the benefit.

CQMElements' `"Hospitalization Encounters"` function links any number of encounters that start within an hour of the end of the previous one, overlapping or not, in any order. It returns one encounter for each hospitalization, carrying the encounters it links. Its fluent functions (`hospitalization()`, `edVisit()`, `hospitalizationLengthOfStay()`, `hospitalAdmissionTime()` and others) read those linked encounters.

So for any patient with overlapping or linked encounters, a measure's hospitalization start, length of stay and every timing window based on them will change. That is the intended correction, not a regression. Test cases should check the corrected results, not agreement with CQMCommon.

### Approach

For each measure:

1. Build the episode population once, with `CQMElements."Hospitalization Encounters"` over the encounters that make up a hospitalization: ED, observation and inpatient, plus outpatient surgery or OB triage where the measure needs them.
2. Replace the CQMCommon or local hospitalization functions with CQMElements' fluent functions on those encounters.
3. Include CQMElements directly. Fluent functions resolve only from directly included libraries.

Two things to watch:

* **The CQMElements functions need the grouped encounters.** Called on an encounter retrieved directly, `hospitalization()` and the related functions find no linked encounters and return an empty interval or null, with no error.
* **Removing CQMCommon can rebind calls silently.** CQMCommon and CQMElements both define `edVisit()` and `lengthInDays()` (also in CQMConcepts) with the same signatures. Where a library includes both, the translator binds these calls to CQMCommon today (confirmed in the ELM for CMS0529). With CQMCommon removed, the same calls bind to the CQMElements or CQMConcepts versions without any compile error.

One design choice is left to each measure. `"Hospitalization Encounters"` represents each linked group by its *last* encounter. A measure that selects inpatient episodes by that encounter's type (for example `where H.type in "Encounter Inpatient"`, as [JCCommon](Library-JCCommon.html) does) drops a group whose last encounter is an ED or observation visit starting within the hour after discharge. Selecting groups that *contain* an inpatient encounter keeps them. Which one is right is part of the measure's definition. In Round 2, JCCommon builds its population with `CQMElements."Inpatient Hospitalization Encounters"` instead, which keeps each nonelective inpatient encounter as the population member, with the ED and observation encounters linked to it. That keeps an encounter followed by an ED or observation visit within the hour, and counts back-to-back inpatient encounters as separate episodes.

### Libraries that use CQMCommon

Effort is for the CQL change and getting it to compile; test cases are counted [separately](#effort-and-order).

| Library | Uses from CQMCommon | Change | Complexity | Effort |
|---|---|---|---|---|
| [NHSNAcuteCareHospitalMonthlyInitialPopulation](Library-NHSNAcuteCareHospitalMonthlyInitialPopulation.html) | The value sets `Encounter Inpatient`, `Emergency Department Visit`, `Observation Services` | Use the same value sets from CQMConcepts | Trivial | 0.5 h |
| [CMS1017FHIR](Library-CMS1017FHIRHHFI.html), [CMS1061FHIR](Library-PostopVTEFHIR.html) | `lengthInDays()` ×1 | None beyond removing the include: CQMConcepts has an identical `lengthInDays()` | Trivial | 15 min each |
| [CMS0136FHIR](Library-CMS0136FHIRChildADHDMedFollowUp.html) | `ToDateInterval` ×6, `GetLocation` ×1, neither of which CQMCommon 5.2.000 has | Use CQMConcepts' `toDateInterval()` and look up the Location inline. This also fixes the library, which doesn't compile today | Low | 2–3 h |
| [JCCommon](Library-JCCommon.html), [CMS0071FHIR](Library-CMS71FHIRSTKAnticoagAFFlutter.html), [CMS0072FHIR](Library-CMS72FHIRSTKAntithromboticDay2.html) | `hospitalizationWithObservation()` ×3, ×1 and ×9; `lengthInDays()` ×1 | `"Ischemic Stroke Encounter"` already comes from `"Hospitalization Encounters"` over ED, observation and inpatient encounters, but the CQMCommon function ignores the grouping. Use `hospitalization()`, and include CQMElements in the two measures | Low | ~4 h together |
| [CMS0871FHIR](Library-CMS871FHIRHHHyper.html) | `hospitalizationWithObservation()` ×1 | Build `"Qualifying Encounter"` from `"Hospitalization Encounters"`, then use `hospitalization()` | Low | ~0.5 day |
| [CMS0986FHIR](Library-CMS986FHIRMalnutritionScore.html) | `hospitalizationWithObservation()` ×12 | As CMS0871. The screening, assessment and care plan windows move with the hospitalization start | Low–moderate | ~0.5 day |
| [CMS0832FHIR](Library-CMS832FHIRHHAKI.html) | `hospitalizationWithObservation()` ×25 | As CMS0871. The 48-hour stay requirement and the creatinine and dialysis timing count from the earliest linked encounter | Moderate | ~1 day |
| [CMS0529FHIR](Library-CMSFHIR0529HybridHospitalWideReadmission.html), [CMS0844FHIR](Library-CMSFHIR0844HybridHospitalWideMortality.html) | `hospitalizationWithObservationAndOutpatientSurgeryService()` ×14 and ×11, `edVisit()` ×2 each, `lengthInDays()` | The populations already use `"Hospitalization Encounters"` over inpatient and ED encounters. Add observation and outpatient surgery encounters, use `hospitalization()` and CQMElements' `edVisit()`, and settle the episode selection. The first vital signs and labs, the 365-day length-of-stay limit and the oxygen order window all feed risk adjustment | Moderate | 1–1.5 days together |
{: .grid}

CQMElements requires outpatient surgery encounters to be finished; CQMCommon's outpatient surgery variant accepts any status.

### Measures with a local hospitalization helper

These seven measures don't use CQMCommon, but each carries an identical local function, `hospitalizationWithPriorEDAndObservation()`. It calls `"Hospitalization Encounters"` for one inpatient encounter at a time, together with the ED and observation visits that start before it. That handles overlapping ED and observation visits, but it still:

* doesn't link inpatient encounters to each other, so a stay recorded as several inpatient encounters counts as several episodes;
* drops ED and observation visits whose recorded start is after the inpatient start;
* rebuilds the grouping on every call (29 times per encounter in CMS0877), where building it once for the population should cost less.

Each measure retrieves its inpatient encounters directly (`["USQualityCore.Encounter": "Encounter Inpatient"]`). The change: build that population with `"Hospitalization Encounters"` over ED, observation and inpatient encounters, replace each helper call with `hospitalization()` (the helper returns the same interval type, so this is a search and replace), and delete the helper.

| Measure | Helper calls | Notes | Effort |
|---|---|---|---|
| [CMS0506FHIR](Measure-CMS506FHIRSafeUseofOpioids.html) Safe Use of Opioids | 3 | | ~2 h |
| [CMS0816FHIR](Measure-CMS816FHIRHHHypo.html) Hospital Harm - Severe Hypoglycemia | 5 | | ~2 h |
| [CMS0819FHIR](Measure-CMS819FHIRHHORAE.html) Hospital Harm - Opioid-Related Adverse Events | 3 | | ~2 h |
| [CMS0826FHIR](Measure-CMS826FHIRHHPI.html) Hospital Harm - Pressure Injury | 4 | | ~2 h |
| [CMS1336FHIR](Measure-TobaccoCessationFHIR.html) Tobacco Use Screening and Cessation Intervention | 13 | | 2–4 h |
| [CMS1017FHIR](Measure-CMS1017FHIRHHFI.html) Hospital Harm - Falls with Injury | 19 | Decide whether the 120-day limit (`period.lengthInDays() <= 120`, on the inpatient encounter alone) should use `hospitalizationLengthOfStay()` | ~0.5 day |
| [CMS0877FHIR](Measure-CMS877HHARMBFHIR.html) Hospital Harm - Anticoagulant-Related Major Bleeding | 29 | The most call sites, across many definitions | 0.5–1 day |
{: .grid}

**Round 2.** All seven are migrated ([above](#status)), with `CQMElements."Inpatient Hospitalization Encounters"` (new in 0.6.000) in place of `"Hospitalization Encounters"`. It keeps each inpatient encounter as the population member, so inpatient encounters still aren't linked to each other. The ED and observation encounters linked to it are those ending in the hour before it starts or during it, so it now also links those that start after the admission. It also no longer returns null when an ED or observation encounter ends after the inpatient one, as the helper's `singleton from` did ([#69](https://github.com/cqframework/dqm-content-cms-2027/issues/69)). CMS1017's 120-day limit is unchanged. No test cases were run for the change.

CMS0819 is the measure developer's draft Round 2 submission (`Draft based on 1.0.004`) rather than a proposed version. It builds its inpatient population with `CQMElements."Inpatient Hospitalization Encounters"` and uses `hospitalization()` and `includedEncounters()` in the same way, but kept its earlier definitions and the local helper, which are no longer used. They fail every test case in MADiE's engine, so this guide comments them out, each with a `// Round 2:` comment.

Two more measures had local helpers of the same kind, which this assessment didn't list, and are migrated the same way ([above](#status)): PostopVTE (CMS1061), whose `hospitalizationWithPriorOutpatientSurgeryAndED()` linked prior ED and outpatient surgery encounters, and CMS1218, whose `hospitalizationWithPriorObservationAndOutpatientSurgery()` linked prior observation and outpatient surgery encounters and left out ED, because the measure excludes encounters with an ED visit.

### PCMaternal, CMS0334 and CMS1028

[PCMaternal](Library-PCMaternal.html) has its own `hospitalizationWithEDOBTriageObservation()`. It uses the CQMCommon approach (one observation stay and one ED or OB triage visit, each linked only if it ends in the hour before the next encounter starts, over raw retrieves), so delivery stays that begin with an overlapping triage or observation encounter start late.

The migration is already written in PCMaternal, commented out with the note "testing issue when using the following definitions and functions":

```
define "Hospitalization Encounter with OB Triage":
  (CQMElements."Hospitalization Encounters"(
    CQMElements."Inpatient Encounter"
      union CQMElements."Observation Encounter"
      union "Emergency and OB Triage Encounter"
  )) HospitalizationEncounter
    where HospitalizationEncounter.type in CQMConcepts."Encounter Inpatient"
      and HospitalizationEncounter.period ends during day of "Measurement Period"

define fluent function hospitalizationWithEDOBTriageObservation (TheEncounter USQualityCore.Encounter ):
  TheEncounter.hospitalization()
```

The change stays inside PCMaternal: base `"Encounter With Age Range"` on this definition in place of `CQMInferences."Inpatient Encounter During Measurement Period"`, and keep the helper's name. Neither measure retrieves encounters itself; every encounter they pass to the helper comes from `PCMaternal."Delivery Encounter With Age Range"`, so their CQL doesn't change.

| Library | Helper calls | Change | Effort |
|---|---|---|---|
| [PCMaternal](Library-PCMaternal.html) | 5 | Enable the draft, after finding out what the testing issue was | 2–3 h, plus 0.5–2 days for the testing issue |
| [CMS0334FHIR](Measure-CMS0334FHIRPCCesareanBirth.html) PC Cesarean Birth | 2 | None. It doesn't compile today, for unrelated reasons, which has to be fixed before it can be tested | Test cases only |
| [CMS1028FHIR](Measure-CMS1028FHIRPCSevereOBComps.html) PC Severe Obstetric Complications | 13 | None. The lab and vital sign windows run from the hospitalization start, so results move for overlapping stays | Test cases only |
{: .grid}

**Resolve the testing issue first.** Every change on this page uses the same `"Hospitalization Encounters"` pattern, so whatever stopped it here may affect all of them. The function returns new Encounter instances as population members, which is the likeliest place for MADiE testing to have trouble. The Joint Commission publishes PCMaternal and also uses the pattern in JCCommon, so it may already know.

**Round 2.** PCMaternal's draft is enabled, with `CQMElements."Inpatient Hospitalization Encounters"` in place of `"Hospitalization Encounters"` and the type filter, and CMS0334's compile errors are fixed ([above](#status)). The testing issue is still unknown, and no test cases were run for the change.

### Libraries that include CQMCommon without using it

These 35 measure libraries include CQMCommon but use nothing from it. The include can simply be deleted, at about 15 minutes each, most of it MADiE's draft, version and export steps: about 1 day in all. Their results don't change.

[CMS0002FHIR](Measure-CMS0002FHIRPCSDepScreenAndFollowUp.html), [CMS0050FHIR](Measure-CMS0050FHIRReceiptofSpecialistReport.html), [CMS0117FHIR](Measure-CMS0117FHIRChildImmunStatus.html), [CMS0129FHIR](Measure-CMS0129FHIRProstCaBoneScanUse.html), [CMS0143FHIR](Measure-CMS0143FHIRPOAGOpticNerveEval.html), [CMS0144FHIR](Measure-CMS0144FHIRHFBetaBlockerForLVSD.html), [CMS0149FHIR](Measure-CMS0149FHIRDementiaCognitiveAssess.html), [CMS0156FHIR](Measure-CMS0156FHIRHighRiskMedsElderly.html), [CMS0159FHIR](Measure-CMS0159FHIRDepRemissionat12Months.html), [CMS0177FHIR](Measure-CMS0177FHIRChildMDDSuicideAssmt.html), [CMS0314FHIR](Measure-CMS0314FHIRHIVViralSuppression.html), [CMS0334FHIR](Measure-CMS0334FHIRPCCesareanBirth.html), [CMS0349FHIR](Measure-CMS0349FHIRHIVScreening.html), [CMS0506FHIR](Measure-CMS506FHIRSafeUseofOpioids.html), [CMS0645FHIR](Measure-CMS0645FHIRBoneDensityPCADTherapy.html), [CMS0646FHIR](Measure-CMS0646FHIRIntravesicalBCGTherapy.html), [CMS0771FHIR](Measure-CMS0771FHIRUrinarySymptomScoreBPH.html), [CMS0816FHIR](Measure-CMS816FHIRHHHypo.html), [CMS0819FHIR](Measure-CMS819FHIRHHORAE.html), [CMS0826FHIR](Measure-CMS826FHIRHHPI.html), [CMS0877FHIR](Measure-CMS877HHARMBFHIR.html), [CMS0951FHIR](Measure-CMS0951FHIRKidneyHealthEvalforDiabetesOrHtn.html), [CMS0996FHIR](Measure-CMS0996AptTxforSTEMIinED.html), [CMS1028FHIR](Measure-CMS1028FHIRPCSevereOBComps.html), [CMS1056FHIR](Measure-CMS1056FHIRCTClinical.html), [CMS1074FHIR](Measure-CMS1074FHIRCTIQR.html), [CMS1154FHIR](Measure-CMS1154ScreeningPrediabetesFHIR.html), [CMS1157FHIR](Measure-CMS1157FHIRHIVRetention.html), [CMS1188FHIR](Measure-CMS1188FHIRHIVSTITesting.html), [CMS1206FHIR](Measure-CMS1206FHIRCTOQR.html), [CMS1218FHIR](Measure-CMS1218FHIRHHRF.html), [CMS1244FHIR](Measure-CMS1244FHIRECATHOQR.html), [CMS1264FHIR](Measure-CMS1264FHIRECATREHQR.html), [CMS1336FHIR](Measure-TobaccoCessationFHIR.html), [CMS1340FHIR](Measure-CMS1317AdvancedCarePlanningFHIR.html)

Six of them (CMS0506, CMS0816, CMS0819, CMS0826, CMS0877 and CMS1336) are also in the [local helper](#measures-with-a-local-hospitalization-helper) group, and CMS0334 and CMS1028 in the [PCMaternal](#pcmaternal-cms0334-and-cms1028) group; deleting their include is part of that work.

### Round 2 changes to the Common libraries

The Round 2 versions of the Common libraries (CQMConcepts 0.7.000, CQMElements 0.9.000 and CQMInferences 0.8.000) change some results for measures that already use them. The migration should target these versions, and its test cases should expect these results.

**Conditions and allergies with no onset (CQMConcepts `prevalencePeriod()`).** In 0.5.000 a Condition or AllergyIntolerance with no onset got a prevalence period with a closed null start, which CQL reads as "from the beginning of time". The same happened to an onset Range with no low value. In 0.6.000 the start came from `knownStart()`, so a missing onset was an unknown start, as FHIR intends, and comparisons that depend on the start returned null rather than true. In 0.7.000 `Period()` treats an active period with no start as present from the beginning of time (`Interval[null, null]`). So an active condition or allergy with no onset qualifies again, as in 0.5.000. One that isn't active, such as one with no clinical status, still has an unknown start, as in 0.6.000. For an active condition with no onset, compared with the measurement period:

| Comparison | 0.5.000 | 0.6.000 | 0.7.000 |
|---|---|---|---|
| `overlaps` | true | null | true |
| `starts on or before end of` | true | null | true |
| `overlaps before` | true | null | true |
{: .grid}

A condition abated before the measurement period gives the same results as before (`overlaps` false, `ends before start of` true). The new `Period()` also no longer raises an error when the abatement is before the onset; it returns an interval that ends at the abatement and has an unknown start.

`prevalencePeriod()` is used by 26 measures: CMS0002, CMS0022, CMS0056, CMS0069, CMS0090, CMS0129, CMS0133, CMS0135, CMS0142, CMS0143, CMS0144, CMS0149, CMS0159, CMS0314, CMS0347, CMS0645, CMS0646, CMS0951, CMS1017, CMS1154, CMS1157, CMS1188, CMS506, CMS877, CMS986 and PostopVTE. Seven of them have test cases with an active or status-less condition or allergy that has no onset. With 0.7.000 the cases with an active one give the same results as with 0.5.000. Only the cases where every such condition or allergy has no status may still change, in CMS0133, CMS0144 and CMS877:

| Measure | Cases with an active one | Cases with only status-less ones | Cases |
|---|---|---|---|
| PostopVTE | 41 | 0 | 58 |
| CMS0144 | 3 | 2 | 48 |
| CMS1017 | 4 | 0 | 63 |
| CMS0133 | 0 | 3 | 73 |
| CMS0135 | 3 | 0 | 40 |
| CMS877 | 1 | 1 | 53 |
| CMS986 | 1 | 0 | 161 |
{: .grid}

For those, the measure developer decides whether a status-less condition with no recorded onset should qualify. If it should, the test data needs an onset, or the logic needs to say so explicitly, for example with `hasKnownStart()`. `relevantDate()` also changed. An onset Range with no low value is now treated as no onset, so the asserted or recorded date is used. Only CMS0996 uses it.

**Order of the linked encounters (CQMElements `"Hospitalization Encounters"`).** The linked encounters are now ordered by end rather than start, so the encounter that represents a group is the one that ends last, and an ongoing encounter (no end) is last. So `start of First(...)` isn't the earliest start when one linked encounter lies inside another ([#69](https://github.com/cqframework/dqm-content-cms-2027/issues/69)). In 0.8.000, `hospitalization()` and the period `"Inpatient Hospitalization Encounters"` returns take the earliest start (`Min`), and the nine measures that computed the start themselves now call `hospitalization()`. A migrated measure should do the same, and should compute any other start over the linked encounters with `Min(... start of E.period)`, not `First`. 0.8.000 also groups each encounter by the start of its period, which gives the same groups and avoids a cql-execution failure for ongoing encounters when the evaluation is in UTC, as in MADiE.

**Other CQMConcepts 0.7.000 changes.** `toDayNumbers()` now counts the complete days correctly when the start and end have different timezone offsets. 0.7.000 also adds `startOfDay()`, `endOfDay()`, `hospitalDays()`, `hospitalDay()` and `hospitalDayNumber()`. NHSNHOB has its own `hospitalDays()`, `hospitalDay()` and `hospitalDayNumber()`, which it still uses.

**FHIRBuilders 0.3.000, CQMElements 0.9.000 and CQMInferences 0.8.000.** From translator 5.8.0, which MADiE takes up in 5.9.0 in its next release, gathering data requirements overflows the stack when a function passes an expression on its operand to another function whose operand has the same name ([clinical_quality_language#2041](https://github.com/cqframework/clinical_quality_language/issues/2041)). FHIRBuilders 0.3.000 works around it by renaming the operands of the builders that other builders call. CQMElements 0.9.000 includes FHIRBuilders 0.3.000, and separately renames the let `includedEncounters` in `"Hospitalization Encounters"` to `included`, so it no longer hides the `includedEncounters()` function, which the translator warned about ([#49](https://github.com/cqframework/dqm-content-cms-2027/issues/49)). CQMInferences 0.8.000 only includes CQMElements 0.9.000. Operand and let names aren't part of a function's signature, so no measure changes beyond its include versions, and no results change.

**CQMUSQualityCoreCommon and CQMCumulativeMedicationDuration.** These replace the USQualityCoreCommon library published in US Quality Core 0.5.0 and the CumulativeMedicationDuration library published in US CQL 2.0.0 ([#21](https://github.com/cqframework/dqm-content-cms-2027/issues/21)).

All 64 measures and libraries that included the published USQualityCoreCommon now include CQMUSQualityCoreCommon instead. What they use from it is unchanged in CQMUSQualityCoreCommon, with the exception of `getId()` (below).

The 15 measures and libraries that included the published CumulativeMedicationDuration include CQMCumulativeMedicationDuration instead. Measures that used the non-fluent functions in this library were updated to use the fluent functions instead. Note that this update can change results: based on Round 1 feedback, the duration calculations were expanded to better account for the possible elements in the Timing value. The calculations have been tested, and based on review of all the existing measure test cases, none of the changes should impact measure test cases.

**`getId()` (CQMUSQualityCoreCommon).** CQMUSQualityCoreCommon doesn't have the published USQualityCoreCommon's `getId()`, which returns everything after the last slash of a reference. Three measures used it. Where it compared a reference with a resource id, the comparison is now FHIRCommon's `references()`:

| Library | Round 1 | Round 2 |
|---|---|---|
| CMS0646 `getStagingProcedure` | `FirstBladderCancerStagingMP.id = StagingReference.reference.getId ( )` | `StagingReference.references ( FirstBladderCancerStagingMP )` |
| CMS1017 `isActiveAtAdmission` | `medication.subject.reference.getId ( ) = Patient.id` | `medication.subject.references ( Patient )` |
| NHSNACH `getLocation` | `Locations.id = reference.reference.getId ( )` | `reference.references ( Locations )` |
{: .grid}

NHSNACH also uses `getId()` to report the id in a diagnosis's encounter reference (`encounterReferenceId`, in its two diagnosis definitions). That is a value it returns, not a comparison, so NHSNACH has a local copy of the published function, `define fluent function getId(uri String): Last(Split(uri, '/'))`, and those lines are as they were in Round 1. A migrated measure should do the same: use `references()` to match a reference to a resource, and keep a local `getId()` only where it needs the id as a value.

### Effort and order

| Step | Effort |
|---|---|
| 1. Find out what stopped the PCMaternal draft, and whether it affects the pattern generally | 0.5–2 days |
| 2. Trivial changes: the 35 unused includes, NHSN, CMS1017's and CMS1061's `lengthInDays()`, CMS0136 | ~1.5 days |
| 3. JCCommon, CMS0071 and CMS0072 | ~0.5 day |
| 4. CMS0871, CMS0986, CMS0832 | ~2 days |
| 5. The seven local-helper measures | ~2 days |
| 6. PCMaternal | ~0.5 day |
| 7. CMS0529 and CMS0844 | 1–1.5 days |
| Test cases for the 17 measures whose results change, at 0.5–1 day each | 8.5–17 days |
{: .grid}

None of the measures in this guide have test cases yet ([#59](https://github.com/cqframework/dqm-content-cms-2027/issues/59)), so each measure that changes needs new ones. They should cover overlapping and linked encounters: an ED visit that ends after the admission starts, an observation stay chained to an inpatient stay, a stay recorded as two inpatient encounters, and a visit that starts within the hour after discharge.

### Method

The counts on this page come from the CQL in `input/cql`, as extracted from the 2027AU MADiE exports:

* A library "uses" CQMCommon if it references one of CQMCommon's declarations through its alias, or calls one of CQMCommon's fluent functions without defining a local function of the same name.
* Which library an ambiguous fluent call binds to was checked in the ELM the IG Publisher generates.
* Call counts are occurrences in the CQL, excluding comments.

