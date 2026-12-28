library CMS826FHIRHHPI version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.002'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMUSQualityCoreCommon version '0.2.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include CQMElements version '0.8.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.7.000' called CQMInferences // Round 2: was version '0.5.000' (#21)
include CQMConcepts version '0.7.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "LOINC": 'http://loinc.org'

valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'
valueset "Not Present On Admission or Documentation Insufficient to Determine": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.198'
valueset "Present on Admission or Clinically Undetermined": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.197'
valueset "Pressure Injury Deep Tissue": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.112'
valueset "Pressure Injury Deep Tissue Diagnoses": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.194'
valueset "Pressure Injury Stage 2, 3, 4 or Unstageable": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.113'
valueset "Pressure Injury Stage 2, 3, 4, or Unstageable Diagnoses": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.196'

code "Physical findings of Skin": '8709-8' from "LOINC" display 'Physical findings of Skin'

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

define "SDE All Encounter Diagnoses With POA Indication":
  "Initial Population" QualifyingEncounter
    let ClaimDiagnoses: ( ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
        where ( ClaimDiagnosis.encounter.references ( QualifyingEncounter )
            or ClaimDiagnosis.serviced during QualifyingEncounter.period
            or ClaimDiagnosis.claim.billablePeriod during QualifyingEncounter.period
        )
    )
    return Tuple {
      encounterId: QualifyingEncounter.id,
      diagnosis: ClaimDiagnoses.diagnosis,
      POA: ClaimDiagnoses.onAdmission
    }

define "Initial Population":
  "Encounter With Age 18 And Older"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Encounter With Deep Tissue Pressure Injury POA By Indicator Or Skin Exam Within First 72 Hours"
    union "Encounter With Stage 2, 3, 4 Or Unstageable Pressure Injury POA By Indicator Or By Skin Exam Within First 24 Hours"

define "Numerator":
  "Encounter With New Deep Tissue Pressure Injury"
    union "Encounter With New Stage 2, 3, 4 Or Unstageable Pressure Injury"

define "Encounter With Age 18 And Older":
  // Round 2: each inpatient encounter with its ED and observation encounters, from CQMElements, so that hospitalization() can be used in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"(["USQualityCore.Encounter": "Encounter Inpatient"], CQMElements."Emergency Department Encounter" union CQMElements."Observation Encounter")) InpatientEncounter
    where InpatientEncounter.status = 'finished'
      and InpatientEncounter.period ends during day of "Measurement Period"
      and AgeInYearsAt(date from start of InpatientEncounter.period) >= 18

define "Encounter With Deep Tissue Pressure Injury POA By Indicator Or Skin Exam Within First 72 Hours":
  "Encounter With Deep Tissue Pressure Injury POA By Indicator"
    union "Encounter With Deep Tissue Pressure Injury POA By Skin Exam Within First 72 Hours"

define "Encounter With Stage 2, 3, 4 Or Unstageable Pressure Injury POA By Indicator Or By Skin Exam Within First 24 Hours":
  "Encounter With Stage 2, 3, 4, Or Unstageable Pressure Injury Present On Admission By POA Indicator"
    union "Encounter With Stage 2, 3, 4 Or Unstageable Pressure Injury POA By Skin Exam Within 24 Hours"

define "Encounter With New Deep Tissue Pressure Injury":
  "Encounter With New Deep Tissue Pressure Injury Not POA By Indicator"
    union "Encounter With New Deep Tissue Pressure Injury By Skin Exam After First 72 Hours"

define "Encounter With New Stage 2, 3, 4 Or Unstageable Pressure Injury":
  "Encounter With New Stage 2, 3, 4 Or Unstageable Pressure Injury Not POA By Indicator"
    union "Encounter With New Stage 2, 3, 4 Or Unstageable Pressure Injury By Skin Exam After First 24 Hours"

define "Encounter With Deep Tissue Pressure Injury POA By Indicator":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.serviced during QualifyingEncounter.period
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Pressure Injury Deep Tissue Diagnoses"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Pressure Injury Deep Tissue Diagnoses"] DPTI
          such that D.condition.references ( DPTI )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Encounter With Deep Tissue Pressure Injury POA By Skin Exam Within First 72 Hours":
  "Encounter With Age 18 And Older" InpatientHospitalization
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    let hospitalizationPeriod: InpatientHospitalization.hospitalization ( )
    with "Skin Exams With Deep Tissue Pressure Injury" SkinExam
      such that SkinExam.effective.toInterval ( ) starts 72 hours or less on or after start of hospitalizationPeriod

define "Encounter With Stage 2, 3, 4, Or Unstageable Pressure Injury Present On Admission By POA Indicator":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.serviced during QualifyingEncounter.period
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Pressure Injury Stage 2, 3, 4, or Unstageable Diagnoses"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Pressure Injury Stage 2, 3, 4, or Unstageable Diagnoses"] PI234Unstaged
          such that D.condition.references ( PI234Unstaged )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Encounter With New Stage 2, 3, 4 Or Unstageable Pressure Injury Not POA By Indicator":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.serviced during QualifyingEncounter.period
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Pressure Injury Stage 2, 3, 4, or Unstageable Diagnoses"
          and CD.onAdmission in "Not Present On Admission or Documentation Insufficient to Determine"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Pressure Injury Stage 2, 3, 4, or Unstageable Diagnoses"] PI234Unstaged
          such that D.condition.references ( PI234Unstaged )
        where ( D.presentOnAdmission ( ) in "Not Present On Admission or Documentation Insufficient to Determine"
            or D.presentOnAdmission ( ) is null
        )
    )

