library CMS986FHIRMalnutritionScore version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.003'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include CQMElements version '0.6.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.6.000' called CQMInferences // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)
include Status version '2.1.000' called Status

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'
valueset "Hospice Status": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1095.101'
valueset "Dietitian Referral": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1095.91'
valueset "Malnutrition Diagnosis": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1095.55'
valueset "Malnutrition Risk Screening": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1095.92'
valueset "Malnutrition Screening Finding of At Risk Result": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1095.89'
valueset "Nutrition Assessment": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1095.21'
valueset "Nutrition Assessment Status Finding of Moderately Malnourished": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1095.47'
valueset "Nutrition Assessment Status Finding of Well Nourished or Not Malnourished or Mildly Malnourished": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1095.96'
valueset "Nutrition Assessment Status Finding of Severely Malnourished": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1095.43'
valueset "Nutrition Care Plan": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1095.93'

code "Discharge to home for hospice care (procedure)": '428361000124107' from "SNOMEDCT" display 'Discharge to home for hospice care (procedure)'
code "Discharge to healthcare facility for hospice care (procedure)": '428371000124100' from "SNOMEDCT" display 'Discharge to healthcare facility for hospice care (procedure)'
code "Not at risk for malnutrition": 'LA33699-2' from "LOINC" display 'Not at risk for malnutrition'
code "At risk for malnutrition": 'LA27538-0' from "LOINC" display 'At risk for malnutrition'
code "Moderately malnourished": 'LA33704-0' from "LOINC" display 'Moderately malnourished'
code "Severely malnourished": 'LA33705-7' from "LOINC" display 'Severely malnourished'
code "Well nourished (finding)": '248324001' from "SNOMEDCT" display 'Well nourished (finding)'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer Type":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define "Measure Population":
  "Initial Population"

define "Initial Population":
  // Round 2: each inpatient encounter with its ED and observation encounters, from CQMElements, so that hospitalization() can be used in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"(["USQualityCore.Encounter": "Encounter Inpatient"], CQMElements."Emergency Department Encounter" union CQMElements."Observation Encounter")) EncounterInpatient
    where EncounterInpatient.period ends during day of "Measurement Period"
      and AgeInYearsAt(date from start of EncounterInpatient.period) >= 18
      and ( duration in hours of EncounterInpatient.period >= 24 )
      and EncounterInpatient.status = 'finished'

define "Measure Population Exclusion":
  "Encounters With Discharge for Hospice Care"
    union "Encounters With Hospice During Eligible Encounter"

define "Encounters With Discharge for Hospice Care":
  "Measure Population" QualifyingEncounter
    where QualifyingEncounter.hospitalization.dischargeDisposition ~ "Discharge to healthcare facility for hospice care (procedure)"
      or QualifyingEncounter.hospitalization.dischargeDisposition ~ "Discharge to home for hospice care (procedure)"

define "Intervention Hospice Care":
  ( ["USQualityCore.ServiceRequest": "Hospice Status"] HospiceStatusOrder
      without ["USQualityCore.TaskRejected"] TaskReject
        such that TaskReject.focus.references ( HospiceStatusOrder )
          and TaskReject.code ~ FHIRCommon."Fulfill"
      where HospiceStatusOrder.status in { 'active', 'completed', 'on-hold' }
        and HospiceStatusOrder.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }
      return HospiceStatusOrder.authoredOn.ToDateTime ( )
  )
    union ( ["USQualityCore.Procedure": "Hospice Status"] HospiceStatusPerformed
        where HospiceStatusPerformed.status in { 'completed', 'in-progress' }
        return start of HospiceStatusPerformed.performed.toInterval ( )
    )

define "Encounters With Hospice During Eligible Encounter":
  "Measure Population" QualifyingEncounter
    with "Intervention Hospice Care" HospiceStatusDate
      // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
      such that HospiceStatusDate during day of QualifyingEncounter.hospitalization()

define "Intervention Dietitian Referral":
  ( ["USQualityCore.ServiceRequest": "Dietitian Referral"] DietitianReferralOrder
      without ["USQualityCore.TaskRejected"] TaskReject
        such that TaskReject.focus.references ( DietitianReferralOrder )
          and TaskReject.code ~ FHIRCommon."Fulfill"
      where DietitianReferralOrder.status in { 'active', 'completed', 'on-hold' }
        and DietitianReferralOrder.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }
      return DietitianReferralOrder.authoredOn.ToDateTime ( )
  )
    union ( ["USQualityCore.Procedure": "Dietitian Referral"] DietitianReferralPerformed
        where DietitianReferralPerformed.status in { 'completed', 'in-progress' }
        return start of DietitianReferralPerformed.performed.toInterval ( )
    )

