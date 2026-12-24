library CMSFHIR0529HybridHospitalWideReadmission version '0.8.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '0.7.002'. The version has been incremented to '0.8.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
include CQMElements version '0.6.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "LOINC": 'http://loinc.org'

valueset "Bicarbonate Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.139'
valueset "Creatinine Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.2363'
valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'
valueset "Glucose Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.134'
valueset "Hematocrit Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.114'
valueset "Medicare Advantage Payer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1104.12'
valueset "Medicare FFS Payer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1104.10'
valueset "Non Invasive Oxygen Therapy by Nasal Cannula or Mask": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.209'
valueset "Non Invasive Oxygen Therapy Device Codes": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1170.57'
valueset "Oxygen Saturation by Pulse Oximetry": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.151'
valueset "Payer Type": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.3591'
valueset "Potassium Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.117'
valueset "Sodium Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.119'
valueset "White Blood Cells Count Lab Test": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.129'

code "Systolic blood pressure": '8480-6' from "LOINC" display 'Systolic BP'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Inpatient Encounters of Patients Aged 65 and Older"

define "Inpatient Encounters of Patients Aged 65 and Older":
  ( CQMElements."Hospitalization Encounters" ( CQMElements."Inpatient Encounter"
    // Round 2: observation and outpatient surgery encounters added to the grouping, so that hospitalization() and hospitalizationLengthOfStay() from CQMElements can be used in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon; CQMElements counts only finished encounters (#21, #69)
    union CQMElements."Emergency Department Encounter"
    union CQMElements."Observation Encounter"
    union CQMElements."Outpatient Surgery Encounter" ) ) EncounterInpatient
    with ( [USQualityCore.Coverage: "Medicare FFS Payer"]
      union [USQualityCore.Coverage: "Medicare Advantage Payer"] ) MedicarePayer
      such that EncounterInpatient.type in CQMConcepts."Encounter Inpatient"
        // Round 2: hospitalizationLengthOfStay() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService().lengthInDays() from the deprecated CQMCommon (#21, #69)
        and EncounterInpatient.hospitalizationLengthOfStay ( ) < 365
        and EncounterInpatient.status = 'finished'
        and Patient.ageInYearsAt ( date from start of EncounterInpatient.period ) >= 65
        and EncounterInpatient.period ends during day of "Measurement Period"

define "SDE Encounter With First Body Temperature":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstTemperature: First([USCore.BodyTemperatureProfile] Temperature
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where Temperature.effective.earliest() during EncounterInpatient.hospitalization()
          and Temperature.status in { 'final', 'amended', 'corrected' }
          and Temperature.value is not null
        sort by effective.earliest()
    )
    where FirstTemperature is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstTemperatureResult: FirstTemperature.value as Quantity,
      Timing: FirstTemperature.effective.earliest ( )
    }

define "SDE Encounter With First Heart Rate":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstHeartRate: First([USCore.HeartRateProfile] HeartRate
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where HeartRate.effective.earliest() during EncounterInpatient.hospitalization()
          and HeartRate.status in { 'final', 'amended', 'corrected' }
          and HeartRate.value is not null
        sort by effective.earliest()
    )
    where FirstHeartRate is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstHeartRateResult: FirstHeartRate.value as Quantity,
      Timing: FirstHeartRate.effective.earliest ( )
    }

define "SDE Encounter With First Oxygen Saturation":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstOxygenSat: First([USCore.PulseOximetryProfile: code in "Oxygen Saturation by Pulse Oximetry"] O2Saturation
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where O2Saturation.effective.earliest() during EncounterInpatient.hospitalization()
          and O2Saturation.status in { 'final', 'amended', 'corrected' }
          and O2Saturation.value is not null
        sort by effective.earliest()
    )
    where FirstOxygenSat is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstOxygenSatResult: FirstOxygenSat.value as Quantity,
      Timing: FirstOxygenSat.effective.earliest ( )
    }

