library CMS506FHIRSafeUseofOpioids version '1.1.000-proposed'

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
include CQMCumulativeMedicationDuration version '0.2.000' called CMD // Round 2: in place of hl7.fhir.us.cql.CumulativeMedicationDuration version '2.0.0' (#21)
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include CQMElements version '0.8.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.6.000' called CQMInferences // Round 2: was version '0.5.000' (#21)
include CQMConcepts version '0.7.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
include MedicationCommon version '0.3.000' called MedicationCommon // Round 2: was version '0.2.000' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "Cancer Related Pain": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1111.180'
valueset "Discharge To Acute Care Facility": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.87'
valueset "Discharged to Health Care Facility for Hospice Care": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.207'
valueset "Discharged to Home for Hospice Care": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.209'
valueset "Left Against Medical Advice": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.308'
valueset "Medications for Opioid Use Disorder (MOUD)": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1046.269'
valueset "Opioid Medication Assisted Treatment (MAT)": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1111.177'
valueset "Opioid Use Disorder": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1111.171'
valueset "Palliative or Hospice Care": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.600.1.1579'
valueset "Patient Expired": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.309'
valueset "Schedule II, III and IV Opioid Medications": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1046.241'
valueset "Schedule IV Benzodiazepines": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1125.1'
valueset "Sickle Cell Disease with and without Crisis": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1111.175'
valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'

code "Discharge to healthcare facility for hospice care (procedure)": '428371000124100' from "SNOMEDCT" display 'Discharge to healthcare facility for hospice care (procedure)'
code "Discharge to home for hospice care (procedure)": '428361000124107' from "SNOMEDCT" display 'Discharge to home for hospice care (procedure)'
code "Patient deceased during stay (discharge status = dead) (finding)": '371828006' from "SNOMEDCT" display 'Patient deceased during stay (discharge status = dead) (finding)'
code "Left against medical advice (finding)": '445060000' from "SNOMEDCT" display 'Left against medical advice (finding)'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Inpatient Encounters With An Opioid Or Benzodiazepine At Discharge"

define "Denominator":
  "Initial Population"

define "Inpatient Encounter With Age Greater Than Or Equal To 18":
  // Round 2: each inpatient encounter with its ED and observation encounters, from CQMElements, so that hospitalization() can be used in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"(["USQualityCore.Encounter": "Encounter Inpatient"], CQMElements."Emergency Department Encounter" union CQMElements."Observation Encounter")) InpatientHospitalEncounter
    where InpatientHospitalEncounter.status = 'finished'
      and InpatientHospitalEncounter.period ends during day of "Measurement Period"
      and Patient.ageInYearsAt ( date from start of InpatientHospitalEncounter.period ) >= 18

define "Inpatient Encounters With An Opioid Or Benzodiazepine At Discharge":
  "Inpatient Encounter With Age Greater Than Or Equal To 18" InpatientEncounter
    with ( "Opioid At Discharge"
      union "Benzodiazepine At Discharge" ) OpioidOrBenzodiazepineAtDischarge
      such that OpioidOrBenzodiazepineAtDischarge.authoredOn during InpatientEncounter.period

define "Benzodiazepine At Discharge":
  ["USQualityCore.MedicationRequest": "Schedule IV Benzodiazepines"] BenzoMedications
    without ["USQualityCore.TaskRejected"] TaskReject
      such that TaskReject.focus.references ( BenzoMedications )
        and TaskReject.code ~ FHIRCommon."Fulfill"
    where ( BenzoMedications.isCommunity ( )
        or BenzoMedications.isDischarge ( )
    )
      and ( BenzoMedications.isActive ( )
          or BenzoMedications.isCompleted ( )
      )
      and BenzoMedications.isOrder ( )

define "Opioid At Discharge":
  ["USQualityCore.MedicationRequest": "Schedule II, III and IV Opioid Medications"] OpioidMedications
    without ["USQualityCore.TaskRejected"] TaskReject
      such that TaskReject.focus.references ( OpioidMedications )
        and TaskReject.code ~ FHIRCommon."Fulfill"
    where ( OpioidMedications.isCommunity ( )
        or OpioidMedications.isDischarge ( )
    )
      and ( OpioidMedications.isActive ( )
          or OpioidMedications.isCompleted ( )
      )
      and OpioidMedications.isOrder ( )

define "Numerator":
  ( "Denominator" InpatientEncounter
      where ( Count("Opioid At Discharge" OpioidMedications
            where OpioidMedications.authoredOn during InpatientEncounter.period
            return distinct OpioidMedications.medication
        ) >= 2
      )
        or ( exists ( "Opioid At Discharge" OpioidDischargeMedications
              where OpioidDischargeMedications.authoredOn during InpatientEncounter.period
          )
            and exists ( "Benzodiazepine At Discharge" BenzodiazepineDischargeMedication
                where BenzodiazepineDischargeMedication.authoredOn during InpatientEncounter.period
            )
        )
  )

