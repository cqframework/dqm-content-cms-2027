library CMS1218FHIRHHRF version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.008'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include CQMElements version '0.6.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.6.000' called CQMInferences // Round 2: was version '0.5.000' (#21)
include CQMConcepts version '0.7.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "Acute Respiratory Failure": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.88'
valueset "Albumin Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.221'
valueset "Anesthesia Requiring Monitored Care": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.255'
valueset "Arterial Blood pH": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.96'
valueset "ASA Physical Status Class": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.217'
valueset "Aspartate transaminase Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.224'
valueset "Bicarbonate Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.139'
valueset "Bilirubin Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.223'
valueset "Blood Urea Nitrogen Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.218'
valueset "Carbon Dioxide Partial Pressure In Arterial Blood": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.95'
valueset "Creatinine Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.2363'
valueset "Degenerative Neurological Disorder": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.241'
valueset "Elective Inpatient Encounter": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.85'
valueset "Emergency Department Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.292'
valueset "General and Neuraxial Anesthesia Excluding Local, Regional, And Axillary": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.208'
valueset "Head, Neck, And Thoracic Surgeries With High Risk Airway Compromise": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.251'
valueset "Hematocrit Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.114'
valueset "Hemoglobin Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.219'
valueset "Intubation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.179'
valueset "Leukocyte Count Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.222'
valueset "Major Surgical Procedure": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4056'
valueset "Mechanical Ventilation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.107'
valueset "Neuromuscular Disorder": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.239'
valueset "Non Invasive Oxygen Therapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.213'
valueset "Non Invasive Oxygen Therapy By Nasal Cannula Or Mask": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.209'
valueset "Obstetrical Or Pregnancy Related Conditions": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.263'
valueset "Observation Services": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1111.143'
valueset "Outpatient Surgery Service": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1110.38'
valueset "Oxygen Partial Pressure In Arterial Blood": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.94'
valueset "Platelet Count Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.127'
valueset "Present On Admission Or Clinically Undetermined": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.197'
valueset "Procedural Hospital Locations": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.216'
valueset "Smoking Status": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.220'
valueset "Sodium Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.119'
valueset "Tracheostomy Diagnoses": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.89'
valueset "Tracheostomy Procedures": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.181'
valueset "White Blood Cells Count Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.129'
valueset "Deficiency Anemias ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.36'
valueset "Heart Failure ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.34'
valueset "Diabetes CC ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.37'
valueset "Liver Disease ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.39'
valueset "Peripheral Vascular Disease ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.40'
valueset "Pulmonary Circulation Disease ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.41'
valueset "Valvular Disease ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.42'
valueset "Weight loss ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.43'

code "American society of anesthesiologists morbidity state": '97816-3' from "LOINC" display 'American society of anesthesiologists morbidity state'
code "Removal of endotracheal tube (procedure)": '271280005' from "SNOMEDCT" display 'Removal of endotracheal tube (procedure)'
code "Systolic blood pressure": '8480-6' from "LOINC" display 'Systolic blood pressure'
code "Gas panel - Arterial blood": '24336-0' from "LOINC" display 'Gas panel - Arterial blood'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Elective Inpatient Encounter With OR Procedure Within 3 Days"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Encounter With Degenerative Neurological Disorder"
    union "Encounter With High Risk To Airway Head Neck And Thoracic Surgery"
    union "Encounter With Mechanical Ventilation That Starts More Than One Hour Prior To Start Of First OR Procedure"
    union "Encounter With Neuromuscular Disorder"
    union "Encounter With PaCO2 Greater Than 50 And Arterial pH Less Than 7.30 Within 48 Hours Prior To Start Of First OR Procedure"
    union "Encounter With PaO2 Less Than 50 Within 48 Hours Prior To Start Of First OR Procedure"
    union "Encounter With Principal Diagnosis Of Acute Respiratory Failure"
    union "Encounter With Diagnosis Of Acute Respiratory Failure Present On Admission"
    union "Encounter With Tracheostomy Present On Admission"
    union "Encounter With Tracheostomy Prior To Or On The Same Day Of First OR Procedure"

define "Numerator":
  "Encounter With Intubation Outside Of Procedural Area Within 30 Days Of End Of First OR Procedure"
    union "Encounter With Mechanical Ventilation Outside Of Procedural Area Within 30 Days Of End Of First OR Procedure And Preceded By Non Invasive Oxygen Therapy"
    union "Encounter With Extubation Outside Of Procedural Area Within 30 Days Of End Of First OR Procedure More Than 48 Hours After End Of Anesthesia"
    union "Encounter With Mechanical Ventilation Starting During Last OR Procedure Within 30 Days Of First OR Procedure And Continuing More Than 48 Hours And Not Preceded By Non Invasive Oxygen Therapy Or Anesthesia"

define "Elective Inpatient Encounter With OR Procedure Within 3 Days":
  "Elective Inpatient Encounter With Age And Without Obstetrical Condition" ElectiveEncounter
    let FirstProcedure: ElectiveEncounter.firstProcedure ( )
    where FirstProcedure is not null
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
      and FirstProcedure.performed.toInterval ( ) starts 3 days or less after start of ElectiveEncounter.hospitalization ( )

define "Elective Inpatient Encounter With Age And Without Obstetrical Condition":
  "Elective Inpatient Encounter With Age 18 And Older Without ED Visit" ElectiveEncounter
    where not ( ElectiveEncounter.reasonCode in "Obstetrical Or Pregnancy Related Conditions"
        or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Obstetrical Or Pregnancy Related Conditions"] D
            where D.encounter.references ( ElectiveEncounter )
        )
        or exists ( ClaimElements."Claim Item Diagnosis" C
            where C.isRelatedTo ( ElectiveEncounter )
              and C.diagnosis in "Obstetrical Or Pregnancy Related Conditions"
        )
    )