define "SDE Encounter With First Respiratory Rate":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstRespRate: First([USCore.RespiratoryRateProfile] Respirations
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where Respirations.effective.earliest() during EncounterInpatient.hospitalization()
          and Respirations.status in { 'final', 'amended', 'corrected' }
          and Respirations.value is not null
        sort by effective.earliest()
    )
    where FirstRespRate is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstRespRateResult: FirstRespRate.value as Quantity,
      Timing: FirstRespRate.effective.earliest ( )
    }

define "SDE Encounter With First Systolic Blood Pressure":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstSystolicBP: First([USCore.BloodPressureProfile] BP
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where BP.effective.earliest() during EncounterInpatient.hospitalization()
          and BP.status in { 'final', 'amended', 'corrected' }
          and BP.component.value is not null
        sort by effective.earliest()
    )
    where FirstSystolicBP is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstSBPResult: FirstSystolicBP.component C
        where C.code ~ "Systolic blood pressure"
        return C.value as Quantity,
      Timing: FirstSystolicBP.effective.earliest ( )
    }

define "SDE Encounter With First Resulted Bicarbonate Lab Test":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstResultedBicarbonateLab: First([USQualityCore.LaboratoryResultObservation: "Bicarbonate Lab Test"] BicarbonateLab
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where Coalesce(BicarbonateLab.issued, BicarbonateLab.effective.earliest()) during EncounterInpatient.hospitalization()
          and BicarbonateLab.status in { 'final', 'amended', 'corrected' }
          and BicarbonateLab.value is not null
        sort by Coalesce(issued, effective.earliest())
    )
    where FirstResultedBicarbonateLab is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstBicarbonateResult: FirstResultedBicarbonateLab.value as Quantity,
      TimingIssued: FirstResultedBicarbonateLab.issued,
      TimingEffective: FirstResultedBicarbonateLab.effective.earliest ( )
    }

define "SDE Encounter With First Resulted Creatinine Lab Test":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstResultedCreatinineLab: First([USQualityCore.LaboratoryResultObservation: "Creatinine Lab Test"] CreatinineLab
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where Coalesce(CreatinineLab.issued, CreatinineLab.effective.earliest()) during EncounterInpatient.hospitalization()
          and CreatinineLab.status in { 'final', 'amended', 'corrected' }
          and CreatinineLab.value is not null
        sort by Coalesce(issued, effective.earliest())
    )
    where FirstResultedCreatinineLab is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstCreatinineResult: FirstResultedCreatinineLab.value as Quantity,
      TimingIssued: FirstResultedCreatinineLab.issued,
      TimingEffective: FirstResultedCreatinineLab.effective.earliest ( )
    }

define "SDE Encounter With First Glucose Lab Test":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstResultedGlucoseLab: First([USQualityCore.LaboratoryResultObservation: "Glucose Lab Test"] GlucoseLab
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where Coalesce(GlucoseLab.issued, GlucoseLab.effective.earliest()) during EncounterInpatient.hospitalization()
          and GlucoseLab.status in { 'final', 'amended', 'corrected' }
          and GlucoseLab.value is not null
        sort by Coalesce(issued, effective.earliest())
    )
    where FirstResultedGlucoseLab is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstGlucoseResult: FirstResultedGlucoseLab.value as Quantity,
      TimingIssued: FirstResultedGlucoseLab.issued,
      TimingEffective: FirstResultedGlucoseLab.effective.earliest ( )
    }

define "SDE Encounter With First Resulted Hematocrit Lab Test":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstResultedHematocritLab: First([USQualityCore.LaboratoryResultObservation: "Hematocrit Lab Test"] HematocritLab
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where Coalesce(HematocritLab.issued, HematocritLab.effective.earliest()) during EncounterInpatient.hospitalization()
          and HematocritLab.status in { 'final', 'amended', 'corrected' }
          and HematocritLab.value is not null
        sort by Coalesce(issued, effective.earliest())
    )
    where FirstResultedHematocritLab is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstHematocritResult: FirstResultedHematocritLab.value as Quantity,
      TimingIssued: FirstResultedHematocritLab.issued,
      TimingEffective: FirstResultedHematocritLab.effective.earliest ( )
    }