define "Denominator Exclusion":
  "Denominator" InpatientEncounter
    where exists ( ["USQualityCore.ConditionProblemsHealthConcerns": "Cancer Related Pain"] CancerPainProblem
        where CancerPainProblem.prevalencePeriod ( ) overlaps InpatientEncounter.period
          and CancerPainProblem.isVerified ( )
    )
      or ( InpatientEncounter.reasonCode in "Cancer Related Pain"
          or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Cancer Related Pain"] D
              where D.encounter.references ( InpatientEncounter )
          )
          or exists ( ClaimElements."Claim Item Diagnosis" C
              where C.isRelatedTo ( InpatientEncounter )
                and C.diagnosis in "Cancer Related Pain"
          )
      )
      or exists ( ["USQualityCore.ConditionProblemsHealthConcerns": "Sickle Cell Disease with and without Crisis"] SickleCellDiseaseProblem
          where SickleCellDiseaseProblem.prevalencePeriod ( ) overlaps InpatientEncounter.period
            and SickleCellDiseaseProblem.isVerified ( )
      )
      or ( InpatientEncounter.reasonCode in "Sickle Cell Disease with and without Crisis"
          or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Sickle Cell Disease with and without Crisis"] D
              where D.encounter.references ( InpatientEncounter )
          )
          or exists ( ClaimElements."Claim Item Diagnosis" C
              where C.isRelatedTo ( InpatientEncounter )
                and C.diagnosis in "Sickle Cell Disease with and without Crisis"
          )
      )
      or exists ( InpatientEncounter.treatmentForOpioidUseDisorders ( ) )
      or exists ( "Intervention Palliative Or Hospice Care" PalliativeOrHospiceCare
          // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
          where Coalesce(start of PalliativeOrHospiceCare.performed.toInterval(), PalliativeOrHospiceCare.authoredOn) during InpatientEncounter.hospitalization ( )
      )
      or ( InpatientEncounter.hospitalization.dischargeDisposition in "Discharge To Acute Care Facility"
          or InpatientEncounter.hospitalization.dischargeDisposition ~ "Discharge to home for hospice care (procedure)"
          or InpatientEncounter.hospitalization.dischargeDisposition ~ "Discharge to healthcare facility for hospice care (procedure)"
          or InpatientEncounter.hospitalization.dischargeDisposition ~ "Patient deceased during stay (discharge status = dead) (finding)"
          or InpatientEncounter.hospitalization.dischargeDisposition ~ "Left against medical advice (finding)"
      )

define fluent function treatmentForOpioidUseDisorders(encounter USQualityCore.Encounter):
  ( "Active Medications For Opioid Use Disorder" MedicationActiveTreatment
      let MedicationPeriod: MedicationActiveTreatment.medicationRequestPeriod ( )
      with ["USQualityCore.Procedure": "Opioid Medication Assisted Treatment (MAT)"] MAT
        such that MedicationPeriod is not null
          and MedicationPeriod overlaps day of MAT.performed.toInterval ( )
          and MedicationPeriod overlaps day of encounter.period
          and MAT.performed.toInterval ( ) overlaps encounter.period
          and MAT.status in { 'completed', 'in-progress' }
  )
    union ( "Ordered Medications For Opioid Use Disorder" MedicationOrderTreatment
        with ["USQualityCore.Procedure": "Opioid Medication Assisted Treatment (MAT)"] MAT
          such that MedicationOrderTreatment.authoredOn during day of MAT.performed.toInterval ( )
            and MAT.performed.toInterval ( ) overlaps encounter.period
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and MedicationOrderTreatment.authoredOn during day of encounter.hospitalization ( )
            and MAT.status in { 'completed', 'in-progress' }
    )
    union ( "Active Medications For Opioid Use Disorder" MedicationActiveTreatment
        let MedicationPeriod: MedicationActiveTreatment.medicationRequestPeriod ( )
        with ["USQualityCore.ConditionProblemsHealthConcerns": "Opioid Use Disorder"] OUD
          such that MedicationPeriod is not null
            and MedicationPeriod overlaps day of OUD.prevalencePeriod ( )
            and MedicationPeriod overlaps day of encounter.period
            and OUD.prevalencePeriod ( ) overlaps encounter.period
            and OUD.isVerified ( )
    )
    union ( "Ordered Medications For Opioid Use Disorder" MedicationOrderTreatment
        with ["USQualityCore.ConditionProblemsHealthConcerns": "Opioid Use Disorder"] OUD
          such that MedicationOrderTreatment.authoredOn during day of OUD.prevalencePeriod ( )
            and OUD.prevalencePeriod ( ) overlaps encounter.period
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and MedicationOrderTreatment.authoredOn during day of encounter.hospitalization ( )
            and OUD.isVerified ( )
    )

define "Active Medications For Opioid Use Disorder":
  ["USQualityCore.MedicationRequest": "Medications for Opioid Use Disorder (MOUD)"] MedicationTreatment
    where MedicationTreatment.isActive ( )
      and MedicationTreatment.isOrderIntent ( )

define "Ordered Medications For Opioid Use Disorder":
  ["USQualityCore.MedicationRequest": "Medications for Opioid Use Disorder (MOUD)"] MedicationTreatment
    without ["USQualityCore.TaskRejected"] TaskReject
      such that TaskReject.focus.references ( MedicationTreatment )
        and TaskReject.code ~ FHIRCommon."Fulfill"
    where ( MedicationTreatment.isActive ( )
        or MedicationTreatment.isCompleted ( )
    )
      and MedicationTreatment.isOrder ( )

define "Intervention Palliative Or Hospice Care":
  ( ["USQualityCore.ServiceRequest": "Palliative or Hospice Care"] PalliativeOrHospiceCareOrder
      where PalliativeOrHospiceCareOrder.status in { 'active', 'completed', 'on-hold' }
  )
    union ( ["USQualityCore.Procedure": "Palliative or Hospice Care"] PalliativeOrHospiceCarePerformed
        where PalliativeOrHospiceCarePerformed.status in { 'completed', 'in-progress' }
    )

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

// Round 2: removed the local hospitalizationWithPriorEDAndObservation(), which grouped each inpatient encounter with prior ED and observation encounters on every call; its calls are hospitalization() from CQMElements, on the inpatient encounters grouped once by CQMElements."Inpatient Hospitalization Encounters" (#21, #69)