define "Elective Inpatient Encounter With Age 18 And Older Without ED Visit":
  // Round 2: each elective inpatient encounter with its observation and outpatient surgery encounters (not ED), from CQMElements, so that hospitalization() can be used in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() and hospitalizationServiceStartWithoutED() (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"(["USQualityCore.Encounter": "Elective Inpatient Encounter"], CQMElements."Observation Encounter" union CQMElements."Outpatient Surgery Encounter")) ElectiveEncounter
    where ElectiveEncounter.status = 'finished'
      and ElectiveEncounter.period ends during day of "Measurement Period"
      and Patient.ageInYearsAt ( date from start of ElectiveEncounter.period ) >= 18
      and not exists ( ["USQualityCore.Encounter": "Emergency Department Visit"] EDVisit
          where EDVisit.status = 'finished'
            // Round 2: start of hospitalization() from CQMElements in place of the local hospitalizationServiceStartWithoutED() (#21, #69)
            and ( EDVisit.period ends 1 hour or less on or before start of ElectiveEncounter.hospitalization ( )
                or ( end of EDVisit.period on or before start of ElectiveEncounter.period
                    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
                    and EDVisit.period overlaps ElectiveEncounter.hospitalization ( )
                )
            )
      )

define "Encounter With Intubation Outside Of Procedural Area Within 30 Days Of End Of First OR Procedure":
  from
    "Denominator" EncounterWithSurgery,
    ["USQualityCore.Procedure": "Intubation"] EndotrachealTubeIn
    let IntubationTime: EndotrachealTubeIn.performed.toInterval ( ),
    FirstProcedureTime: EncounterWithSurgery.firstProcedure ( ).performed.toInterval ( ),
    GATime: EndotrachealTubeIn.latestGeneralAnesthesiaOrMAC ( ).performed.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
    HospitalizationPeriod: EncounterWithSurgery.hospitalization ( )
    where EndotrachealTubeIn.status = 'completed'
      and IntubationTime starts 30 days or less after end of FirstProcedureTime
      and IntubationTime starts during HospitalizationPeriod
      and IntubationTime starts after end of GATime
      and EncounterWithSurgery.isOutsideProceduralHospitalLocationAt ( IntubationTime )
      and not ( "Intubation During General Anesthesia And MAC".id contains EndotrachealTubeIn.id )
    return EncounterWithSurgery

define "Encounter With Mechanical Ventilation Outside Of Procedural Area Within 30 Days Of End Of First OR Procedure And Preceded By Non Invasive Oxygen Therapy":
  from
    "Denominator" EncounterWithSurgery,
    ["USQualityCore.Procedure": "Mechanical Ventilation"] Ventilation,
    "Noninvasive Oxygen Therapy" OxygenSupport
    let MVTime: Ventilation.performed.toInterval ( ),
    FirstProcedureTime: EncounterWithSurgery.firstProcedure ( ).performed.toInterval ( ),
    GATime: Ventilation.latestGeneralAnesthesiaOrMAC ( ).performed.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
    HospitalizationPeriod: EncounterWithSurgery.hospitalization ( ),
    OxygenTime: OxygenSupport.oxygenTherapyInterval ( )
    where Ventilation.status = 'completed'
      and MVTime starts 30 days or less after end of FirstProcedureTime
      and MVTime starts during HospitalizationPeriod
      and MVTime starts after end of GATime
      and OxygenTime starts during Interval[end of GATime, start of MVTime )
      and EncounterWithSurgery.isOutsideProceduralHospitalLocationAt ( MVTime )
      and not ( "Mechanical Ventilation During General Anesthesia And MAC".id contains Ventilation.id )
    return EncounterWithSurgery

define "Encounter With Extubation Outside Of Procedural Area Within 30 Days Of End Of First OR Procedure More Than 48 Hours After End Of Anesthesia":
  from
    "Denominator" EncounterWithSurgery,
    ["USQualityCore.Procedure": "Removal of endotracheal tube (procedure)"] Extubation
    let ExtubationTime: Extubation.performed.toInterval ( ),
    FirstProcedureTime: EncounterWithSurgery.firstProcedure ( ).performed.toInterval ( ),
    GATime: Extubation.latestGeneralAnesthesiaOrMAC ( ).performed.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
    HospitalizationPeriod: EncounterWithSurgery.hospitalization ( )
    where Extubation.status = 'completed'
      and ExtubationTime during HospitalizationPeriod
      and ExtubationTime starts 30 days or less after end of FirstProcedureTime
      and ExtubationTime starts more than 48 hours after end of GATime
      and EncounterWithSurgery.isOutsideProceduralHospitalLocationAt ( ExtubationTime )
      and not ( "Extubation With Preceding Noninvasive Oxygen".id contains Extubation.id )
      and not ( "Extubation During General Anesthesia".id contains Extubation.id )
    return EncounterWithSurgery

