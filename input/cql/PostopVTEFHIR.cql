library PostopVTEFHIR version '0.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '0.0.026'. The version has been incremented to '0.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMCumulativeMedicationDuration version '0.2.000' called CMD // Round 2: in place of hl7.fhir.us.cql.CumulativeMedicationDuration version '2.0.0' (#21)
include CQMUSQualityCoreCommon version '0.2.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include CQMElements version '0.8.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.7.000' called CQMInferences // Round 2: was version '0.5.000' (#21)
include CQMConcepts version '0.7.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
include MedicationCommon version '0.3.000' called MedicationCommon // Round 2: was version '0.2.000' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "HSLOC": 'https://www.cdc.gov/nhsn/cdaportal/terminology/codesystem/hsloc.html'
codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'

valueset "Abdominal or Pelvic CT Scan with Contrast": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.160'
valueset "Acute Brain or Spinal Injury or Hemorrhage": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.79'
valueset "Anti Factor Xa Assay": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.183'
valueset "Apixaban": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.1240.15.2.4005'
valueset "aPTT Tests": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.109'
valueset "Bleeding Disorder": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1029.286'
valueset "Cancer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.44'
valueset "CT Angiography of Chest": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.155'
valueset "CVC Insertion Procedure": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.27'
valueset "Diabetes": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.3'
valueset "Dalteparin Anticoagulant": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.263'
valueset "Emergency Department Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.292'
valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'
valueset "Enoxaparin Anticoagulant": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.268'
valueset "Ethnicity": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.837'
valueset "Extracorporeal Membrane Oxygenation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.81'
valueset "Federal Administrative Sex": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1021.121'
valueset "Fractures": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.10'
valueset "Fondaparinux Anticoagulant": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.262'
valueset "Functional and Mobility Impairment": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.6'
valueset "General and Neuraxial Anesthesia": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.208'
valueset "Heparin": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.264'
valueset "Heparin for VTE Treatment": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.29'
valueset "Hip Replacement Surgery": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.259'
valueset "Hormone Therapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.9'
valueset "Inferior Vena Cava (IVC) Filter Placement": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.151'
valueset "Intracranial Neurosurgery": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.260'
valueset "Intravenous Heparin Administration Route": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.26'
valueset "Knee Replacement Surgery": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.261'
valueset "Non Heparin Anticoagulants for VTE Treatment": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.30'
valueset "Not Present On Admission or Documentation Insufficient to Determine": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.198'
valueset "Obesity": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.8'
valueset "Observation Services": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1111.143'
valueset "Obstetrics and VTE Obstetrics": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.33'
valueset "Payer Type": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.3591'
valueset "Present on Admission or Clinically Undetermined": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.197'
valueset "Pulmonary Arterial Thrombectomy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.80'
valueset "Pulmonary Ventilation/Perfusion (VQ) Scan": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.170'
valueset "Race": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.836'
valueset "Respiratory Procedures": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.15'
valueset "Rivaroxaban Anticoagulant": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.260'
valueset "Smoking status": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.7'
valueset "Spinal Surgery": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.185'
valueset "Stroke": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.176'
valueset "Ultrasound of Lower Extremities": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.45'
valueset "Vascular Surgeries ICD10PCS": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.28'
valueset "Venous Thromboembolism": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.279'
valueset "VTE Prophylaxis": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.204'

code "Once daily (qualifier value)": '229797004' from "SNOMEDCT" display 'Once daily (qualifier value)'
code "Twice a day (qualifier value)": '229799001' from "SNOMEDCT" display 'Twice a day (qualifier value)'
code "Not applicable (qualifier value)": '473010000' from "SNOMEDCT" display 'Not applicable (qualifier value)'
code "Operating Room/Suite": '1096-7' from "HSLOC" display 'Operating Room/Suite'
code "Male (finding)": '248153007' from "SNOMEDCT" display 'Male (finding)'
code "Female (finding)": '248152002' from "SNOMEDCT" display 'Female (finding)'
code "Risk for venous thromboembolism": '72136-5' from "LOINC" display 'Risk for venous thromboembolism'
code "High": 'LA9193-9' from "LOINC" display 'High'
code "Personal history of other venous thrombosis and embolism": 'Z86.718' from "ICD10CM" display 'Personal history of other venous thrombosis and embolism'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Encounters With Age 18 And Older":
  // Round 2: each inpatient encounter with its ED and outpatient surgery encounters, from CQMElements, so that hospitalization() can be used in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"(["USQualityCore.Encounter": "Encounter Inpatient"], CQMElements."Emergency Department Encounter" union CQMElements."Outpatient Surgery Encounter")) EncounterIP
    where EncounterIP.period ends during day of "Measurement Period"
      and Patient.ageInYearsAt ( date from start of EncounterIP.period ) >= 18
      and EncounterIP.status = 'finished'