define "Encounter With Stage 2, 3, 4 Or Unstageable Pressure Injury POA By Skin Exam Within 24 Hours":
  "Encounter With Age 18 And Older" InpatientHospitalization
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    let hospitalizationPeriod: InpatientHospitalization.hospitalization ( )
    with "Skin Exams With Pressure Injury Stage 2, 3, 4 or Unstageable" SkinExam
      such that SkinExam.effective.toInterval ( ) starts 24 hours or less on or after start of hospitalizationPeriod

define "Encounter With New Deep Tissue Pressure Injury Not POA By Indicator":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.serviced during QualifyingEncounter.period
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Pressure Injury Deep Tissue Diagnoses"
          and CD.onAdmission in "Not Present On Admission or Documentation Insufficient to Determine"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Pressure Injury Deep Tissue Diagnoses"] DPTI
          such that D.condition.references ( DPTI )
        where ( D.presentOnAdmission ( ) in "Not Present On Admission or Documentation Insufficient to Determine"
            or D.presentOnAdmission ( ) is null
        )
    )

define "Encounter With New Deep Tissue Pressure Injury By Skin Exam After First 72 Hours":
  "Encounter With Age 18 And Older" InpatientHospitalization
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    let hospitalizationPeriod: InpatientHospitalization.hospitalization ( )
    with "Skin Exams With Deep Tissue Pressure Injury" SkinExam
      such that SkinExam.effective.toInterval ( ) starts more than 72 hours after start of hospitalizationPeriod

define "Encounter With New Stage 2, 3, 4 Or Unstageable Pressure Injury By Skin Exam After First 24 Hours":
  "Encounter With Age 18 And Older" InpatientHospitalization
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    let hospitalizationPeriod: InpatientHospitalization.hospitalization ( )
    with "Skin Exams With Pressure Injury Stage 2, 3, 4 or Unstageable" SkinExam
      such that SkinExam.effective.toInterval ( ) starts more than 24 hours after start of hospitalizationPeriod

define "Clinical Skin Exams With Pressure Injury Stage 2, 3, 4 or Unstageable":
  ["USQualityCore.ObservationClinicalResult": "Physical findings of Skin"] ClinicalSkinExam
    where ClinicalSkinExam.value is FHIR.CodeableConcept
      and FHIRHelpers.ToConcept ( ClinicalSkinExam.value as FHIR.CodeableConcept ) in "Pressure Injury Stage 2, 3, 4 or Unstageable"
      and ClinicalSkinExam.status in { 'final', 'amended', 'corrected' }
      and ClinicalSkinExam.effective.toInterval ( ) during "Measurement Period"

define "Simple Skin Exams With Pressure Injury Stage 2, 3, 4 or Unstageable":
  ["USQualityCore.SimpleObservation": "Physical findings of Skin"] ObsSkinExam
    where ObsSkinExam.value is FHIR.CodeableConcept
      and FHIRHelpers.ToConcept ( ObsSkinExam.value as FHIR.CodeableConcept ) in "Pressure Injury Stage 2, 3, 4 or Unstageable"
      and ObsSkinExam.status in { 'final', 'amended', 'corrected' }
      and ObsSkinExam.effective.toInterval ( ) during "Measurement Period"

define "Skin Exams With Pressure Injury Stage 2, 3, 4 or Unstageable":
  "Clinical Skin Exams With Pressure Injury Stage 2, 3, 4 or Unstageable"
    union "Simple Skin Exams With Pressure Injury Stage 2, 3, 4 or Unstageable"

define "Clinical Skin Exams With Deep Tissue Pressure Injury":
  ["USQualityCore.ObservationClinicalResult": "Physical findings of Skin"] ClinicalSkinExam
    where ClinicalSkinExam.value is FHIR.CodeableConcept
      and FHIRHelpers.ToConcept ( ClinicalSkinExam.value as FHIR.CodeableConcept ) in "Pressure Injury Deep Tissue"
      and ClinicalSkinExam.status in { 'final', 'amended', 'corrected' }
      and ClinicalSkinExam.effective.toInterval ( ) during "Measurement Period"

define "Simple Skin Exams With Deep Tissue Pressure Injury":
  ["USQualityCore.SimpleObservation": "Physical findings of Skin"] ObsSkinExam
    where ObsSkinExam.value is FHIR.CodeableConcept
      and FHIRHelpers.ToConcept ( ObsSkinExam.value as FHIR.CodeableConcept ) in "Pressure Injury Deep Tissue"
      and ObsSkinExam.status in { 'final', 'amended', 'corrected' }
      and ObsSkinExam.effective.toInterval ( ) during "Measurement Period"

define "Skin Exams With Deep Tissue Pressure Injury":
  "Clinical Skin Exams With Deep Tissue Pressure Injury"
    union "Simple Skin Exams With Deep Tissue Pressure Injury"

// Round 2: removed the local hospitalizationWithPriorEDAndObservation(), which grouped each inpatient encounter with prior ED and observation encounters on every call; its calls are hospitalization() from CQMElements, on the inpatient encounters grouped once by CQMElements."Inpatient Hospitalization Encounters" (#21, #69)