define "Encounter With Mechanical Ventilation Starting During Last OR Procedure Within 30 Days Of First OR Procedure And Continuing More Than 48 Hours And Not Preceded By Non Invasive Oxygen Therapy Or Anesthesia":
  from
    "Denominator" EncounterWithSurgery,
    ["USQualityCore.Procedure": "Mechanical Ventilation"] Ventilation
    let MVTime: Ventilation.performed.toInterval ( ),
    FirstProcedureTime: EncounterWithSurgery.firstProcedure ( ).performed.toInterval ( ),
    LastProcedure: EncounterWithSurgery.lastGeneralAnesthesiaOrMACInEncounter ( ),
    LastProcedureTime: LastProcedure.performed.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
    HospitalizationPeriod: EncounterWithSurgery.hospitalization ( )
    where Ventilation.status = 'completed'
      and LastProcedure is not null
      and MVTime starts during LastProcedureTime
      and end of MVTime more than 48 hours after end of LastProcedureTime
      and MVTime starts during HospitalizationPeriod
      and end of LastProcedureTime during Interval[end of FirstProcedureTime, end of FirstProcedureTime + 30 days]
      and not exists ( "Noninvasive Oxygen Therapy" OxygenSupport
          let OxygenTime: OxygenSupport.oxygenTherapyInterval ( )
          where OxygenTime overlaps Interval[end of LastProcedureTime, end of MVTime]
      )
    return EncounterWithSurgery

define "Encounter With Degenerative Neurological Disorder":
  "Denominator" EncounterWithSurgery
    where EncounterWithSurgery.reasonCode in "Degenerative Neurological Disorder"
      or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Degenerative Neurological Disorder"] D
          where D.encounter.references ( EncounterWithSurgery )
      )
      or exists ( ClaimElements."Claim Item Diagnosis" C
          where C.isRelatedTo ( EncounterWithSurgery )
            and C.diagnosis in "Degenerative Neurological Disorder"
      )

define "Encounter With High Risk To Airway Head Neck And Thoracic Surgery":
  "Denominator" EncounterWithSurgery
    with ["USQualityCore.Procedure": "Head, Neck, And Thoracic Surgeries With High Risk Airway Compromise"] HeadNeckProcedure
      such that HeadNeckProcedure.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
        and HeadNeckProcedure.performed.toInterval ( ) starts during EncounterWithSurgery.hospitalization ( )

define "Encounter With Mechanical Ventilation That Starts More Than One Hour Prior To Start Of First OR Procedure":
  "Denominator" EncounterWithSurgery
    with ["USQualityCore.Procedure": "Mechanical Ventilation"] Ventilation
      such that Ventilation.status = 'completed'
        and Ventilation.performed.toInterval ( ) starts more than 1 hour before start of EncounterWithSurgery.firstProcedure ( ).performed.toInterval ( )
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
        and Ventilation.performed.toInterval ( ) starts during EncounterWithSurgery.hospitalization ( )

define "Encounter With Neuromuscular Disorder":
  "Denominator" EncounterWithSurgery
    where EncounterWithSurgery.reasonCode in "Neuromuscular Disorder"
      or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Neuromuscular Disorder"] D
          where D.encounter.references ( EncounterWithSurgery )
      )
      or exists ( ClaimElements."Claim Item Diagnosis" C
          where C.isRelatedTo ( EncounterWithSurgery )
            and C.diagnosis in "Neuromuscular Disorder"
      )

define "Encounter With PaCO2 Greater Than 50 And Arterial pH Less Than 7.30 Within 48 Hours Prior To Start Of First OR Procedure":
  from
    "Denominator" EncounterWithSurgery,
    ["USQualityCore.LaboratoryResultObservation": "Gas panel - Arterial blood"] ABGPanel
    let FirstProcedureTime: EncounterWithSurgery.firstProcedure ( ).performed.toInterval ( ),
    ABGPanelInterval: ABGPanel.effective.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
    HospitalizationPeriod: EncounterWithSurgery.hospitalization ( ),
    PaCO2Component: ABGPanel.component Comp
      where Comp.code in "Carbon Dioxide Partial Pressure In Arterial Blood",
    pHComponent: ABGPanel.component Comp
      where Comp.code in "Arterial Blood pH",
    PaCO2Value: First(PaCO2Component).value as Quantity,
    pHValue: First(pHComponent).value as Quantity
    where ABGPanel.isResulted ( )
      and ABGPanelInterval starts 48 hours or less before start of FirstProcedureTime
      and ABGPanelInterval starts during HospitalizationPeriod
      and exists ( PaCO2Component )
      and exists ( pHComponent )
      and PaCO2Value > 50 'mm[Hg]'
      and pHValue < 7.30 '[pH]'
    return EncounterWithSurgery

define "Encounter With PaO2 Less Than 50 Within 48 Hours Prior To Start Of First OR Procedure":
  from
    "Denominator" EncounterWithSurgery,
    ["USQualityCore.LaboratoryResultObservation": "Oxygen Partial Pressure In Arterial Blood"] Oxygen
    let OxygenTime: Oxygen.effective.toInterval ( ),
    FirstProcedureTime: EncounterWithSurgery.firstProcedure ( ).performed.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
    HospitalizationPeriod: EncounterWithSurgery.hospitalization ( )
    where Oxygen.isResulted ( )
      and OxygenTime starts 48 hours or less before start of FirstProcedureTime
      and ( Oxygen.value as Quantity ) < 50 'mm[Hg]'
      and OxygenTime starts during HospitalizationPeriod
    return EncounterWithSurgery

define "Encounter With Principal Diagnosis Of Acute Respiratory Failure":
  "Denominator" EncounterWithSurgery
    with ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
      such that ClaimDiagnosis.isRelatedTo ( EncounterWithSurgery )
        and ClaimDiagnosis.diagnosisType.isPrincipalDiagnosis ( )
        and ClaimDiagnosis.diagnosis in "Acute Respiratory Failure"