define "Encounters With Dietitian Referral":
  "Measure Population" QualifyingEncounter
    with "Intervention Dietitian Referral" DietitianReferralDate
      // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
      such that DietitianReferralDate during day of QualifyingEncounter.hospitalization()

define "Encounters With Malnutrition Risk Screening":
  "Encounters With Malnutrition Risk Screening Not At Risk"
    union "Encounters With Malnutrition Risk Screening At Risk"

define "Encounters With Malnutrition Risk Screening Or With Dietitian Referral":
  "Encounters With Malnutrition Risk Screening"
    union "Encounters With Dietitian Referral"

define "Encounters With Malnutrition Risk Screening Not At Risk":
  "Measure Population" QualifyingEncounter
    with ["USQualityCore.ObservationScreeningAssessment": "Malnutrition Risk Screening"] MalnutritionRiskScreen
      such that MalnutritionRiskScreen.isResulted ( )
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
        and MalnutritionRiskScreen.effective.toInterval ( ) during QualifyingEncounter.hospitalization()
        and ( MalnutritionRiskScreen.value ~ "Not at risk for malnutrition" )
        and MalnutritionRiskScreen.effective.latest ( ) = "LastMalnutritionRiskScreeningDayDuringEncounter"(QualifyingEncounter)

define "Encounters With Malnutrition Not At Risk Screening And Without Dietitian Referral":
  "Encounters With Malnutrition Risk Screening Not At Risk"
    except "Encounters With Dietitian Referral"

define "Encounters With Malnutrition Risk Screening At Risk":
  "Measure Population" QualifyingEncounter
    with ["USQualityCore.ObservationScreeningAssessment": "Malnutrition Risk Screening"] MalnutritionRiskScreen
      such that MalnutritionRiskScreen.isResulted ( )
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
        and MalnutritionRiskScreen.effective.toInterval ( ) during QualifyingEncounter.hospitalization()
        and ( MalnutritionRiskScreen.value as FHIR.CodeableConcept in "Malnutrition Screening Finding of At Risk Result"
            or MalnutritionRiskScreen.value ~ "At risk for malnutrition"
        )
        and MalnutritionRiskScreen.effective.latest ( ) = "LastMalnutritionRiskScreeningDayDuringEncounter"(QualifyingEncounter)

define "Encounters With Malnutrition Risk Screening At Risk Or With Dietitian Referral":
  "Encounters With Malnutrition Risk Screening At Risk"
    union "Encounters With Dietitian Referral"

define "Encounter With Most Recent Malnutrition Risk Screening And Identified Status":
  "Encounters With Malnutrition Risk Screening At Risk Or With Dietitian Referral" QualifyingEncounter
    with ["USQualityCore.ObservationScreeningAssessment": "Malnutrition Risk Screening"] MalnutritionRiskScreen
      such that ( MalnutritionRiskScreen.isResulted ( )
          // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
          and MalnutritionRiskScreen.effective.toInterval ( ) during QualifyingEncounter.hospitalization()
          and ( MalnutritionRiskScreen.value ~ "Not at risk for malnutrition" )
          or ( MalnutritionRiskScreen.value as FHIR.CodeableConcept in "Malnutrition Screening Finding of At Risk Result" )
          or ( MalnutritionRiskScreen.value ~ "At risk for malnutrition" )
      )
        and MalnutritionRiskScreen.effective.latest ( ) = "LastMalnutritionRiskScreeningDayDuringEncounter"(QualifyingEncounter)

define function "LastMalnutritionRiskScreeningDayDuringEncounter"(QualifyingEncounter USQualityCore.Encounter):
  Max(["USQualityCore.ObservationScreeningAssessment": "Malnutrition Risk Screening"] MalnutritionRiskScreen
      where MalnutritionRiskScreen.isResulted()
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
        and MalnutritionRiskScreen.effective.toInterval() during QualifyingEncounter.hospitalization()
        and MalnutritionRiskScreen.value is not null
      return MalnutritionRiskScreen.effective.latest()
  )

define function "LastNutritionAssessmentDayDuringEncounter"(QualifyingEncounter USQualityCore.Encounter):
  Max(["USQualityCore.ObservationScreeningAssessment": "Nutrition Assessment"] NutritionAssessmentStatus
      where NutritionAssessmentStatus.isResulted()
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
        and NutritionAssessmentStatus.effective.toInterval() during QualifyingEncounter.hospitalization()
        and NutritionAssessmentStatus.value is not null
      return NutritionAssessmentStatus.effective.latest()
  )

