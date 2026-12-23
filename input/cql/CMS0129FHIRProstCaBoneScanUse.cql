library CMS0129FHIRProstCaBoneScanUse version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.001'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)
include Status version '2.1.000' called Status

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "UCUM": 'http://unitsofmeasure.org'

valueset "Bone Scan": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.320'
valueset "Pain Warranting Further Investigation for Prostate Cancer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.451'
valueset "Prostate Anatomical Site": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.411'
valueset "Prostate Cancer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.319'
valueset "Prostate Cancer Treatment": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.398'
valueset "Prostate Specific Antigen Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.401'
valueset "Salvage Therapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.399'

code "American Joint Committee on Cancer cT1a (qualifier value)": '1228892002' from "SNOMEDCT" display 'American Joint Committee on Cancer cT1a (qualifier value)'
code "American Joint Committee on Cancer cT1b (qualifier value)": '1228895000' from "SNOMEDCT" display 'American Joint Committee on Cancer cT1b (qualifier value)'
code "American Joint Committee on Cancer cT1c (qualifier value)": '1228899006' from "SNOMEDCT" display 'American Joint Committee on Cancer cT1c (qualifier value)'
code "American Joint Committee on Cancer cT2a (qualifier value)": '1228931008' from "SNOMEDCT" display 'American Joint Committee on Cancer cT2a (qualifier value)'
code "Gleason score in Specimen Qualitative": '35266-6' from "LOINC" display 'Gleason score in Specimen Qualitative'
code "ISUP Grade (Grade Group) 1 (Gleason score lte 6)": 'LA30794-4' from "LOINC" display 'ISUP Grade (Grade Group) 1 (Gleason score lte 6)'
//code "ISUP Grade (Grade Group) 1 (Gleason score <=6)": 'LA30794-4' from "LOINC" display 'ISUP Grade (Grade Group) 1 (Gleason score <=6)'

code "Procedure reason record (record artifact)": '433611000124109' from "SNOMEDCT" display 'Procedure reason record (record artifact)'
code "Prostate cancer grade group [Score] in Prostate tumor Qualitative": '94734-1' from "LOINC" display 'Prostate cancer grade group [Score] in Prostate tumor Qualitative'
code "Tumor staging (tumor staging)": '254292007' from "SNOMEDCT" display 'Tumor staging (tumor staging)'

parameter "Measurement Period" Interval<DateTime>default Interval[@2028-01-01T00:00:00.000Z, @2029-01-01T00:00:00.000Z )

context Patient

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define "Initial Population":
  exists "Prostate Cancer Diagnosis"

define "Denominator":
  "Initial Population"
    and "First Prostate Cancer Treatment during day of Measurement Period" is not null
    and "Very Low or Low Risk Prostate Cancer"

define "Numerator":
  not exists "Bone Scan Study Performed"

define "Denominator Exceptions":
  "Has Diagnosis of Pain related to Prostate Cancer"
    or "Has Salvage Therapy Performed after Prostate Cancer Diagnosis"
    or "Has Bone Scan Study Performed with Documented Reason"

define "Very Low or Low Risk Prostate Cancer":
  "Most Recent PSA Test Result is Low"
    and ( "Most Recent Gleason Score is Low"
        or "Most Recent Gleason Grade Group is Low"
    )
    and "Most Recent Prostate Cancer Staging Tumor Size T1a to T2a" is not null

define "Bone Scan Study Performed":
  // Original:
  //   [USQualityCore.ObservationClinicalResult: "Bone Scan"] BoneScan
  
  
  [USQualityCore.DiagnosticReportNote: "Bone Scan"] BoneScan
    with "Prostate Cancer Diagnosis" ActiveProstateCancer
      such that BoneScan.effective.toInterval ( ) starts after start of ActiveProstateCancer.prevalencePeriod ( )
    where BoneScan.effective.toInterval ( ) ends during day of "Measurement Period"
      and BoneScan.status in { 'final', 'amended', 'corrected', 'appended' }

define "Has Bone Scan Study Performed with Documented Reason":
  exists "Bone Scan Study Performed" BoneScanAfterDiagnosis
    // TODO: DiagnosticReport has no reason element; confirm conclusionCode is the agreed location for the documented reason
    
    where exists ( BoneScanAfterDiagnosis.conclusionCode ConclusionCode
        where ConclusionCode ~ "Procedure reason record (record artifact)"
    )

define "Has Diagnosis of Pain related to Prostate Cancer":
  // Original:
  //   exists ( ( [ConditionProblemsHealthConcerns: "Pain Warranting Further Investigation for Prostate Cancer"]
  //       union [ConditionEncounterDiagnosis: "Pain Warranting Further Investigation for Prostate Cancer"] ) ProstateCancerPain
  
  
  
  exists ( ( [FHIR.Condition: "Pain Warranting Further Investigation for Prostate Cancer"] ) ProstateCancerPain
      with "Prostate Cancer Diagnosis" ActiveProstateCancer
        such that ProstateCancerPain.prevalencePeriod ( ) starts after start of ActiveProstateCancer.prevalencePeriod ( )
          and ProstateCancerPain.isVerified ( )
  )