define "Encounter With Diagnosis Of Acute Respiratory Failure Present On Admission":
  "Denominator" EncounterWithSurgery
    with ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
      such that ClaimDiagnosis.isRelatedTo ( EncounterWithSurgery )
        and ClaimDiagnosis.onAdmission in "Present On Admission Or Clinically Undetermined"
        and ClaimDiagnosis.diagnosis in "Acute Respiratory Failure"

define "Encounter With Tracheostomy Present On Admission":
  "Denominator" EncounterWithSurgery
    with ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
      such that ClaimDiagnosis.isRelatedTo ( EncounterWithSurgery )
        and ClaimDiagnosis.onAdmission in "Present On Admission Or Clinically Undetermined"
        and ClaimDiagnosis.diagnosis in "Tracheostomy Diagnoses"

define "Encounter With Tracheostomy Prior To Or On The Same Day Of First OR Procedure":
  "Encounter With Tracheostomy Before Day Of First OR Procedure"
    union "Encounter With Tracheostomy Same Day Of First OR Procedure"

define "Encounter With Tracheostomy Before Day Of First OR Procedure":
  "Denominator" EncounterWithSurgery
    with ["USQualityCore.Procedure": "Tracheostomy Procedures"] TracheostomySurgery
      such that TracheostomySurgery.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
        and TracheostomySurgery.performed.toInterval ( ) starts during EncounterWithSurgery.hospitalization ( )
        and TracheostomySurgery.performed.toInterval ( ) starts before day of EncounterWithSurgery.firstProcedure ( ).performed.toInterval ( )

define "Encounter With Tracheostomy Same Day Of First OR Procedure":
  "Denominator" EncounterWithSurgery
    with ["USQualityCore.Procedure": "Tracheostomy Procedures"] TracheostomySurgery
      such that TracheostomySurgery.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
        and TracheostomySurgery.performed.toInterval ( ) starts during EncounterWithSurgery.hospitalization ( )
        and TracheostomySurgery.performed.toInterval ( ) starts during day of EncounterWithSurgery.firstProcedure ( ).performed.toInterval ( )

define "General Anesthesia And MAC":
  ( ["USQualityCore.Procedure": "Anesthesia Requiring Monitored Care"]
    union ["USQualityCore.Procedure": "General and Neuraxial Anesthesia Excluding Local, Regional, And Axillary"] ) Anesthesia
    where Anesthesia.status = 'completed'

define "Noninvasive Oxygen Therapy":
  "Noninvasive Oxygen Therapy Procedure"
    union "Noninvasive Oxygen Therapy Assessment"

define "Noninvasive Oxygen Therapy Assessment":
  ["USQualityCore.SimpleObservation": "Non Invasive Oxygen Therapy"] OxygenTherapyAssessment
    where OxygenTherapyAssessment.isResulted ( )

define "Noninvasive Oxygen Therapy Procedure":
  ["USQualityCore.Procedure": "Non Invasive Oxygen Therapy By Nasal Cannula Or Mask"] OxygenTherapyProcedure
    where OxygenTherapyProcedure.status = 'completed'

define "Intubation During General Anesthesia And MAC":
  from
    "Denominator" EncounterWithSurgery,
    ["USQualityCore.Procedure": "Intubation"] ProceduralIntubation,
    "General Anesthesia And MAC" ProcedureWithAnesthesia
    let IntubationTime: ProceduralIntubation.performed.toInterval ( ),
    AnesthesiaTime: ProcedureWithAnesthesia.performed.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
    HospitalizationPeriod: EncounterWithSurgery.hospitalization ( )
    where ProceduralIntubation.status = 'completed'
      and IntubationTime starts during AnesthesiaTime
      and IntubationTime starts during HospitalizationPeriod
    return ProceduralIntubation

define "Mechanical Ventilation During General Anesthesia And MAC":
  from
    "Denominator" EncounterWithSurgery,
    ["USQualityCore.Procedure": "Mechanical Ventilation"] ProceduralVentilation,
    "General Anesthesia And MAC" ProcedureWithAnesthesia
    let MVTime: ProceduralVentilation.performed.toInterval ( ),
    AnesthesiaTime: ProcedureWithAnesthesia.performed.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
    HospitalizationPeriod: EncounterWithSurgery.hospitalization ( )
    where ProceduralVentilation.status = 'completed'
      and MVTime starts during AnesthesiaTime
      and MVTime starts during HospitalizationPeriod
    return ProceduralVentilation

define "Extubation During General Anesthesia":
  from
    "Denominator" EncounterWithSurgery,
    ["USQualityCore.Procedure": "Removal of endotracheal tube (procedure)"] GAExtubation,
    "General Anesthesia And MAC" Anesthesia
    let GAExtubationTime: GAExtubation.performed.toInterval ( ),
    AnesthesiaTime: Anesthesia.performed.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
    HospitalizationPeriod: EncounterWithSurgery.hospitalization ( )
    where GAExtubation.status = 'completed'
      and GAExtubationTime starts during AnesthesiaTime
      and GAExtubationTime starts during HospitalizationPeriod
    return GAExtubation