define "Encounters With Procedure With Anesthesia In The Operating Room":
  "Encounters With Age 18 And Older" AgeEncounter
    with ( ["USQualityCore.Procedure": "General and Neuraxial Anesthesia"] AnesthesiaProcedure
      where AnesthesiaProcedure.status = 'completed' ) CompletedAnesthesia
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      such that CompletedAnesthesia.performed.toInterval ( ) during AgeEncounter.hospitalization ( )
        and exists ( AgeEncounter.location EncounterLocation
            where exists ( [Location] ProceduralLocation
                where EncounterLocation.location.references ( ProceduralLocation )
                  and exists ( ProceduralLocation.type LocationType
                      where LocationType ~ "Operating Room/Suite"
                  )
            )
              and CompletedAnesthesia.performed.toInterval ( ) starts during EncounterLocation.period
        )

define "Initial Population":
  "Encounters With Procedure With Anesthesia In The Operating Room"

define "Denominator":
  "Initial Population"

define "Denominator Exclusion":
  "Encounters With Surgical Procedure And With Obstetrical Condition"
    union "Encounters With VTE Present On Admission"
    union "Encounters With ECMO Procedure"
    union "Encounters With Acute Brain Or Spinal Injury Or Hemorrhage Present On Admission"
    union "Encounters With Thrombectomy Before Or Same Day As Another Procedure"
    union "Intracranial Or Spinal Surgery Encounters With Discharge Less Than 5 Days After Surgery"
    union "Encounters With Length Of Stay Less Than 2 Days"
    union "Encounter That Is Also a Subsequent VTE Encounter"

define "Encounters With Surgical Procedure And With Obstetrical Condition":
  "Encounters With Procedure With Anesthesia In The Operating Room" EncounterWithSurgery
    where EncounterWithSurgery.reasonCode in "Obstetrics and VTE Obstetrics"
      or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Obstetrics and VTE Obstetrics"] D
          where D.encounter.references ( EncounterWithSurgery )
      )
      or exists ( ClaimElements."Claim Item Diagnosis" C
          where C.isRelatedTo ( EncounterWithSurgery )
            and C.diagnosis in "Obstetrics and VTE Obstetrics"
      )

define "Encounters With VTE Present On Admission":
  "Encounters With Procedure With Anesthesia In The Operating Room" InpatientEncounter
    with ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
      such that ( ClaimDiagnosis.encounter.references ( InpatientEncounter )
          or ClaimDiagnosis.serviced during InpatientEncounter.period
          or ClaimDiagnosis.claim.billablePeriod during InpatientEncounter.period
      )
        and ClaimDiagnosis.onAdmission in "Present on Admission or Clinically Undetermined"
        and ClaimDiagnosis.diagnosis in "Venous Thromboembolism"

define "Encounters With ECMO Procedure":
  "Encounters With Procedure With Anesthesia In The Operating Room" InpatientEncounter
    with ["USQualityCore.Procedure": "Extracorporeal Membrane Oxygenation"] ECMO
      such that ECMO.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
        and ECMO.performed.toInterval ( ) during InpatientEncounter.hospitalization ( )

define "Encounters With Acute Brain Or Spinal Injury Or Hemorrhage Present On Admission":
  "Encounters With Procedure With Anesthesia In The Operating Room" InpatientEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( InpatientEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Acute Brain or Spinal Injury or Hemorrhage"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( InpatientEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Acute Brain or Spinal Injury or Hemorrhage"] BrainSpineBleed
          such that D.condition.references ( BrainSpineBleed )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Encounters With Thrombectomy Before Or Same Day As Another Procedure":
  "Encounters With Procedure With Anesthesia In The Operating Room" InpatientEncounter
    with ["USQualityCore.Procedure": "Pulmonary Arterial Thrombectomy"] Thrombectomy
      such that Thrombectomy.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
        and Thrombectomy.performed.toInterval ( ) during InpatientEncounter.hospitalization ( )
        and Thrombectomy.performed.toInterval ( ) starts on or before day of start of InpatientEncounter.firstProcedure ( ).performed.toInterval ( )

define "Intracranial Or Spinal Surgery":
  ["USQualityCore.Procedure": "Intracranial Neurosurgery"] intN
    union ["USQualityCore.Procedure": "Spinal Surgery"] spS

define "Intracranial Or Spinal Surgery Encounters With Discharge Less Than 5 Days After Surgery":
  "Encounters With Procedure With Anesthesia In The Operating Room" InpatientEncounter
    with "Intracranial Or Spinal Surgery" BrainSpineSurgery
      such that BrainSpineSurgery.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
        and BrainSpineSurgery.performed.toInterval ( ) during InpatientEncounter.hospitalization ( )
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
        and InpatientEncounter.hospitalization ( ) ends less than 5 days after end of BrainSpineSurgery.performed.toInterval ( )