define "Encounter With Most Recent Nutrition Assessment And Identified Status":
  "Encounters With Malnutrition Risk Screening At Risk Or With Dietitian Referral" QualifyingEncounter
    with ["USQualityCore.ObservationScreeningAssessment": "Nutrition Assessment"] NutritionAssessmentStatus
      such that ( NutritionAssessmentStatus.isResulted ( )
          // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
          and NutritionAssessmentStatus.effective.toInterval ( ) during QualifyingEncounter.hospitalization()
          and ( NutritionAssessmentStatus.value as FHIR.CodeableConcept in "Nutrition Assessment Status Finding of Well Nourished or Not Malnourished or Mildly Malnourished"
              or ( NutritionAssessmentStatus.value ~ "Well nourished (finding)" )
              or ( NutritionAssessmentStatus.value as FHIR.CodeableConcept in "Nutrition Assessment Status Finding of Moderately Malnourished" )
              or ( NutritionAssessmentStatus.value ~ "Moderately malnourished" )
              or ( NutritionAssessmentStatus.value as FHIR.CodeableConcept in "Nutrition Assessment Status Finding of Severely Malnourished" )
              or ( NutritionAssessmentStatus.value ~ "Severely malnourished" )
          )
          and NutritionAssessmentStatus.effective.latest ( ) = "LastNutritionAssessmentDayDuringEncounter"(QualifyingEncounter)
      )

define "Encounter With Most Recent Nutrition Assessment Status Of Moderately Or Severely Malnourished":
  "Measure Population" QualifyingEncounter
    with ["USQualityCore.ObservationScreeningAssessment": "Nutrition Assessment"] NutritionAssessmentStatus
      such that ( NutritionAssessmentStatus.isResulted ( )
          // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
          and NutritionAssessmentStatus.effective.toInterval ( ) during QualifyingEncounter.hospitalization()
          and ( NutritionAssessmentStatus.value as FHIR.CodeableConcept in "Nutrition Assessment Status Finding of Moderately Malnourished"
              or NutritionAssessmentStatus.value ~ "Moderately malnourished"
              or NutritionAssessmentStatus.value as FHIR.CodeableConcept in "Nutrition Assessment Status Finding of Severely Malnourished"
              or NutritionAssessmentStatus.value ~ "Severely malnourished"
          )
          and NutritionAssessmentStatus.effective.latest ( ) = "LastNutritionAssessmentDayDuringEncounter"(QualifyingEncounter)
      )

define "Encounter With Most Recent Nutrition Assessment Status Of Not Or Mildly Malnourished":
  ( "Measure Population" QualifyingEncounter
      with ["USQualityCore.ObservationScreeningAssessment": "Nutrition Assessment"] NutritionAssessmentStatus
        such that ( NutritionAssessmentStatus.isResulted ( )
            // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
            and NutritionAssessmentStatus.effective.toInterval ( ) during QualifyingEncounter.hospitalization()
            and ( NutritionAssessmentStatus.value as FHIR.CodeableConcept in "Nutrition Assessment Status Finding of Well Nourished or Not Malnourished or Mildly Malnourished"
                or NutritionAssessmentStatus.value ~ "Well nourished (finding)"
            )
            and NutritionAssessmentStatus.effective.latest ( ) = "LastNutritionAssessmentDayDuringEncounter"(QualifyingEncounter)
        )
  )
    except "Encounter With Most Recent Nutrition Assessment Status Of Moderately Or Severely Malnourished"

define "Encounters With Malnutrition Diagnosis":
  ( "Measure Population" QualifyingEncounter
      where exists ( "Has Malnutrition Diagnosis" DiagnosedMalnutrition
          // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
          where DiagnosedMalnutrition.prevalencePeriod ( ) overlaps day of QualifyingEncounter.hospitalization()
      )
  )
    union "Encounters With Encounter Diagnosis Of Malnutrition Diagnosis"

define "Has Malnutrition Diagnosis":
  ["USQualityCore.ConditionProblemsHealthConcerns": "Malnutrition Diagnosis"] DiagnosedMalnutrition
    where DiagnosedMalnutrition.prevalencePeriod ( ) overlaps "Measurement Period"
      and DiagnosedMalnutrition.isVerified ( )

define "Encounters With Encounter Diagnosis Of Malnutrition Diagnosis":
  "Measure Population" QualifyingEncounter
    where QualifyingEncounter.reasonCode in "Malnutrition Diagnosis"
      or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Malnutrition Diagnosis"] D
          where D.encounter.references ( QualifyingEncounter )
      )
      or exists ( ClaimElements."Claim Item Diagnosis" C
          where ( C.encounter.references ( QualifyingEncounter )
              or C.serviced during QualifyingEncounter.period
              or C.claim.billablePeriod during QualifyingEncounter.period
          )
            and C.diagnosis in "Malnutrition Diagnosis"
      )