define "First Prostate Cancer Treatment during day of Measurement Period":
  First([USQualityCore.Procedure: "Prostate Cancer Treatment"] ProstateCancerTreatment
      where ProstateCancerTreatment.performed.toInterval() ends during day of "Measurement Period"
      sort by start of performed.toInterval()
  )

define "Most Recent PSA Test Result is Low":
  ( Last([USQualityCore.LaboratoryResultObservation: "Prostate Specific Antigen Test"] PSATest
      with "Most Recent Prostate Cancer Staging Tumor Size T1a to T2a" MostRecentProstateCancerStaging
        such that PSATest.effective.toInterval() starts before start of MostRecentProstateCancerStaging.effective.toInterval()
          and PSATest.status in { 'final', 'amended', 'corrected' }
      sort by start of effective.toInterval()
  ) ) LastPSATest
    return LastPSATest.value as Quantity < 10 'ng/mL'

define "Has Salvage Therapy Performed after Prostate Cancer Diagnosis":
  exists ( [USQualityCore.Procedure: "Salvage Therapy"] SalvageTherapy
      with "Prostate Cancer Diagnosis" ActiveProstateCancer
        such that SalvageTherapy.performed.toInterval ( ) starts after start of ActiveProstateCancer.prevalencePeriod ( )
  )

define "Most Recent Gleason Score is Low":
  ( Last([USQualityCore.ObservationClinicalResult: "Gleason score in Specimen Qualitative"] GleasonScore
      with "First Prostate Cancer Treatment during day of Measurement Period" FirstProstateCancerTreatment
        such that GleasonScore.effective.toInterval() starts before start of FirstProstateCancerTreatment.performed.toInterval()
          and GleasonScore.status in { 'final', 'amended', 'corrected' }
      sort by start of effective.toInterval()
  ) ) LastGleasonScore
    return LastGleasonScore.value as FHIR.integer <= 6

define "Most Recent Gleason Grade Group is Low":
  ( Last([USQualityCore.ObservationClinicalResult: "Prostate cancer grade group [Score] in Prostate tumor Qualitative"] GleasonGrade
      with "First Prostate Cancer Treatment during day of Measurement Period" FirstProstateCancerTreatment
        such that GleasonGrade.effective.toInterval() starts before start of FirstProstateCancerTreatment.performed.toInterval()
          and GleasonGrade.status in { 'final', 'amended', 'corrected' }
      sort by start of effective.toInterval()
  ) ) LastGleasonGrade
    return LastGleasonGrade.value ~ "ISUP Grade (Grade Group) 1 (Gleason score lte 6)"

define "Most Recent Prostate Cancer Staging Procedure":
  Last([USQualityCore.ObservationClinicalResult: "Tumor staging (tumor staging)"] ProstateCancerStaging
    // TODO: determine feasibility of ObservationClinicalResult having basedOn reference to Condition
    // where exists("Prostate Cancer Diagnosis" ActiveProstateCancer where ProstateCancerStaging.basedOn.references(ActiveProstateCancer))
      
      
      with "First Prostate Cancer Treatment during day of Measurement Period" FirstProstateCancerTreatment
        such that ProstateCancerStaging.effective.toInterval() starts before start of FirstProstateCancerTreatment.performed.toInterval()
      where exists "Prostate Cancer Diagnosis"
        and ProstateCancerStaging.bodySite in "Prostate Anatomical Site"
        and ProstateCancerStaging.status in { 'final', 'amended', 'corrected' }
      sort by start of effective.toInterval()
  )

define "Most Recent Prostate Cancer Staging Tumor Size T1a to T2a":
  "Most Recent Prostate Cancer Staging Procedure" LastProstateCancerStaging
    where LastProstateCancerStaging.value ~ "American Joint Committee on Cancer cT1a (qualifier value)"
      or LastProstateCancerStaging.value ~ "American Joint Committee on Cancer cT1b (qualifier value)"
      or LastProstateCancerStaging.value ~ "American Joint Committee on Cancer cT1c (qualifier value)"
      or LastProstateCancerStaging.value ~ "American Joint Committee on Cancer cT2a (qualifier value)"

define "Prostate Cancer Diagnosis":
  // Original:
  //   [ConditionProblemsHealthConcerns: "Prostate Cancer"] ProstateCancer
  
  
  [FHIR.Condition: "Prostate Cancer"] ProstateCancer
    where ProstateCancer.prevalencePeriod ( ) overlaps day of "Measurement Period"
      and ProstateCancer.isVerified ( )

// Original:
//   define fluent function isVerified(condition Choice<ConditionEncounterDiagnosis, ConditionProblemsHealthConcerns>):



define fluent function isVerified(condition FHIR.Condition):
  condition.verificationStatus is not null implies ( condition.verificationStatus ~ Status."confirmed"
      or condition.verificationStatus ~ Status."unconfirmed"
      or condition.verificationStatus ~ Status."provisional"
      or condition.verificationStatus ~ Status."differential"
  )