define "Encounters With Length Of Stay Less Than 2 Days":
  "Encounters With Procedure With Anesthesia In The Operating Room" InpatientEncounter
    // Round 2: hospitalizationLengthOfStay() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndEDLengthOfStay() (#21, #69)
    where InpatientEncounter.hospitalizationLengthOfStay ( ) < 2

define "Intracranial Or Spinal Surgery Encounter":
  "Encounters With Procedure With Anesthesia In The Operating Room" InpatientEncounter
    with "Intracranial Or Spinal Surgery" BrainSpineSurgery
      such that BrainSpineSurgery.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
        and BrainSpineSurgery.performed.toInterval ( ) during InpatientEncounter.hospitalization ( )
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
        and InpatientEncounter.hospitalization ( ) ends more than 5 days after end of BrainSpineSurgery.performed.toInterval ( )

define "Imaging Study for VTE":
  ["USQualityCore.LaboratoryResultObservation": "CT Angiography of Chest"] CT
    union ["USQualityCore.LaboratoryResultObservation": "Pulmonary Ventilation/Perfusion (VQ) Scan"] PV
    union ["USQualityCore.LaboratoryResultObservation": "Ultrasound of Lower Extremities"] UsLe
    union ["USQualityCore.LaboratoryResultObservation": "Abdominal or Pelvic CT Scan with Contrast"] PCT

define "Encounters With PostOp Imaging Study Within 30 Days of Surgery":
  "Encounters With Procedure With Anesthesia In The Operating Room" InpatientEncounter
    with "Imaging Study for VTE" ImagingStudy
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      such that ImagingStudy.effective.toInterval ( ) during InpatientEncounter.hospitalization ( )
        and ImagingStudy.status in { 'final', 'amended', 'corrected' }
        and ImagingStudy.effective.toInterval ( ) starts 30 days or less after end of InpatientEncounter.firstProcedure ( ).performed.toInterval ( )

define "Encounters Without Intracranial Or Spinal Surgery With PostOp Imaging Study Within 30 Days After Surgery":
  "Encounters With PostOp Imaging Study Within 30 Days of Surgery" ImagingStudyEncounter
    without "Intracranial Or Spinal Surgery Encounter" SurgeryEncounter
      such that SurgeryEncounter.period during ImagingStudyEncounter.period

define "Intravenous Heparin Administration":
  ["USQualityCore.MedicationAdministration": "Heparin"] HeparinMed
    where HeparinMed.dosage.route in "Intravenous Heparin Administration Route"
      and HeparinMed.status in { 'active', 'completed' }

define "Non Heparin Therapeutic Medication Order":
  "Apixaban Greater Than Or Equal To 10mg Daily"
    union "Dalteparin Greater Than Or Equal To 10,000 IU Daily"
    union "Enoxaparin Greater Than 80mg Daily"
    union "Fondaparinux Greater Than Or Equal To 5mg Daily"
    union "Rivaroxaban Greater Than Or Equal To 20 mg Daily"

define "Apixaban Greater Than Or Equal To 10mg Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "Apixaban"] ApixabanMed
    where ApixabanMed.isCompleted ( )
      and ApixabanMed.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and ApixabanMed.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Sum(["USQualityCore.MedicationAdministration": "Apixaban"] SameDayApixaban
          where SameDayApixaban.isCompleted()
            and SameDayApixaban.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
            and SameDayApixaban.effective.toInterval() starts during EncounterIP.hospitalization()
            and date from start of SameDayApixaban.effective.toInterval() = date from start of ApixabanMed.effective.toInterval()
            and SameDayApixaban.administrationDose() is not null
          return all SameDayApixaban.administrationDose()
      ) >= 10 'mg'
    return ApixabanMed

define "Dalteparin Greater Than Or Equal To 10,000 IU Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "Dalteparin Anticoagulant"] Dalteparin
    where Dalteparin.isCompleted ( )
      and Dalteparin.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and Dalteparin.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Sum(["USQualityCore.MedicationAdministration": "Dalteparin Anticoagulant"] SameDayDalteparin
          where SameDayDalteparin.isCompleted()
            and SameDayDalteparin.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
            and SameDayDalteparin.effective.toInterval() starts during EncounterIP.hospitalization()
            and SameDayDalteparin.dosage.dose.code.value = '[IU]'
            and date from start of SameDayDalteparin.effective.toInterval() = date from start of Dalteparin.effective.toInterval()
            and SameDayDalteparin.administrationDose() is not null
          return all SameDayDalteparin.administrationDose().value
      ) >= 10000
    return Dalteparin