define "Extubation With Preceding Noninvasive Oxygen":
  from
    "Denominator" EncounterWithSurgery,
    ["USQualityCore.Procedure": "Removal of endotracheal tube (procedure)"] Extubation,
    "Noninvasive Oxygen Therapy" OxygenSupport
    let ExtubationTime: Extubation.performed.toInterval ( ),
    AnesthesiaTime: Extubation.latestGeneralAnesthesiaOrMAC ( ).performed.toInterval ( ),
    OxygenTime: OxygenSupport.oxygenTherapyInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
    HospitalizationPeriod: EncounterWithSurgery.hospitalization ( )
    where Extubation.status = 'completed'
      and ExtubationTime starts during HospitalizationPeriod
      and ExtubationTime starts after AnesthesiaTime
      and OxygenTime starts during Interval[end of AnesthesiaTime, start of ExtubationTime )
    return Extubation

define "Risk Variable All Encounter Diagnoses With POA Indication":
  "Initial Population" QualifyingEncounter
    let ClaimDiagnoses: ( ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
        where ClaimDiagnosis.isRelatedTo ( QualifyingEncounter )
    )
    return Tuple {
      encounterId: QualifyingEncounter.id,
      diagnosis: ClaimDiagnoses.diagnosis,
      POA: ClaimDiagnoses.onAdmission
    }

define "Risk Variable ASA Physical Status Class":
  "Initial Population" QualifyingEncounter
    let LatestASA: Last(["USQualityCore.ObservationScreeningAssessment": "American society of anesthesiologists morbidity state"] ASAclass
        where ASAclass.isResulted()
          // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
          and(ASAclass.effective.latest() during QualifyingEncounter.hospitalization()
              // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
              or ASAclass.effective.latest() before QualifyingEncounter.hospitalization()
          )
          and(ASAclass.value as FHIR.CodeableConcept) is not null
          and(ASAclass.value as FHIR.CodeableConcept) in "ASA Physical Status Class"
        sort by effective.latest()
    )
    return Tuple {
      encounterId: QualifyingEncounter.id,
      ASA: LatestASA.value as FHIR.CodeableConcept
    }

define "Risk Variable Encounter Procedures":
  from
    ["USQualityCore.Procedure": "Major Surgical Procedure"] SurgicalProcedure,
    "Initial Population" QualifyingEncounter
    where SurgicalProcedure.status = 'completed'
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
      and SurgicalProcedure.performed.toInterval ( ) starts during QualifyingEncounter.hospitalization ( )
    return Tuple {
      encounterId: QualifyingEncounter.id,
      procedureId: SurgicalProcedure.id,
      procedureCode: SurgicalProcedure.code,
      procedureRank: SurgicalProcedure.procedureRank ( QualifyingEncounter ),
      procedureTime: SurgicalProcedure.performed.toInterval ( )
    }

define "Risk Variable First Albumin In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstAlbumin: QualifyingEncounter.firstAlbumin ( )
    }

define "Risk Variable First Arterial pH In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      FirstpH: QualifyingEncounter.firstArterialpH ( )
    }

define "Risk Variable First AST In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstAST: QualifyingEncounter.firstAST ( )
    }

define "Risk Variable First Bicarbonate In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstBicarbonate: QualifyingEncounter.firstBicarbonate ( )
    }

define "Risk Variable First Bilirubin In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstBilirubin: QualifyingEncounter.firstBilirubin ( )
    }

define "Risk Variable First Blood Urea Nitrogen In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstBUN: QualifyingEncounter.firstBloodUreaNitrogen ( )
    }

define "Risk Variable First BMI":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstBMI: QualifyingEncounter.firstBMI ( )
    }

define "Risk Variable First Body Temperature In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstBodyTemp: QualifyingEncounter.firstBodyTemperature ( )
    }

define "Risk Variable First Carbon Dioxide In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      FirstPaCO2: QualifyingEncounter.firstCarbonDioxide ( )
    }

define "Risk Variable First Creatinine In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstCreatinine: QualifyingEncounter.firstCreatinine ( )
    }

define "Risk Variable First Heart Rate In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstHeartRate: QualifyingEncounter.firstHeartRate ( )
    }

define "Risk Variable First Hematocrit In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstHematocrit: QualifyingEncounter.firstHematocrit ( )
    }

define "Risk Variable First Hemoglobin In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstHemoglobin: QualifyingEncounter.firstHemoglobin ( )
    }

define "Risk Variable First Leukocyte Count In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstLeukocyte: QualifyingEncounter.firstLeukocyte ( )
    }

define "Risk Variable First Oxygen In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstOxygen: QualifyingEncounter.firstOxygen ( )
    }

define "Risk Variable First Platelet Count In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstPlatelet: QualifyingEncounter.firstPlatelet ( )
    }

define "Risk Variable First Respiratory Rate In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstRespiratoryRate: QualifyingEncounter.firstRespiratoryRate ( )
    }

define "Risk Variable First Sodium In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstSodium: QualifyingEncounter.firstSodium ( )
    }

define "Risk Variable First Systolic Blood Pressure In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstSystolic: QualifyingEncounter.firstSystolicBloodPressure ( )
    }

define "Risk Variable First White Blood Cell Count In Encounter":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      firstWBCcount: QualifyingEncounter.firstWhiteBloodCellCount ( )
    }

define "Risk Variable Principal Procedure":
  from
    ["USQualityCore.Procedure": "Major Surgical Procedure"] PrincipalProcedure,
    "Initial Population" QualifyingEncounter
    let ProcedureRank: PrincipalProcedure.procedureRank ( QualifyingEncounter )
    where PrincipalProcedure.status = 'completed'
      and ProcedureRank = 1
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
      and PrincipalProcedure.performed.toInterval ( ) starts during QualifyingEncounter.hospitalization ( )
    return Tuple {
      encounterId: QualifyingEncounter.id,
      procedureId: PrincipalProcedure.id,
      procedureCode: PrincipalProcedure.code,
      procedureRank: ProcedureRank,
      procedureTime: PrincipalProcedure.performed.toInterval ( )
    }