define "Encounters With Nutrition Care Plan":
  "Measure Population" QualifyingEncounter
    with ["USQualityCore.Procedure": "Nutrition Care Plan"] DocumentedNutritionCarePlan
      such that DocumentedNutritionCarePlan.status in { 'completed', 'in-progress' }
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
        and DocumentedNutritionCarePlan.performed.earliest ( ) during QualifyingEncounter.hospitalization()

define function "MeasureObservation1"(MalnutritionRiskScreen USQualityCore.Encounter):
  if "Encounters With Malnutrition Risk Screening Or With Dietitian Referral" contains MalnutritionRiskScreen then 1 
    else 0

define function "MeasureObservation2"(NutritionAssessmentStatus USQualityCore.Encounter):
  if "Encounters With Malnutrition Not At Risk Screening And Without Dietitian Referral" contains NutritionAssessmentStatus then 0 
    else if "Encounters With Malnutrition Risk Screening At Risk Or With Dietitian Referral" contains NutritionAssessmentStatus then if "Encounter With Most Recent Nutrition Assessment And Identified Status" contains NutritionAssessmentStatus then 1 
    else 0 
    else 0

define function "MeasureObservation3"(DiagnosedMalnutrition USQualityCore.Encounter):
  if "Encounters With Malnutrition Not At Risk Screening And Without Dietitian Referral" contains DiagnosedMalnutrition then 0 
    else if "Encounters With Malnutrition Risk Screening At Risk Or With Dietitian Referral" contains DiagnosedMalnutrition then if "Encounters With Malnutrition Diagnosis" contains DiagnosedMalnutrition then if "Encounter With Most Recent Nutrition Assessment Status Of Not Or Mildly Malnourished" contains DiagnosedMalnutrition then 0 
    else if "Encounter With Most Recent Nutrition Assessment Status Of Moderately Or Severely Malnourished" contains DiagnosedMalnutrition then 1 
    else 0 
    else 0 
    else 0

define function "MeasureObservation4"(DocumentedNutritionCarePlan USQualityCore.Encounter):
  if "Encounters With Malnutrition Not At Risk Screening And Without Dietitian Referral" contains DocumentedNutritionCarePlan then 0 
    else if "Encounters With Malnutrition Risk Screening At Risk Or With Dietitian Referral" contains DocumentedNutritionCarePlan then if "Encounters With Nutrition Care Plan" contains DocumentedNutritionCarePlan then if "Encounter With Most Recent Nutrition Assessment Status Of Not Or Mildly Malnourished" contains DocumentedNutritionCarePlan then 0 
    else if "Encounter With Most Recent Nutrition Assessment Status Of Moderately Or Severely Malnourished" contains DocumentedNutritionCarePlan then 1 
    else 0 
    else 0 
    else 0

define function "TotalMalnutritionCareScoreEligibleOccurrences"(QualifyingEncounter USQualityCore.Encounter):
  if "Encounters With Malnutrition Risk Screening Or With Dietitian Referral" contains QualifyingEncounter
    and "Encounters With Malnutrition Risk Screening Not At Risk" contains QualifyingEncounter
    and not ( "Encounters With Dietitian Referral" contains QualifyingEncounter ) then 1 
    else if ( "Encounters With Malnutrition Risk Screening Or With Dietitian Referral" contains QualifyingEncounter
      and "Encounters With Malnutrition Risk Screening At Risk" contains QualifyingEncounter
      or "Encounters With Dietitian Referral" contains QualifyingEncounter
  )
    and "Encounter With Most Recent Nutrition Assessment Status Of Not Or Mildly Malnourished" contains QualifyingEncounter
    or not ( "Encounter With Most Recent Nutrition Assessment And Identified Status" contains QualifyingEncounter ) then 2 
    else 4

define function "MeasureObservationTotalMalnutritionComponentsScore"(QualifyingEncounter USQualityCore.Encounter):
  Sum({ "MeasureObservation1"(QualifyingEncounter), "MeasureObservation2"(QualifyingEncounter), "MeasureObservation3"(QualifyingEncounter), "MeasureObservation4"(QualifyingEncounter) })

define function "MeasureObservationTotalMalnutritionCareScoreAsPercentage"(QualifyingEncounter USQualityCore.Encounter):
  100 * ( "MeasureObservationTotalMalnutritionComponentsScore"(QualifyingEncounter) / "TotalMalnutritionCareScoreEligibleOccurrences"(QualifyingEncounter) )