define "Enoxaparin Greater Than 80mg Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "Enoxaparin Anticoagulant"] Enoxaparin
    where Enoxaparin.isCompleted ( )
      and Enoxaparin.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and Enoxaparin.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Sum(["USQualityCore.MedicationAdministration": "Enoxaparin Anticoagulant"] SameDayEnoxaparin
          where SameDayEnoxaparin.isCompleted()
            and SameDayEnoxaparin.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
            and SameDayEnoxaparin.effective.toInterval() starts during EncounterIP.hospitalization()
            and date from start of SameDayEnoxaparin.effective.toInterval() = date from start of Enoxaparin.effective.toInterval()
            and SameDayEnoxaparin.administrationDose() is not null
          return all SameDayEnoxaparin.administrationDose()
      ) > 80 'mg'
    return Enoxaparin

define "Fondaparinux Greater Than Or Equal To 5mg Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "Fondaparinux Anticoagulant"] Fondaparinux
    where Fondaparinux.isCompleted ( )
      and Fondaparinux.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and Fondaparinux.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Sum(["USQualityCore.MedicationAdministration": "Fondaparinux Anticoagulant"] SameDayFondaparinux
          where SameDayFondaparinux.isCompleted()
            and SameDayFondaparinux.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
            and SameDayFondaparinux.effective.toInterval() starts during EncounterIP.hospitalization()
            and date from start of SameDayFondaparinux.effective.toInterval() = date from start of Fondaparinux.effective.toInterval()
            and SameDayFondaparinux.administrationDose() is not null
          return all SameDayFondaparinux.administrationDose()
      ) >= 5 'mg'
    return Fondaparinux

define "Rivaroxaban Greater Than Or Equal To 20 mg Daily":
  from
    "Denominator" EncounterIP,
    ["USQualityCore.MedicationAdministration": "Rivaroxaban Anticoagulant"] Rivaroxaban
    where Rivaroxaban.isCompleted ( )
      and Rivaroxaban.isInpatient ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and Rivaroxaban.effective.toInterval ( ) starts during EncounterIP.hospitalization ( )
      and Sum(["USQualityCore.MedicationAdministration": "Rivaroxaban Anticoagulant"] SameDayRivaroxaban
          where SameDayRivaroxaban.isCompleted()
            and SameDayRivaroxaban.isInpatient()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
            and SameDayRivaroxaban.effective.toInterval() starts during EncounterIP.hospitalization()
            and date from start of SameDayRivaroxaban.effective.toInterval() = date from start of Rivaroxaban.effective.toInterval()
            and SameDayRivaroxaban.administrationDose() is not null
          return all SameDayRivaroxaban.administrationDose()
      ) >= 20 'mg'
    return Rivaroxaban

define "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study Between 5 And 30 Days After Surgery":
  from
    "Encounters With Procedure With Anesthesia In The Operating Room" InpatientEncounter,
    "Intracranial Or Spinal Surgery" BrainSpineSurgery,
    "Imaging Study for VTE" ImagingStudy
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
    where BrainSpineSurgery.performed.toInterval ( ) during InpatientEncounter.hospitalization ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and ImagingStudy.effective.toInterval ( ) during InpatientEncounter.hospitalization ( )
      and ImagingStudy.status in { 'final', 'amended', 'corrected' }
      and ImagingStudy.effective during Interval[end of InpatientEncounter.firstProcedure ( ).performed.toInterval ( ) + 5 days, end of InpatientEncounter.firstProcedure ( ).performed.toInterval ( ) + 30 days]
    return InpatientEncounter

define "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And Intravenous Heparin":
  from
    "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study Between 5 And 30 Days After Surgery" BrainSpinalEncounter,
    "Imaging Study for VTE" ImagingStudy,
    "Intravenous Heparin Administration" IntravenousHeparin
    where IntravenousHeparin.effective.toInterval ( ) starts 24 hours or less after end of ImagingStudy.effective.toInterval ( )
    return BrainSpinalEncounter

define "Numerator":
  "Encounters With PostOp Imaging Study Without Intracranial Or Spinal Surgery With Evidence of VTE"
    union "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study With Evidence Of VTE"
    union "Subsequent Encounters With VTE Within 30 Days PostOp"

define "Encounters With PostOp Imaging Study Without Intracranial Or Spinal Surgery With Evidence of VTE":
  "Encounters With PostOp Imaging Study And Non Heparin Therapeutic Anticoagulant Without Intracranial Or Spinal Surgery"
    union "Encounters With PostOp Imaging Study And Intravenous Heparin With At Least 2 AntiFactorXa Tests Without Intracranial Or Spinal Surgery"
    union "Encounters With PostOp Imaging Study And Intravenous Heparin With At Least 2 APTT Tests Without Intracranial Or Spinal Surgery"
    union "Encounters With PostOp Imaging Study And IVC Filter Placement Without Intracranial Or Spinal Surgery"
    union "Encounters With PostOp Imaging Study And VTE Diagnosis Not Present On Admission Without Intracranial Or Spinal Surgery"