define "Risk Variable Smoking Status":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      latestSmokingStatus: QualifyingEncounter.latestSmokingStatus ( )
    }

define "Risk Variable Deficiency Anemias":
  flatten ( "Initial Population" QualifyingEncounter
      return ( ( QualifyingEncounter.claimDiagnosesIn ( "Deficiency Anemias ICD10CM Elixhauser" ) ) Diagnosis
          return Tuple {
            encounterId: QualifyingEncounter.id,
            code: Diagnosis.code,
            poa: Diagnosis.poa
          }
      )
  )

define "Risk Variable Heart Failure":
  flatten ( "Initial Population" QualifyingEncounter
      return ( ( QualifyingEncounter.claimDiagnosesIn ( "Heart Failure ICD10CM Elixhauser" ) ) Diagnosis
          return Tuple {
            encounterId: QualifyingEncounter.id,
            code: Diagnosis.code,
            poa: Diagnosis.poa
          }
      )
  )

define "Risk Variable Diabetes CC":
  flatten ( "Initial Population" QualifyingEncounter
      return ( ( QualifyingEncounter.claimDiagnosesIn ( "Diabetes CC ICD10CM Elixhauser" ) ) Diagnosis
          return Tuple {
            encounterId: QualifyingEncounter.id,
            code: Diagnosis.code,
            poa: Diagnosis.poa
          }
      )
  )

define "Risk Variable Liver Disease":
  flatten ( "Initial Population" QualifyingEncounter
      return ( ( QualifyingEncounter.claimDiagnosesIn ( "Liver Disease ICD10CM Elixhauser" ) ) Diagnosis
          return Tuple {
            encounterId: QualifyingEncounter.id,
            code: Diagnosis.code,
            poa: Diagnosis.poa
          }
      )
  )

define "Risk Variable Peripheral Vascular Disease":
  flatten ( "Initial Population" QualifyingEncounter
      return ( ( QualifyingEncounter.claimDiagnosesIn ( "Peripheral Vascular Disease ICD10CM Elixhauser" ) ) Diagnosis
          return Tuple {
            encounterId: QualifyingEncounter.id,
            code: Diagnosis.code,
            poa: Diagnosis.poa
          }
      )
  )

define "Risk Variable Pulmonary Circulation Disease":
  flatten ( "Initial Population" QualifyingEncounter
      return ( ( QualifyingEncounter.claimDiagnosesIn ( "Pulmonary Circulation Disease ICD10CM Elixhauser" ) ) Diagnosis
          return Tuple {
            encounterId: QualifyingEncounter.id,
            code: Diagnosis.code,
            poa: Diagnosis.poa
          }
      )
  )

define "Risk Variable Valvular Disease":
  flatten ( "Initial Population" QualifyingEncounter
      return ( ( QualifyingEncounter.claimDiagnosesIn ( "Valvular Disease ICD10CM Elixhauser" ) ) Diagnosis
          return Tuple {
            encounterId: QualifyingEncounter.id,
            code: Diagnosis.code,
            poa: Diagnosis.poa
          }
      )
  )

