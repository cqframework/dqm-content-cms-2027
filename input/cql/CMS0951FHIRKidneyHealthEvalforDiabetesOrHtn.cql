library CMS0951FHIRKidneyHealthEvalforDiabetesOrHtn version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.001'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
include Hospice version '7.0.000' called Hospice
include PalliativeCare version '2.0.000' called PalliativeCare
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMElements version '0.6.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.6.000' called CQMInferences // Round 2: was version '0.5.000' (#21)
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)
include Status version '2.1.000' called Status

valueset "Annual Wellness Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1240'
valueset "Chronic Kidney Disease, Stage 5": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1002'
valueset "Diabetes": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.103.12.1001'
valueset "End Stage Renal Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.353'
valueset "Estimated Glomerular Filtration Rate": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.6929.3.1000'
valueset "Home Healthcare Services": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1016'
valueset "Office Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1001'
valueset "Outpatient Consultation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1008'
valueset "Preventive Care Services Established Office Visit, 18 and Up": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1025'
valueset "Preventive Care Services Initial Office Visit, 18 and Up": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1023'
valueset "Telephone Visits": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1080'
valueset "Undetectable Lab Result Value": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.272'
valueset "Urine Albumin": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1178.88'
valueset "Urine Albumin Creatinine Ratio": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.6929.3.1007'
valueset "Urine Creatinine": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1178.87'
valueset "Essential Hypertension": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.104.12.1011'

parameter "Measurement Period" Interval<DateTime>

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
  AgeInYearsAt(date from start of "Measurement Period") in Interval[18, 85]
    and "Has Outpatient Visit During Measurement Period"
    and ( ( "Has Active Diabetes At The Start Of The Measurement Period"
          and not "Has Active Hypertension At The Start Of The Measurement Period"
      )
        or ( "Has Active Hypertension At The Start Of The Measurement Period"
            and not "Has Active Diabetes At The Start Of The Measurement Period"
        )
        or ( "Has Active Diabetes At The Start Of The Measurement Period"
            and "Has Active Hypertension At The Start Of The Measurement Period"
        )
    )

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Has CKD Stage 5 Or ESRD Diagnosis Overlaps Measurement Period"
    or Hospice."Has Hospice Services"
    or PalliativeCare."Has Palliative Care In The Measurement Period"

define "Numerator":
  "Kidney Panel Resulted During Measurement Period"

define "Has Outpatient Visit During Measurement Period":
  exists ( ["USQualityCore.Encounter": "Annual Wellness Visit"]
    union ["USQualityCore.Encounter": "Home Healthcare Services"]
    union ["USQualityCore.Encounter": "Office Visit"]
    union ["USQualityCore.Encounter": "Outpatient Consultation"]
    union ["USQualityCore.Encounter": "Preventive Care Services Established Office Visit, 18 and Up"]
    union ["USQualityCore.Encounter": "Preventive Care Services Initial Office Visit, 18 and Up"]
    union ["USQualityCore.Encounter": "Telephone Visits"] ) ValidEncounter
    where ValidEncounter.period during day of "Measurement Period"
      and ValidEncounter.status = 'finished'

define "Has Active Diabetes At The Start Of The Measurement Period":
  exists ( ( ["USQualityCore.ConditionProblemsHealthConcerns": "Diabetes"] DiabetesCondition
        where DiabetesCondition.prevalencePeriod ( ) overlaps before day of "Measurement Period"
          and DiabetesCondition.isVerified ( )
    )
      union ( ( ["USQualityCore.ConditionEncounterDiagnosis": "Diabetes"] ) DiabetesEncDx
          where DiabetesEncDx.prevalencePeriod ( ) overlaps before day of "Measurement Period"
            and DiabetesEncDx.isVerified ( )
      )
  )

define "Has Active Hypertension At The Start Of The Measurement Period":
  exists ( ["USQualityCore.ConditionProblemsHealthConcerns": "Essential Hypertension"] HTNCondition
      where HTNCondition.prevalencePeriod ( ) overlaps before day of "Measurement Period"
        and HTNCondition.isVerified ( )
  )
    or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Essential Hypertension"] HTNEncDx
        where HTNEncDx.prevalencePeriod ( ) overlaps before day of "Measurement Period"
          and HTNEncDx.isVerified ( )
    )