define "Encounters With PostOp Imaging Study And Non Heparin Therapeutic Anticoagulant Without Intracranial Or Spinal Surgery":
  from
    "Encounters Without Intracranial Or Spinal Surgery With PostOp Imaging Study Within 30 Days After Surgery" QualifyingEncounter,
    "Imaging Study for VTE" ImagingStudy,
    "Non Heparin Therapeutic Medication Order" Anticoagulant
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
    where ImagingStudy.effective.toInterval ( ) starts during QualifyingEncounter.hospitalization ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and Anticoagulant.effective.toInterval ( ) during QualifyingEncounter.hospitalization ( )
      and Anticoagulant.effective.toInterval ( ) 24 hours or less after end of ImagingStudy.effective.toInterval ( )
    return QualifyingEncounter

define "Encounters With PostOp Imaging Study And Intravenous Heparin Without Intracranial Or Spinal Surgery":
  from
    "Encounters Without Intracranial Or Spinal Surgery With PostOp Imaging Study Within 30 Days After Surgery" QualifyingEncounter,
    "Imaging Study for VTE" ImagingStudy,
    ["USQualityCore.MedicationAdministration": "Heparin for VTE Treatment"] HeparinGiven
    where HeparinGiven.status = 'completed'
      and ImagingStudy.status in { 'final', 'amended', 'corrected' }
      and HeparinGiven.effective.toInterval ( ) starts 24 hours or less after end of ImagingStudy.effective.toInterval ( )
    return QualifyingEncounter

define "Encounters With PostOp Imaging Study And Intravenous Heparin With At Least 2 AntiFactorXa Tests Without Intracranial Or Spinal Surgery":
  "Encounters With PostOp Imaging Study And Intravenous Heparin Without Intracranial Or Spinal Surgery" ImagingHeparinEncounter
    where Count(ImagingHeparinEncounter.antiFactorXaAssayHeparinMonitoringTests()) > 1

define "Encounters With PostOp Imaging Study And Intravenous Heparin With At Least 2 APTT Tests Without Intracranial Or Spinal Surgery":
  "Encounters With PostOp Imaging Study And Intravenous Heparin Without Intracranial Or Spinal Surgery" ImagingHeparinEncounter
    where Count(ImagingHeparinEncounter.aPTTHeparinMonitoringTests()) > 1

define "Encounters With PostOp Imaging Study And IVC Filter Placement Without Intracranial Or Spinal Surgery":
  from
    "Encounters Without Intracranial Or Spinal Surgery With PostOp Imaging Study Within 30 Days After Surgery" QualifyingEncounter,
    "Imaging Study for VTE" ImagingStudy,
    ["USQualityCore.Procedure": "Inferior Vena Cava (IVC) Filter Placement"] IVCFilterPlacement
    where IVCFilterPlacement.status = 'completed'
      and ImagingStudy.status in { 'final', 'amended', 'corrected' }
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and ImagingStudy.effective.toInterval ( ) starts during QualifyingEncounter.hospitalization ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and IVCFilterPlacement.performed.toInterval ( ) starts during QualifyingEncounter.hospitalization ( )
      and IVCFilterPlacement.performed.toInterval ( ) starts 24 hours or less after end of ImagingStudy.effective.toInterval ( )
    return QualifyingEncounter

define "Encounters With PostOp Imaging Study And VTE Diagnosis Not Present On Admission Without Intracranial Or Spinal Surgery":
  "Encounters Without Intracranial Or Spinal Surgery With PostOp Imaging Study Within 30 Days After Surgery" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Venous Thromboembolism"
          and ( CD.onAdmission in "Not Present On Admission or Documentation Insufficient to Determine"
              or CD.onAdmission is null
          )
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Venous Thromboembolism"] VTE
          such that D.condition.references ( VTE )
        where ( D.presentOnAdmission ( ) in "Not Present On Admission or Documentation Insufficient to Determine"
            or D.presentOnAdmission ( ) is null
        )
    )

define "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study With Evidence Of VTE":
  "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And Non Heparin Therapeutic Anticoagulant"
    union "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And Intravenous Heparin With At Least 2 AntiFactorXa Tests"
    union "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And Intravenous Heparin With At Least 2 APTT Tests"
    union "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And IVC Filter Placement"
    union "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And VTE Diagnosis Not Present On Admission"

define "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And Non Heparin Therapeutic Anticoagulant":
  from
    "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study Between 5 And 30 Days After Surgery" BrainSpinalEncounter,
    "Imaging Study for VTE" ImagingStudy,
    "Non Heparin Therapeutic Medication Order" Anticoagulant
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
    where ImagingStudy.effective.toInterval ( ) starts during BrainSpinalEncounter.hospitalization ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and Anticoagulant.effective.toInterval ( ) during BrainSpinalEncounter.hospitalization ( )
      and Anticoagulant.effective.toInterval ( ) 24 hours or less after end of ImagingStudy.effective.toInterval ( )
    return BrainSpinalEncounter