define "SDE Encounter With First Potassium Lab Test":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstPotassiumLab: First([USQualityCore.LaboratoryResultObservation: "Potassium Lab Test"] PotassiumLab
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where Coalesce(PotassiumLab.issued, PotassiumLab.effective.earliest()) during EncounterInpatient.hospitalization()
          and PotassiumLab.status in { 'final', 'amended', 'corrected' }
          and PotassiumLab.value is not null
        sort by Coalesce(issued, effective.earliest())
    )
    where FirstPotassiumLab is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstPotassiumResult: FirstPotassiumLab.value as Quantity,
      TimingIssued: FirstPotassiumLab.issued,
      TimingEffective: FirstPotassiumLab.effective.earliest ( )
    }

define "SDE Encounter With First Resulted Sodium Lab Test":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstResultedSodiumLab: First([USQualityCore.LaboratoryResultObservation: "Sodium Lab Test"] SodiumLab
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where Coalesce(SodiumLab.issued, SodiumLab.effective.earliest()) during EncounterInpatient.hospitalization()
          and SodiumLab.status in { 'final', 'amended', 'corrected' }
          and SodiumLab.value is not null
        sort by Coalesce(issued, effective.earliest())
    )
    where FirstResultedSodiumLab is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstSodiumResult: FirstResultedSodiumLab.value as Quantity,
      TimingIssued: FirstResultedSodiumLab.issued,
      TimingEffective: FirstResultedSodiumLab.effective.earliest ( )
    }

define "SDE Encounter With First Resulted White Blood Cells Lab Test":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstResultedWhiteBloodCellLab: First([USQualityCore.LaboratoryResultObservation: "White Blood Cells Count Lab Test"] WhiteBloodCellLab
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where Coalesce(WhiteBloodCellLab.issued, WhiteBloodCellLab.effective.earliest()) during EncounterInpatient.hospitalization()
          and WhiteBloodCellLab.status in { 'final', 'amended', 'corrected' }
          and WhiteBloodCellLab.value is not null
        sort by Coalesce(issued, effective.earliest())
    )
    where FirstResultedWhiteBloodCellLab is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstWhiteBloodCellResult: FirstResultedWhiteBloodCellLab.value as Quantity,
      TimingIssued: FirstResultedWhiteBloodCellLab.issued,
      TimingEffective: FirstResultedWhiteBloodCellLab.effective.earliest ( )
    }

define "SDE Encounter With First Weight Recorded":
  "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient
    let FirstWeight: First([USCore.BodyWeightProfile] WeightExam
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservationAndOutpatientSurgeryService() from the deprecated CQMCommon (#21, #69)
        where WeightExam.effective.earliest() during EncounterInpatient.hospitalization()
          and WeightExam.status in { 'final', 'amended', 'corrected' }
          and WeightExam.value is not null
        sort by effective.earliest()
    )
    where FirstWeight is not null
    return {
      EncounterId: EncounterInpatient.id,
      FirstResult: FirstWeight.value as Quantity,
      Timing: FirstWeight.effective.earliest ( )
    }

define "SDE Encounter With Oxygen 1 Hour Or Less Prior To ED Admission Or During ED":
  from
    "Inpatient Encounters of Patients Aged 65 and Older" EncounterInpatient,
    "Non Invasive Oxygen Therapy Order" OxygenTherapyOrder
    where Coalesce(OxygenTherapyOrder.authoredOn, OxygenTherapyOrder.occurrence) during Interval[start of EncounterInpatient.edVisit ( ).period - 1 hour, end of EncounterInpatient.edVisit ( ).period]
    return {
      EncounterId: EncounterInpatient.id,
      OrderStatus: OxygenTherapyOrder.status,
      OrderTiming: OxygenTherapyOrder.authoredOn,
      OrderOccurrence: OxygenTherapyOrder.occurrence
    }

define "Non Invasive Oxygen Therapy Order":
  ( [USQualityCore.ServiceRequest: "Non Invasive Oxygen Therapy by Nasal Cannula or Mask"]
    union [USQualityCore.ServiceRequest: "Non Invasive Oxygen Therapy Device Codes"] ) OxygenTherapyOrder
    where OxygenTherapyOrder.status in { 'active', 'completed' }
      and OxygenTherapyOrder.intent = 'order'

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"