define "Has Estimated Glomerular Filtration Rate Resulted During Measurement Period":
  exists ( ["USQualityCore.LaboratoryResultObservation": "Estimated Glomerular Filtration Rate"] eGFRTest
      where eGFRTest.effective.toInterval ( ) during day of "Measurement Period"
        and eGFRTest.value is not null
        and eGFRTest.status in { 'final', 'amended', 'corrected' }
        and ( ( eGFRTest.value is Quantity )
            or ( eGFRTest.value as FHIR.CodeableConcept in "Undetectable Lab Result Value" )
        )
  )

define "Kidney Panel Resulted During Measurement Period":
  "Has Estimated Glomerular Filtration Rate Resulted During Measurement Period"
    and ( "Has Urine Albumin Creatinine Ratio Test Resulted During Measurement Period"
        or "Has Urine Albumin Test And Urine Creatine Test Less Than Or Equal To Four Days Apart"
    )

define "Has Urine Albumin Creatinine Ratio Test Resulted During Measurement Period":
  exists ["USQualityCore.LaboratoryResultObservation": "Urine Albumin Creatinine Ratio"] uACRTest
    where uACRTest.effective.toInterval ( ) during day of "Measurement Period"
      and uACRTest.status in { 'final', 'amended', 'corrected' }
      and uACRTest.value is not null
      and ( ( uACRTest.value is Quantity )
          or ( uACRTest.value as FHIR.CodeableConcept in "Undetectable Lab Result Value" )
      )

define "Has Urine Albumin Test Resulted During The Measurement Period":
  ["USQualityCore.LaboratoryResultObservation": "Urine Albumin"] AlbuminTest
    where AlbuminTest.effective.toInterval ( ) during day of "Measurement Period"
      and AlbuminTest.value is not null
      and AlbuminTest.status in { 'final', 'amended', 'corrected' }
      and ( ( AlbuminTest.value is Quantity )
          or ( AlbuminTest.value as FHIR.CodeableConcept in "Undetectable Lab Result Value" )
      )

define "Has Urine Creatinine Test Resulted During The Measurement Period":
  ["USQualityCore.LaboratoryResultObservation": "Urine Creatinine"] CreatinineTest
    where CreatinineTest.effective.toInterval ( ) during day of "Measurement Period"
      and CreatinineTest.status in { 'final', 'amended', 'corrected' }
      and CreatinineTest.value is not null
      and ( ( CreatinineTest.value is Quantity )
          or ( CreatinineTest.value as FHIR.CodeableConcept in "Undetectable Lab Result Value" )
      )

define "Has Urine Albumin Test And Urine Creatine Test Less Than Or Equal To Four Days Apart":
  exists ( from
      "Has Urine Albumin Test Resulted During The Measurement Period" UrineAlbuminTest,
      "Has Urine Creatinine Test Resulted During The Measurement Period" UrineCreatinineTest
      let UrineAlbuminDocumentedTime: UrineAlbuminTest.effective.toInterval ( ),
      UrineCreatinineDocumentedTime: UrineCreatinineTest.effective.toInterval ( )
      where UrineAlbuminDocumentedTime during Interval[start of UrineCreatinineDocumentedTime - 4 days, end of UrineCreatinineDocumentedTime + 4 days]
  )

define "Has CKD Stage 5 Or ESRD Diagnosis Overlaps Measurement Period":
  exists ( ( ["USQualityCore.ConditionProblemsHealthConcerns": "Chronic Kidney Disease, Stage 5"]
      union ["USQualityCore.ConditionProblemsHealthConcerns": "End Stage Renal Disease"] ) CKDESRDCondition
      where CKDESRDCondition.prevalencePeriod ( ) overlaps day of "Measurement Period"
        and CKDESRDCondition.isVerified ( )
  )
    or exists ( ( ["USQualityCore.ConditionEncounterDiagnosis": "Chronic Kidney Disease, Stage 5"]
        union ["USQualityCore.ConditionEncounterDiagnosis": "End Stage Renal Disease"] ) CKDESRDEncDx
        where CKDESRDEncDx.prevalencePeriod ( ) overlaps day of "Measurement Period"
          and CKDESRDEncDx.isVerified ( )
    )