define "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And Intravenous Heparin With At Least 2 AntiFactorXa Tests":
  "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And Intravenous Heparin" SurgicalHeparinEncounter
    where ( Count(SurgicalHeparinEncounter.antiFactorXaAssayHeparinMonitoringTests()) > 1 )

define "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And Intravenous Heparin With At Least 2 APTT Tests":
  "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And Intravenous Heparin" SurgicalHeparinEncounter
    where ( Count(SurgicalHeparinEncounter.aPTTHeparinMonitoringTests()) > 1 )

define "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And IVC Filter Placement":
  from
    "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study Between 5 And 30 Days After Surgery" BrainSpinalEncounter,
    "Imaging Study for VTE" ImagingStudy,
    ["USQualityCore.Procedure": "Inferior Vena Cava (IVC) Filter Placement"] IVCFilterPlacement
    where IVCFilterPlacement.status = 'completed'
      and ImagingStudy.status in { 'final', 'amended', 'corrected' }
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and ImagingStudy.effective.toInterval ( ) starts during BrainSpinalEncounter.hospitalization ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and IVCFilterPlacement.performed.toInterval ( ) during BrainSpinalEncounter.hospitalization ( )
      and IVCFilterPlacement.performed.toInterval ( ) starts 24 hours or less after end of ImagingStudy.effective.toInterval ( )
    return BrainSpinalEncounter

define "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study And VTE Diagnosis Not Present On Admission":
  "Intracranial Or Spinal Surgery Encounters With PostOp Imaging Study Between 5 And 30 Days After Surgery" BrainSpinalEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( BrainSpinalEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Venous Thromboembolism"
          and ( CD.onAdmission in "Not Present On Admission or Documentation Insufficient to Determine"
              or CD.onAdmission is null
          )
    ) 
      else exists ( BrainSpinalEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Venous Thromboembolism"] VTE
          such that D.condition.references ( VTE )
        where ( D.presentOnAdmission ( ) in "Not Present On Admission or Documentation Insufficient to Determine"
            or D.presentOnAdmission ( ) is null
        )
    )

define "VTE Medication Ordered Or Prescribed":
  ( ["USQualityCore.MedicationRequest": "Non Heparin Anticoagulants for VTE Treatment"] VTEMedRequest
      where VTEMedRequest.status in { 'active', 'completed' }
  )
    union ( ["USQualityCore.MedicationRequest": "Heparin for VTE Treatment"] VTEMedRequest
        where VTEMedRequest.status in { 'active', 'completed' }
    )

define "Subsequent Encounters With VTE Diagnosis And VTE Medication":
  "Subsequent Qualifying Encounter" Encounter
    with "VTE Medication Ordered Or Prescribed" VTEMeds
      such that VTEMeds.authoredOn during Encounter.period
    where Encounter.reasonCode in "Venous Thromboembolism"
      or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Venous Thromboembolism"] VTEDiagnosis
          where VTEDiagnosis.encounter.references ( Encounter )
      )
      or exists ( ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
          where ClaimDiagnosis.isRelatedTo ( Encounter )
            and ClaimDiagnosis.diagnosis in "Venous Thromboembolism"
      )

define "Subsequent Encounters With VTE Within 30 Days PostOp":
  from
    "Subsequent Encounters With VTE Diagnosis And VTE Medication" SubsequentVTE,
    "Encounters With Procedure With Anesthesia In The Operating Room" IndexEncounter
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
    let HospitalizationPeriod: IndexEncounter.hospitalization ( )
    where SubsequentVTE.period starts after end of IndexEncounter.period
      and SubsequentVTE.period starts 30 days or less after end of IndexEncounter.firstProcedure ( ).performed.toInterval ( )
    return SubsequentVTE

define "All Candidate Encounters":
  // Round 2: each inpatient encounter with its ED and outpatient surgery encounters, from CQMElements, so that hospitalization() can be used in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"(["USQualityCore.Encounter": "Encounter Inpatient"], CQMElements."Emergency Department Encounter" union CQMElements."Outpatient Surgery Encounter")) EncounterIP
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
    let HospitalizationPeriod: EncounterIP.hospitalization ( )
    where EncounterIP.period ends during day of "Measurement Period"
      and AgeInYearsAt(date from start of EncounterIP.period) >= 18
      and EncounterIP.status = 'finished'