define "Risk Variable Weight Loss":
  flatten ( "Initial Population" QualifyingEncounter
      return ( ( QualifyingEncounter.claimDiagnosesIn ( "Weight loss ICD10CM Elixhauser" ) ) Diagnosis
          return Tuple {
            encounterId: QualifyingEncounter.id,
            code: Diagnosis.code,
            poa: Diagnosis.poa
          }
      )
  )

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define fluent function firstAlbumin(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Albumin Lab Test"] Albumin
      where Albumin.isResulted()
        and Albumin.earliestDuringHospitalization(QualifyingEncounter)
        and Albumin.value is not null
        and(Albumin.value as Quantity).unit in { 'g/dL', 'umol/L' }
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstArterialpH(encounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Gas panel - Arterial blood"] ABGPanel
      let pHComponent: First(ABGPanel.component Comp
          where Comp.code in "Arterial Blood pH"
            and(Comp.value as Quantity).unit = '[pH]'
      )
      where ABGPanel.isResulted()
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
        and ABGPanel.effective.toInterval() during encounter.hospitalization()
        and pHComponent is not null
      return Tuple {
        pHResult: pHComponent.value as Quantity,
        labTime: ABGPanel.effective.earliest()
      }
      sort by labTime
  ).pHResult

define fluent function firstAST(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Aspartate transaminase Lab Test"] ASTTest
      where ASTTest.isResulted()
        and ASTTest.earliestDuringHospitalization(QualifyingEncounter)
        and ASTTest.value is not null
        and(ASTTest.value as Quantity).unit in { 'U/L', 'IU/L' }
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstBicarbonate(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Bicarbonate Lab Test"] BicarbonateTest
      where BicarbonateTest.isResulted()
        and BicarbonateTest.earliestDuringHospitalization(QualifyingEncounter)
        and BicarbonateTest.value is not null
        and(BicarbonateTest.value as Quantity).unit = 'mmol/L'
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstBilirubin(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Bilirubin Lab Test"] BilirubinTest
      where BilirubinTest.isResulted()
        and BilirubinTest.earliestDuringHospitalization(QualifyingEncounter)
        and BilirubinTest.value is not null
        and(BilirubinTest.value as Quantity).unit in { 'mg/dL', 'umol/L' }
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstBMI(QualifyingEncounter USQualityCore.Encounter):
  First(["USCore.BMIProfile"] FirstBodyMass
      where FirstBodyMass.isResulted()
        and FirstBodyMass.earliestDuringHospitalization(QualifyingEncounter)
        and FirstBodyMass.value is not null
        and(FirstBodyMass.value as Quantity).unit = 'kg/m2'
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstBodyTemperature(QualifyingEncounter USQualityCore.Encounter):
  First(["USCore.BodyTemperatureProfile"] FirstTemperature
      where FirstTemperature.isResulted()
        and FirstTemperature.earliestDuringHospitalization(QualifyingEncounter)
        and FirstTemperature.value is not null
        and(FirstTemperature.value as Quantity).unit in { 'Cel', '[degF]' }
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstCarbonDioxide(encounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Gas panel - Arterial blood"] ABGPanel
      let CO2Component: First(ABGPanel.component Comp
          where Comp.code in "Carbon Dioxide Partial Pressure In Arterial Blood"
            and(Comp.value as Quantity).unit = 'mm[Hg]'
      )
      where ABGPanel.isResulted()
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
        and ABGPanel.effective.toInterval() during encounter.hospitalization()
        and CO2Component is not null
      return Tuple {
        CO2Result: CO2Component.value as Quantity,
        labTime: ABGPanel.effective.earliest()
      }
      sort by labTime
  ).CO2Result

define fluent function firstCreatinine(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Creatinine Lab Test"] CreatinineTest
      where CreatinineTest.isResulted()
        and CreatinineTest.earliestDuringHospitalization(QualifyingEncounter)
        and CreatinineTest.value is not null
        and(CreatinineTest.value as Quantity).unit in { 'mg/dL', 'umol/L' }
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstHeartRate(QualifyingEncounter USQualityCore.Encounter):
  First(["USCore.HeartRateProfile"] FirstHeartBeats
      where FirstHeartBeats.isResulted()
        and FirstHeartBeats.earliestDuringHospitalization(QualifyingEncounter)
        and FirstHeartBeats.value is not null
        and(FirstHeartBeats.value as Quantity).unit = '/min'
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstHematocrit(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Hematocrit Lab Test"] HematocritTest
      where HematocritTest.isResulted()
        and HematocritTest.earliestDuringHospitalization(QualifyingEncounter)
        and HematocritTest.value is not null
        and(HematocritTest.value as Quantity).unit = '%'
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstHemoglobin(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Hemoglobin Lab Test"] HemoglobinTest
      where HemoglobinTest.isResulted()
        and HemoglobinTest.earliestDuringHospitalization(QualifyingEncounter)
        and HemoglobinTest.value is not null
        and(HemoglobinTest.value as Quantity).unit in { 'g/dL', 'mmol/L' }
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstLeukocyte(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Leukocyte Count Lab Test"] LeukocyteCount
      where LeukocyteCount.isResulted()
        and LeukocyteCount.earliestDuringHospitalization(QualifyingEncounter)
        and LeukocyteCount.value is not null
        and(LeukocyteCount.value as Quantity).unit in { '{cells}/uL', '10*3/uL', '10*9/L', '/mm3' }
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstOxygen(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Oxygen Partial Pressure In Arterial Blood"] OxygenTest
      where OxygenTest.isResulted()
        and OxygenTest.earliestDuringHospitalization(QualifyingEncounter)
        and OxygenTest.value is not null
        and(OxygenTest.value as Quantity).unit = 'mm[Hg]'
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstPlatelet(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Platelet Count Lab Test"] PlateletCount
      where PlateletCount.isResulted()
        and PlateletCount.earliestDuringHospitalization(QualifyingEncounter)
        and PlateletCount.value is not null
        and(PlateletCount.value as Quantity).unit in { '10*3/uL', '10*9/L', '/mm3' }
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstRespiratoryRate(QualifyingEncounter USQualityCore.Encounter):
  First(["USCore.RespiratoryRateProfile"] FirstRespiration
      where FirstRespiration.isResulted()
        and FirstRespiration.earliestDuringHospitalization(QualifyingEncounter)
        and FirstRespiration.value is not null
        and(FirstRespiration.value as Quantity).unit = '/min'
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstSodium(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Sodium Lab Test"] SodiumTest
      where SodiumTest.isResulted()
        and SodiumTest.earliestDuringHospitalization(QualifyingEncounter)
        and SodiumTest.value is not null
        and(SodiumTest.value as Quantity).unit in { 'meq/L', 'mmol/L' }
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstBloodPressureDuringHospitalization(encounter USQualityCore.Encounter):
  First(["USCore.BloodPressureProfile"] BloodPressure
      where BloodPressure.isResulted()
        and BloodPressure.earliestDuringHospitalization(encounter)
        and exists(BloodPressure.component SBPComponent
            where SBPComponent.code ~ "Systolic blood pressure"
              and SBPComponent.value is not null
              and(SBPComponent.value as Quantity).unit = 'mm[Hg]'
        )
      sort by effective.earliest()
  )

define fluent function firstSystolicBloodPressure(encounter USQualityCore.Encounter):
  First(from
      (encounter.firstBloodPressureDuringHospitalization().component) SBPComponent
      where SBPComponent.code ~ "Systolic blood pressure"
        and SBPComponent.value is not null
        and(SBPComponent.value as Quantity).unit = 'mm[Hg]'
      return SBPComponent.value as Quantity
  )

define fluent function firstWhiteBloodCellCount(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "White Blood Cells Count Lab Test"] WBCCount
      where WBCCount.isResulted()
        and WBCCount.earliestDuringHospitalization(QualifyingEncounter)
        and WBCCount.value is not null
        and(WBCCount.value as Quantity).unit in { '{cells}/uL', '10*3/uL', '10*9/L', '/mm3' }
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstBloodUreaNitrogen(QualifyingEncounter USQualityCore.Encounter):
  First(["USQualityCore.LaboratoryResultObservation": "Blood Urea Nitrogen Lab Test"] BUN
      where BUN.isResulted()
        and BUN.earliestDuringHospitalization(QualifyingEncounter)
        and BUN.value is not null
        and(BUN.value as Quantity).unit in { 'mg/dL', 'umol/L' }
      sort by effective.earliest()
  ).value as Quantity

define fluent function firstProcedure(encounter USQualityCore.Encounter):
  First(["USQualityCore.Procedure": "General and Neuraxial Anesthesia Excluding Local, Regional, And Axillary"] AnesthesiaProcedure
      where AnesthesiaProcedure.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
        and AnesthesiaProcedure.performed.toInterval() starts during encounter.hospitalization()
        and not exists(CQMElements."Emergency Department Encounter" EDVisit
            where AnesthesiaProcedure.encounter.references(EDVisit)
        )
      sort by start of performed.toInterval()
  )

define fluent function lastGeneralAnesthesiaOrMACInEncounter(encounter USQualityCore.Encounter):
  Last("General Anesthesia And MAC" AnesthesiaProcedure
      where AnesthesiaProcedure.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
        and AnesthesiaProcedure.performed.toInterval() starts during encounter.hospitalization()
      sort by start of performed.toInterval()
  )

define fluent function latestGeneralAnesthesiaOrMAC(event FHIR.Procedure):
  Last("General Anesthesia And MAC" AnesthesiaProcedure
      where AnesthesiaProcedure.performed.toInterval() ends before start of event.performed.toInterval()
      sort by 
      end of performed.toInterval()
  )

define fluent function latestSmokingStatus(QualifyingEncounter USQualityCore.Encounter):
  Last(["USCore.SmokingStatusProfile"] SMStatus
      where SMStatus.isResulted()
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
        and(SMStatus.effective.latest() during QualifyingEncounter.hospitalization()
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
            or SMStatus.effective.latest() before QualifyingEncounter.hospitalization()
        )
        and(SMStatus.value as FHIR.CodeableConcept) is not null
        and(SMStatus.value as FHIR.CodeableConcept) in "Smoking Status"
      sort by effective.latest()
  ).value as FHIR.CodeableConcept

define fluent function earliestDuringHospitalization(observation FHIR.Observation, encounter USQualityCore.Encounter):
  // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorObservationAndOutpatientSurgery() (#21, #69)
  observation.effective.earliest ( ) during encounter.hospitalization ( )

define fluent function procedureRank(targetProcedure FHIR.Procedure, parentEncounter USQualityCore.Encounter):
  singleton from ( distinct ( ClaimElements."Claim Item Procedure" ClaimProcedure
        where ( ClaimProcedure.encounter.references ( parentEncounter )
            or ClaimProcedure.serviced during parentEncounter.period
            or ClaimProcedure.claim.billablePeriod during parentEncounter.period
        )
          and ( ClaimProcedure.procedure as FHIR.Reference ).references ( targetProcedure )
        return ClaimProcedure.procedureSequence
    )
  )

// Round 2: removed the local hospitalizationEncounterWithoutED(), hospitalizationServiceStartWithoutED() and hospitalizationWithPriorObservationAndOutpatientSurgery(), which grouped each elective inpatient encounter with prior observation and outpatient surgery encounters on every call; their calls use hospitalization() from CQMElements, or the encounter itself, on the encounters grouped once by CQMElements."Inpatient Hospitalization Encounters" (#21, #69)

define fluent function oxygenTherapyInterval(oxygenSupport Choice<FHIR.Procedure, USQualityCore.SimpleObservation>):
  case
    when oxygenSupport is Procedure then ( oxygenSupport as Procedure ).performed.toInterval ( )
    when oxygenSupport is SimpleObservation then ( oxygenSupport as SimpleObservation ).effective.toInterval ( ) 
    else null as Interval<DateTime>end

define fluent function isOutsideProceduralHospitalLocationAt(encounter USQualityCore.Encounter, eventInterval Interval<DateTime>):
  // Round 2: the encounter itself, already grouped with its observation and outpatient surgery encounters by CQMElements."Inpatient Hospitalization Encounters", in place of the local hospitalizationEncounterWithoutED() (#21)
  not exists ( ( CQMElements."Encounter Locations" ( { encounter }, [USQualityCore.Location] ) ) HospitalLocation
      where eventInterval starts during HospitalLocation.period.toInterval ( )
        and exists ( HospitalLocation.location.type LocationType
            where LocationType in "Procedural Hospital Locations"
        )
  )

define fluent function claimDiagnosesIn(encounter USQualityCore.Encounter, diagnosisValueSet System.ValueSet):
  ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
    where ClaimDiagnosis.isRelatedTo ( encounter )
      and ClaimDiagnosis.diagnosis in diagnosisValueSet
    return Tuple {
      code: ClaimDiagnosis.diagnosis,
      poa: ClaimDiagnosis.onAdmission
    }