define "Encounters With Obstetrics Or VTE Condition":
  from
    "All Candidate Encounters" Encounter
    where Encounter.reasonCode in "Obstetrics and VTE Obstetrics"
      or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Obstetrics and VTE Obstetrics"] D
          where D.encounter.references ( Encounter )
      )
      or exists ( ClaimElements."Claim Item Diagnosis" C
          where C.isRelatedTo ( Encounter )
            and C.diagnosis in "Obstetrics and VTE Obstetrics"
      )

define "Subsequent Qualifying Encounter":
  "All Candidate Encounters" ENC
    where AgeInYearsAt(date from start of ENC.period) >= 18
      and ENC.period ends during day of "Measurement Period"
      and not ( ENC.id in "Encounters With Obstetrics Or VTE Condition".id )

define "Encounter That Is Also a Subsequent VTE Encounter":
  "Initial Population" IndexEncounter
    with "Subsequent Encounters With VTE Within 30 Days PostOp" SubsequentEncounter
      such that IndexEncounter.id = SubsequentEncounter.id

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
        where ClaimDiagnosis.isRelatedTo ( QualifyingEncounter )
    )
    return Tuple {
      encounterId: QualifyingEncounter.id,
      diagnosis: ClaimDiagnoses.diagnosis,
      POA: ClaimDiagnoses.onAdmission
    }

define "High Risk Indicator For VTE":
  "Initial Population" EncounterIP
    with ( ["USQualityCore.ObservationScreeningAssessment": "Risk for venous thromboembolism"] VTERiskAssessment
      where VTERiskAssessment.status.value in { 'final', 'amended', 'corrected' }
        and ( VTERiskAssessment.value as FHIR.CodeableConcept ) ~ "High" ) HighRiskAssessment
      such that start of HighRiskAssessment.effective.toInterval ( ) before start of EncounterIP.period
        or start of HighRiskAssessment.effective.toInterval ( ) during EncounterIP.period

define "History of VTE":
  "Initial Population" EncounterIP
    with ["USQualityCore.ConditionProblemsHealthConcerns": "Personal history of other venous thrombosis and embolism"] PriorVTE
      such that ( start of PriorVTE.prevalencePeriod ( ) before start of EncounterIP.period
          // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
          or start of PriorVTE.prevalencePeriod ( ) during EncounterIP.hospitalization ( )
      )
        and ( PriorVTE.verificationStatus is null
            or not PriorVTE.isRefuted ( )
        )

define "Risk Variable Age 18-29":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 18
      and AgeAtEncounterStart <= 29
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Age 30-39":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 30
      and AgeAtEncounterStart <= 39
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Age 40-49":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 40
      and AgeAtEncounterStart <= 49
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Age 50-59":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 50
      and AgeAtEncounterStart <= 59
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Age 60-69":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 60
      and AgeAtEncounterStart <= 69
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Age 70-79":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 70
      and AgeAtEncounterStart <= 79
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Age 80+":
  "Initial Population" EncounterIP
    let AgeAtEncounterStart: Patient.ageInYearsAt ( date from start of EncounterIP.period )
    where AgeAtEncounterStart >= 80
    return Tuple {
      encounterId: EncounterIP.id,
      age: AgeAtEncounterStart
    }

define "Risk Variable Male":
  exists ( "Initial Population" )
    and "SDE Sex" ~ "Male (finding)"

define "Risk Variable Female":
  exists ( "Initial Population" )
    and "SDE Sex" ~ "Female (finding)"

define "Risk Variable Bleeding Disorder":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Bleeding Disorder"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Cancer":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Cancer"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Catheter Insertion":
  ["USQualityCore.Procedure": "CVC Insertion Procedure"] CatheterInsertion
    with "Initial Population" EncounterIP
      such that CatheterInsertion.performed.toInterval ( ) during EncounterIP.period
        and CatheterInsertion.status = 'completed'
    return Tuple {
      procedureCode: CatheterInsertion.code
    }

define "Risk Variable Diabetes":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Diabetes"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Fractures":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Fractures"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Hip Knee Replacement":
  ( ["USQualityCore.Procedure": "Hip Replacement Surgery"]
    union ["USQualityCore.Procedure": "Knee Replacement Surgery"] ) ReplacementSurgery
    with "Initial Population" EncounterIP
      such that ReplacementSurgery.performed.toInterval ( ) during EncounterIP.period
        and ReplacementSurgery.status = 'completed'
    return Tuple {
      procedureCode: ReplacementSurgery.code
    }

define "Risk Variable History of VTE":
  "Initial Population" EncounterIP
    where exists ( "High Risk Indicator For VTE" HighRiskEncounter
        where HighRiskEncounter.id = EncounterIP.id
    )
      or exists ( "History of VTE" PriorVTEEncounter
          where PriorVTEEncounter.id = EncounterIP.id
      )
    return Tuple {
      encounterId: EncounterIP.id,
      highRiskOrVTEHistory: true
    }

define "Risk Variable Hormone Therapy":
  from
    "Initial Population" EncounterIP,
    ["USQualityCore.MedicationRequest": "Hormone Therapy"] HormoneMed
    where HormoneMed.status in { 'active', 'completed' }
      and ( HormoneMed.authoredOn before start of EncounterIP.period
          or HormoneMed.authoredOn during EncounterIP.period
      )
    return Tuple {
      encounterId: EncounterIP.id,
      medicationCode: HormoneMed.medication
    }

define "Risk Variable Immobility":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Functional and Mobility Impairment"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Obesity":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Obesity"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Respiratory Operations":
  ["USQualityCore.Procedure": "Respiratory Procedures"] RespiratoryProcedure
    with "Initial Population" EncounterIP
      such that RespiratoryProcedure.performed.toInterval ( ) during EncounterIP.period
        and RespiratoryProcedure.status = 'completed'
    return Tuple {
      procedureCode: RespiratoryProcedure.code
    }

define "Risk Variable Stroke":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Stroke"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Tobacco Use":
  from
    "Initial Population" EncounterIP,
    ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( EncounterIP )
      and ClaimDiagnosis.diagnosis in "Smoking status"
    return Tuple {
      encounterId: EncounterIP.id,
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }

define "Risk Variable Vascular Surgery":
  ["USQualityCore.Procedure": "Vascular Surgeries ICD10PCS"] VascularSurgery
    with "Initial Population" EncounterIP
      such that VascularSurgery.performed.toInterval ( ) during EncounterIP.period
        and VascularSurgery.status = 'completed'
    return Tuple {
      procedureCode: VascularSurgery.code
    }

// Round 2: removed the local hospitalizationWithPriorOutpatientSurgeryAndED(), which grouped each inpatient encounter with prior ED and outpatient surgery encounters on every call; its calls are hospitalization() from CQMElements, on the inpatient encounters grouped once by CQMElements."Inpatient Hospitalization Encounters" (#21, #69)

define fluent function administrationDose(theAdministration USQualityCore.MedicationAdministration):
  FHIRHelpers.ToQuantity ( theAdministration.dosage.dose as FHIR.Quantity )

// Round 2: removed the local hospitalizationWithPriorOutpatientSurgeryAndEDLengthOfStay(); its calls are hospitalizationLengthOfStay() from CQMElements (#21, #69)

define fluent function firstProcedure(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.Procedure": "General and Neuraxial Anesthesia"] FirstProc
      where FirstProc.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
        and FirstProc.performed.toInterval() starts during QualifyingEncounter.hospitalization()
      sort by start of performed.toInterval()
  )

define fluent function antiFactorXaAssayHeparinMonitoringTests(QualifyingEncounter USQualityCore.Encounter):
  from
    ["USQualityCore.MedicationAdministration": "Heparin"] HeparinMedication,
    ["USQualityCore.LaboratoryResultObservation": "Anti Factor Xa Assay"] AntiFXaHepMonitoringTest
    where AntiFXaHepMonitoringTest.effective.toInterval ( ) 35 hours or less after start of HeparinMedication.effective.toInterval ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and AntiFXaHepMonitoringTest.effective.toInterval ( ) during QualifyingEncounter.hospitalization ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and HeparinMedication.effective.toInterval ( ) during QualifyingEncounter.hospitalization ( )
    return AntiFXaHepMonitoringTest

define fluent function aPTTHeparinMonitoringTests(QualifyingEncounter USQualityCore.Encounter):
  from
    ["USQualityCore.MedicationAdministration": "Heparin"] HeparinMedication,
    ["USQualityCore.LaboratoryResultObservation": "aPTT Tests"] aPTTHepMonitoringTest
    where aPTTHepMonitoringTest.effective.toInterval ( ) 35 hours or less after start of HeparinMedication.effective.toInterval ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and aPTTHepMonitoringTest.effective.toInterval ( ) during QualifyingEncounter.hospitalization ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorOutpatientSurgeryAndED() (#21, #69)
      and HeparinMedication.effective.toInterval ( ) during QualifyingEncounter.hospitalization ( )
    return aPTTHepMonitoringTest

define fluent function encountersDiagnosis(theEncounter USQualityCore.Encounter):
  theEncounter.reasonReference EncDiag
    return singleton from ( ( [ConditionEncounterDiagnosis] ConditionED
        union [ConditionProblemsHealthConcerns] ConditionPHC ) Cond
        where EncDiag.references ( Cond.id )
    )

define fluent function dosage(theRequest USQualityCore.MedicationRequest):
  theRequest R
    let dosageInstruction: singleton from R.dosageInstruction,
    dosageRate: singleton from dosageInstruction.doseAndRate
    return FHIRHelpers.ToQuantity ( dosageRate.dose as FHIR.SimpleQuantity )