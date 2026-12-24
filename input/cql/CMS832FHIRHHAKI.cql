library CMS832FHIRHHAKI version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.001'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include CQMElements version '0.6.000' called CQMElements // Round 2: added in place of the deprecated CQMCommon (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "LOINC": 'http://loinc.org'

valueset "Cancer LLM ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.33'
valueset "Creatinine Mass Per Volume": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.21'
valueset "Diabetes ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.31'
valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'
valueset "Heart Failure ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.34'
valueset "High Risk Diagnosis for AKI": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.12'
valueset "High Risk Procedures for AKI": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.19'
valueset "Hospital Based Dialysis Services": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.199'
valueset "Hypertension ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.32'
valueset "Obesity ICD10CM Elixhauser": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.35'
valueset "Obstetrics and VTE Obstetrics": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.33'
valueset "Present on Admission or Clinically Undetermined": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.197'

code "Female (finding)": '248152002' from "SNOMEDCT" display 'Female'
code "Male (finding)": '248153007' from "SNOMEDCT" display 'Male'
code "Heart rate": '8867-4' from "LOINC" display 'Heart rate'
code "Respiratory rate": '9279-1' from "LOINC" display 'Respiratory rate'
code "Systolic blood pressure": '8480-6' from "LOINC" display 'Systolic blood pressure'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Encounters With Creatinine And Without Obstetrical Conditions"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Encounters With 0.3 mg dL Or More Increase In Creatinine Within First 48 Hours"
    union "Encounters With Index eGFR Less Than 60 Within First 48 Hours"
    union "Encounters With Less Than 2 Creatinine Results Within 48 Hours Of Arrival"
    union "Encounters With Kidney Dialysis Started 48 Hours Or Less After Arrival"
    union "Encounters With High Risk Diagnosis For AKI"
    union "Encounters With High Risk Procedures For AKI"

define "Numerator":
  "Encounters With 2 Times Serum Creatinine Increase"
    union "Encounters With Kidney Dialysis Started More Than 48 Hours After Arrival Without High Creatinine"

define "Numerator Exclusions":
  null

define "Qualifying Encounters":
  // Round 2: each inpatient encounter with its ED and observation encounters, from CQMElements, so that hospitalization() can be used in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"([USQualityCore.Encounter: "Encounter Inpatient"], CQMElements."Emergency Department Encounter" union CQMElements."Observation Encounter")) InpatientEncounter
    where InpatientEncounter.status = 'finished'
      and InpatientEncounter.period.start is not null
      and InpatientEncounter.period.end is not null
      and InpatientEncounter.period.start <= InpatientEncounter.period.end
      and InpatientEncounter.period.toInterval ( ) ends during day of "Measurement Period"
      and AgeInYearsAt(date from start of InpatientEncounter.period) >= 18
      and Patient.sex ( ) in { "Female (finding)".code, "Male (finding)".code }
      // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
      and duration in hours of InpatientEncounter.hospitalization() >= 48

define "Inpatient Encounters With Creatinine":
  from
    "Qualifying Encounters" Encounter48Hours,
    [USQualityCore.LaboratoryResultObservation: "Creatinine Mass Per Volume"] CreatinineTest
    // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
    let HospitalizationPeriod: Encounter48Hours.hospitalization(),
    CreatinineTime: CreatinineTest.effective.toInterval ( ),
    CreatinineResult: FHIRHelpers.ToQuantity ( CreatinineTest.value as FHIR.Quantity )
    where CreatinineTest.isResulted ( )
      and CreatinineResult.unit = 'mg/dL'
      and CreatinineResult > 0 'mg/dL'
      and CreatinineTime during Interval[start of HospitalizationPeriod + 48 hours, end of HospitalizationPeriod]
      and CreatinineTime during HospitalizationPeriod
    return Encounter48Hours

define "Encounters With Creatinine And Without Obstetrical Conditions":
  "Inpatient Encounters With Creatinine" EncounterWithCreatinine
    where not exists ( EncounterWithCreatinine.reasonCode EncounterReason
        where FHIRHelpers.ToConcept ( EncounterReason ) in "Obstetrics and VTE Obstetrics"
    )
      and not exists ( EncounterWithCreatinine.diagnosis EncounterDiagnosis
          with [USQualityCore.ConditionEncounterDiagnosis: "Obstetrics and VTE Obstetrics"] ObstetricalCondition
            such that EncounterDiagnosis.condition.references ( ObstetricalCondition )
      )

define "Qualifying Creatinine Lab Results":
  from
    "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter,
    [USQualityCore.LaboratoryResultObservation: "Creatinine Mass Per Volume"] CreatinineTest
    // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
    let HospitalizationPeriod: QualifyingEncounter.hospitalization(),
    CreatinineTime: CreatinineTest.effective.toInterval ( ),
    CreatinineQuantity: FHIRHelpers.ToQuantity ( CreatinineTest.value as FHIR.Quantity )
    where CreatinineTest.isResulted ( )
      and CreatinineQuantity.unit = 'mg/dL'
      and CreatinineQuantity > 0 'mg/dL'
      and CreatinineTime during HospitalizationPeriod
    return Tuple {
      encounterId: QualifyingEncounter.id.value,
      creatinine: CreatinineTest,
      time: start of CreatinineTime,
      result: CreatinineQuantity
    }

define function CreatinineLabTestsWithResultWithinFirst48Hours(qualifyingEncounter USQualityCore.Encounter):
  from
    [USQualityCore.LaboratoryResultObservation: "Creatinine Mass Per Volume"] CreatinineTest
    // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
    let HospitalizationPeriod: qualifyingEncounter.hospitalization(),
    CreatinineTestTime: CreatinineTest.effective.toInterval ( )
    where CreatinineTest.isResulted ( )
      and CreatinineTest.value is not null
      and CreatinineTestTime during Interval[start of HospitalizationPeriod, start of HospitalizationPeriod + 48 hours]
      and CreatinineTestTime during HospitalizationPeriod
    return CreatinineTest

define "Encounters With Less Than 2 Creatinine Results Within 48 Hours Of Arrival":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    where Count("CreatinineLabTestsWithResultWithinFirst48Hours"(QualifyingEncounter)) < 2

define "Encounters With Index eGFR Less Than 60 Within First 48 Hours":
  "Male Encounters With eGFR Less Than 60"
    union "Female Encounters With eGFR Less Than 60"

define "Female Encounters With eGFR Less Than 60":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    where QualifyingEncounter.FemaleEGFR ( ) is not null
      and QualifyingEncounter.FemaleEGFR ( ) < 60

define "Male Encounters With eGFR Less Than 60":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    where QualifyingEncounter.MaleEGFR ( ) is not null
      and QualifyingEncounter.MaleEGFR ( ) < 60

define "Encounters With 0.3 mg dL Or More Increase In Creatinine Within First 48 Hours":
  "Increase Of 0.3 Or More Using Lowest Creatinine Within 24 Hours"
    union "Increase Of 0.3 Or More Using First Creatinine Within First 48 Hours"

define "Increase Of 0.3 Or More Using Lowest Creatinine Within 24 Hours":
  from
    "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter,
    [USQualityCore.LaboratoryResultObservation: "Creatinine Mass Per Volume"] IndexCreatinineLabResult,
    [USQualityCore.LaboratoryResultObservation: "Creatinine Mass Per Volume"] SubsequentCreatinineLabResult
    let IndexCreatinineLabResultTime: IndexCreatinineLabResult.effective.toInterval ( ),
    SubsequentCreatinineLabResultTime: SubsequentCreatinineLabResult.effective.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
    HospitalizationPeriod: QualifyingEncounter.hospitalization(),
    IndexCreatinineResult: FHIRHelpers.ToQuantity ( IndexCreatinineLabResult.value as FHIR.Quantity ),
    SubsequentCreatinineResult: FHIRHelpers.ToQuantity ( SubsequentCreatinineLabResult.value as FHIR.Quantity )
    where IndexCreatinineLabResult.isResulted ( )
      and SubsequentCreatinineLabResult.isResulted ( )
      and IndexCreatinineResult.unit = 'mg/dL'
      and SubsequentCreatinineResult.unit = 'mg/dL'
      and ( SubsequentCreatinineResult - IndexCreatinineResult ) > 0.299 'mg/dL'
      and IndexCreatinineResult = QualifyingEncounter.LowestSerumCreatinineIn24Hours ( )
      and IndexCreatinineLabResultTime starts during HospitalizationPeriod
      and IndexCreatinineLabResultTime during Interval[start of HospitalizationPeriod, start of HospitalizationPeriod + 24 hours]
      and SubsequentCreatinineLabResultTime during Interval[start of HospitalizationPeriod, start of HospitalizationPeriod + 48 hours]
      and SubsequentCreatinineLabResultTime during HospitalizationPeriod
      and IndexCreatinineLabResult.id.value != SubsequentCreatinineLabResult.id.value
    return QualifyingEncounter

define "Increase Of 0.3 Or More Using First Creatinine Within First 48 Hours":
  from
    "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter,
    [USQualityCore.LaboratoryResultObservation: "Creatinine Mass Per Volume"] IndexCreatinineLabResult,
    [USQualityCore.LaboratoryResultObservation: "Creatinine Mass Per Volume"] SubsequentCreatinineLabResult
    let IndexCreatinineLabResultTime: IndexCreatinineLabResult.effective.toInterval ( ),
    SubsequentCreatinineLabResultTime: SubsequentCreatinineLabResult.effective.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
    HospitalizationPeriod: QualifyingEncounter.hospitalization(),
    IndexCreatinineResult: FHIRHelpers.ToQuantity ( IndexCreatinineLabResult.value as FHIR.Quantity ),
    SubsequentCreatinineResult: FHIRHelpers.ToQuantity ( SubsequentCreatinineLabResult.value as FHIR.Quantity )
    where IndexCreatinineLabResult.isResulted ( )
      and SubsequentCreatinineLabResult.isResulted ( )
      and IndexCreatinineResult.unit = 'mg/dL'
      and SubsequentCreatinineResult.unit = 'mg/dL'
      and ( SubsequentCreatinineResult - IndexCreatinineResult ) > 0.299 'mg/dL'
      and IndexCreatinineResult = QualifyingEncounter.EarliestSerumCreatinineResult ( )
      and QualifyingEncounter.LowestSerumCreatinineIn24Hours ( ) is null
      and IndexCreatinineLabResultTime during Interval[start of HospitalizationPeriod, start of HospitalizationPeriod + 48 hours]
      and SubsequentCreatinineLabResultTime during Interval[start of HospitalizationPeriod, start of HospitalizationPeriod + 48 hours]
      and SubsequentCreatinineLabResultTime during HospitalizationPeriod
      and IndexCreatinineLabResult.id.value != SubsequentCreatinineLabResult.id.value
    return QualifyingEncounter

define "Encounters With Kidney Dialysis Started 48 Hours Or Less After Arrival":
  from
    [USQualityCore.Procedure: "Hospital Based Dialysis Services"] DialysisProcedure,
    "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
    let HospitalizationPeriod: QualifyingEncounter.hospitalization(),
    DialysisTime: DialysisProcedure.performed.toInterval ( )
    where DialysisProcedure.status = 'completed'
      and DialysisTime starts during Interval[start of HospitalizationPeriod, start of HospitalizationPeriod + 48 hours]
      and DialysisTime starts during HospitalizationPeriod
    return QualifyingEncounter

define "Encounters With Kidney Dialysis Started 48 Hours Or Less After Arrival Without High Creatinine":
  "Encounters With Kidney Dialysis Started 48 Hours Or Less After Arrival" EncounterWithDialysis48Hours
    where not exists ( "Encounters With 2 Times Serum Creatinine Increase" EncounterWithHighCreatinine
        where EncounterWithHighCreatinine.period includes EncounterWithDialysis48Hours.period
    )

define "Encounters With 1.5 Times Serum Creatinine Increase":
  from
    "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter,
    [USQualityCore.LaboratoryResultObservation: "Creatinine Mass Per Volume"] HighCreatinineTest
    let HighCreatinineTime: HighCreatinineTest.effective.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
    HospitalizationPeriod: QualifyingEncounter.hospitalization(),
    HighCreatinineResult: FHIRHelpers.ToQuantity ( HighCreatinineTest.value as FHIR.Quantity ),
    LowestPriorResult: QualifyingEncounter.LowestSerumCreatinineWithin7DaysPrior ( HighCreatinineTest )
    where HighCreatinineTest.isResulted ( )
      and HighCreatinineResult.unit = 'mg/dL'
      and LowestPriorResult is not null
      and HighCreatinineResult >= LowestPriorResult * 1.5
      and HighCreatinineResult > "Serum Creatinine Normal"
      and HighCreatinineTime during Interval[start of HospitalizationPeriod + 48 hours, start of HospitalizationPeriod + 30 days]
      and HighCreatinineTime during HospitalizationPeriod
    return QualifyingEncounter

define "Encounters With 2 Times Serum Creatinine Increase":
  from
    "Encounters With 1.5 Times Serum Creatinine Increase" EncounterWithHighCreatinine,
    [USQualityCore.LaboratoryResultObservation: "Creatinine Mass Per Volume"] HighCreatinineTest
    let HighCreatinineTime: HighCreatinineTest.effective.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
    HospitalizationPeriod: EncounterWithHighCreatinine.hospitalization(),
    HighCreatinineResult: FHIRHelpers.ToQuantity ( HighCreatinineTest.value as FHIR.Quantity ),
    LowestPriorResult: EncounterWithHighCreatinine.LowestSerumCreatinineWithin7DaysPrior ( HighCreatinineTest )
    where HighCreatinineTest.isResulted ( )
      and HighCreatinineResult.unit = 'mg/dL'
      and LowestPriorResult is not null
      and HighCreatinineResult >= LowestPriorResult * 2.0
      and HighCreatinineResult > "Serum Creatinine Normal"
      and HighCreatinineTime during Interval[start of HospitalizationPeriod + 48 hours, start of HospitalizationPeriod + 30 days]
      and HighCreatinineTime during HospitalizationPeriod
    return EncounterWithHighCreatinine

define "Encounters With High Risk Diagnosis For AKI":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    where exists ( QualifyingEncounter.diagnosis EncounterDiagnosis
        with [USQualityCore.ConditionEncounterDiagnosis: "High Risk Diagnosis for AKI"] HighRiskCondition
          such that EncounterDiagnosis.condition.references ( HighRiskCondition )
        where EncounterDiagnosis.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Encounters With High Risk Procedures For AKI":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    with [USQualityCore.Procedure: "High Risk Procedures for AKI"] HighRiskProcedure
      such that HighRiskProcedure.status = 'completed'
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
        and HighRiskProcedure.performed.toInterval ( ) starts during QualifyingEncounter.hospitalization()

define "Encounters With Kidney Dialysis Started More Than 48 Hours After Arrival":
  from
    [USQualityCore.Procedure: "Hospital Based Dialysis Services"] DialysisProcedure,
    "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
    let HospitalizationPeriod: QualifyingEncounter.hospitalization(),
    DialysisTime: DialysisProcedure.performed.toInterval ( )
    where DialysisProcedure.status = 'completed'
      and DialysisTime starts during Interval ( start of HospitalizationPeriod + 48 hours, end of HospitalizationPeriod )
      and DialysisTime starts during HospitalizationPeriod
    return QualifyingEncounter

define "Encounters With Kidney Dialysis Started More Than 48 Hours After Arrival Without High Creatinine":
  "Encounters With Kidney Dialysis Started More Than 48 Hours After Arrival" DialysisEncounter
    where not exists ( "Encounters With 2 Times Serum Creatinine Increase" HighCreatinineEncounter
        where HighCreatinineEncounter.period includes DialysisEncounter.period
    )

define "Serum Creatinine Normal":
  if Patient.sex ( ) = "Female (finding)".code then 1.02 'mg/dL' 
    else 1.18 'mg/dL'

define "Qualifying Creatinine Lab Result By Time":
  from
    "Inpatient Encounters With Creatinine" QualifyingEncounter,
    [USQualityCore.LaboratoryResultObservation: "Creatinine Mass Per Volume"] CreatinineTest
    // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
    let HospitalizationPeriod: QualifyingEncounter.hospitalization(),
    CreatinineTime: CreatinineTest.effective.toInterval ( ),
    CreatinineResult: FHIRHelpers.ToQuantity ( CreatinineTest.value as FHIR.Quantity )
    where CreatinineTest.isResulted ( )
      and CreatinineResult.unit = 'mg/dL'
      and CreatinineResult > 0 'mg/dL'
      and CreatinineTime during HospitalizationPeriod
    return Tuple {
      encounterId: QualifyingEncounter.id.value,
      hospitalizationPeriod: HospitalizationPeriod,
      creatinineObservationId: CreatinineTest.id.value,
      creatinine: CreatinineResult,
      creatinineTime: start of CreatinineTime
    }
    sort by creatinineTime

define fluent function LowestSerumCreatinineIn24Hours(QualifyingEncounter USQualityCore.Encounter):
  Min("Qualifying Creatinine Lab Result By Time" LabResult
      where LabResult.encounterId = QualifyingEncounter.id.value
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
        and LabResult.creatinineTime during Interval[start of QualifyingEncounter.hospitalization(), start of QualifyingEncounter.hospitalization() + 24 hours]
      return LabResult.creatinine
  )

define fluent function EarliestSerumCreatinineTimeIn48Hours(QualifyingEncounter USQualityCore.Encounter):
  Min("Qualifying Creatinine Lab Result By Time" LabResult
      where LabResult.encounterId = QualifyingEncounter.id.value
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
        and LabResult.creatinineTime during Interval[start of QualifyingEncounter.hospitalization(), start of QualifyingEncounter.hospitalization() + 48 hours]
      return LabResult.creatinineTime
  )

define fluent function EarliestSerumCreatinineResult(QualifyingEncounter USQualityCore.Encounter):
  singleton from ( "Qualifying Creatinine Lab Result By Time" LabResult
      where LabResult.encounterId = QualifyingEncounter.id.value
        and LabResult.creatinineTime = QualifyingEncounter.EarliestSerumCreatinineTimeIn48Hours ( )
      return LabResult.creatinine
  )

define fluent function LowestSerumCreatinineWithin7DaysPrior(QualifyingEncounter USQualityCore.Encounter, CreatinineTest USQualityCore.LaboratoryResultObservation):
  Min([USQualityCore.LaboratoryResultObservation: "Creatinine Mass Per Volume"] PriorCreatinine
      let PriorCreatinineTime: PriorCreatinine.effective.toInterval(),
      PriorCreatinineResult: FHIRHelpers.ToQuantity(PriorCreatinine.value as FHIR.Quantity)
      where PriorCreatinine.isResulted()
        and PriorCreatinineResult.unit = 'mg/dL'
        and PriorCreatinineResult.value > 0
        and PriorCreatinineTime 7 days or less before start of CreatinineTest.effective.toInterval()
      return PriorCreatinineResult
  )

define fluent function HighestSerumCreatinineResult(QualifyingEncounter USQualityCore.Encounter):
  Max("Qualifying Creatinine Lab Result By Time" LabResult
      where LabResult.encounterId = QualifyingEncounter.id.value
      return LabResult.creatinine
  )

define fluent function FirstSerumCreatinineIn48Hours(QualifyingEncounter USQualityCore.Encounter):
  QualifyingEncounter.EarliestSerumCreatinineResult ( )

define fluent function FemaleEGFR(QualifyingEncounter USQualityCore.Encounter):
  // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
  if Patient.sex ( ) = "Female (finding)".code then ( 142 * Min({ QualifyingEncounter.IndexCreatinine().value / 0.7, 1 }) ^ ( - 0.241 ) * Max({ QualifyingEncounter.IndexCreatinine().value / 0.7, 1 }) ^ ( - 1.200 ) * 0.9938 ^ AgeInYearsAt(date from start of QualifyingEncounter.hospitalization()) * 1.012 ) 
    else null as Decimal

define fluent function MaleEGFR(QualifyingEncounter USQualityCore.Encounter):
  // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
  if Patient.sex ( ) = "Male (finding)".code then ( 142 * Min({ QualifyingEncounter.IndexCreatinine().value / 0.9, 1 }) ^ ( - 0.302 ) * Max({ QualifyingEncounter.IndexCreatinine().value / 0.9, 1 }) ^ ( - 1.200 ) * 0.9938 ^ AgeInYearsAt(date from start of QualifyingEncounter.hospitalization()) ) 
    else null as Decimal

define fluent function IndexCreatinine(QualifyingEncounter USQualityCore.Encounter):
  Coalesce(QualifyingEncounter.LowestSerumCreatinineIn24Hours(), QualifyingEncounter.FirstSerumCreatinineIn48Hours())

define "Risk Variable Estimated Glomerular Filtration Rate For Females":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id.value,
      eGFR: QualifyingEncounter.FemaleEGFR ( )
    }

define "Risk Variable Estimated Glomerular Filtration Rate For Males":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id.value,
      eGFR: QualifyingEncounter.MaleEGFR ( )
    }

define function ResolveConditionForEncounterDiagnosis(qualifyingEncounter USQualityCore.Encounter, diagnosisReference FHIR.Reference):
  if diagnosisReference.reference.value is null then null as FHIR.Condition 
    else if StartsWith(diagnosisReference.reference.value, '#') then singleton from ( qualifyingEncounter.contained ContainedResource
      where ContainedResource is FHIR.Condition
        and ( '#' & ContainedResource.id.value ) = diagnosisReference.reference.value
      return all ( ContainedResource as FHIR.Condition )
  ) 
    else singleton from ( [FHIR.Condition] DiagnosisCondition
      where diagnosisReference.reference.value = ( 'Condition/' & DiagnosisCondition.id.value )
        or EndsWith(diagnosisReference.reference.value, '/Condition/' & DiagnosisCondition.id.value)
      return all DiagnosisCondition
  )

define "Encounter Diagnosis Rows With POA":
  flatten ( "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
      return QualifyingEncounter.diagnosis DiagnosisEntry
        let DiagnosisCondition: ResolveConditionForEncounterDiagnosis(QualifyingEncounter, DiagnosisEntry.condition)
        where DiagnosisCondition is not null
        return Tuple {
          encounterId: QualifyingEncounter.id.value,
          diagnosis: FHIRHelpers.ToConcept ( DiagnosisCondition.code ),
          POA: FHIRHelpers.ToConcept ( DiagnosisEntry.presentOnAdmission ( ) )
        }
  )

define "Risk Variable All Encounter Diagnoses With POA Indication":
  "Encounter Diagnosis Rows With POA"

define "Risk Variable Cancer LLM":
  "Encounter Diagnosis Rows With POA" DiagnosisRow
    where DiagnosisRow.diagnosis in "Cancer LLM ICD10CM Elixhauser"

define "Risk Variable Diabetes":
  "Encounter Diagnosis Rows With POA" DiagnosisRow
    where DiagnosisRow.diagnosis in "Diabetes ICD10CM Elixhauser"

define "Risk Variable Heart Failure":
  "Encounter Diagnosis Rows With POA" DiagnosisRow
    where DiagnosisRow.diagnosis in "Heart Failure ICD10CM Elixhauser"

define "Risk Variable Hypertension":
  "Encounter Diagnosis Rows With POA" DiagnosisRow
    where DiagnosisRow.diagnosis in "Hypertension ICD10CM Elixhauser"

define "Risk Variable Obesity":
  "Encounter Diagnosis Rows With POA" DiagnosisRow
    where DiagnosisRow.diagnosis in "Obesity ICD10CM Elixhauser"

define "Risk Variable Encounter Length Of Stay":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    return Tuple {
      // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
      encounterLOS: difference in days between start of QualifyingEncounter.hospitalization() and end of QualifyingEncounter.hospitalization(),
      encounterId: QualifyingEncounter.id.value,
      encounterPeriod: QualifyingEncounter.period
    }

define "Risk Variable First Heart Rate In Encounter":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id.value,
      firstHeartRate: QualifyingEncounter.FirstHeartRate ( )
    }

define "Risk Variable First Respiratory Rate In Encounter":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id.value,
      firstRespiratoryRate: QualifyingEncounter.FirstRespiratoryRate ( )
    }

define "Risk Variable First Systolic Blood Pressure In Encounter":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id.value,
      firstSystolicBP: QualifyingEncounter.FirstSystolicBloodPressure ( )
    }

define "Risk Variable First Temperature In Encounter":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id.value,
      firstTemperature: QualifyingEncounter.FirstBodyTemperature ( )
    }

define "Risk Variable Sex":
  from
    "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter,
    "SDE Sex" Sex
    return Tuple {
      encounterId: QualifyingEncounter.id.value,
      S: Sex.code
    }

define "Risk Variable Age":
  "Encounters With Creatinine And Without Obstetrical Conditions" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id.value,
      // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
      age: AgeInYearsAt(date from start of QualifyingEncounter.hospitalization())
    }

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define fluent function "FirstBodyTemperature"(QualifyingEncounter USQualityCore.Encounter):
  First(["USCore.BodyTemperatureProfile"] FirstTemperature
      // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
      where FirstTemperature.effective.earliest() during QualifyingEncounter.hospitalization()
        and FirstTemperature.value is not null
      sort by effective.earliest()
  ).value as FHIR.Quantity

define fluent function "FirstHeartRate"(QualifyingEncounter USQualityCore.Encounter):
  First(["USCore.HeartRateProfile"] FirstHeartBeats
      // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
      where FirstHeartBeats.effective.earliest() during QualifyingEncounter.hospitalization()
        and FirstHeartBeats.value is not null
      sort by effective.earliest()
  ).value as FHIR.Quantity

define fluent function "FirstRespiratoryRate"(QualifyingEncounter USQualityCore.Encounter):
  First(["USCore.RespiratoryRateProfile"] FirstRespiration
      // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
      where FirstRespiration.effective.earliest() during QualifyingEncounter.hospitalization()
        and FirstRespiration.value is not null
      sort by effective.earliest()
  ).value as FHIR.Quantity

define "Qualifying Blood Pressure Reading":
  ["USCore.BloodPressureProfile"] BloodPressure

define fluent function "FirstSystolicBloodPressure"(QualifyingEncounter USQualityCore.Encounter):
  First("Qualifying Blood Pressure Reading" SBPReading
      // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
      where SBPReading.effective.earliest() during QualifyingEncounter.hospitalization()
      return singleton from(SBPReading.component SBPComponent
          where SBPComponent.code ~ "Systolic blood pressure"
          return SBPComponent.value as FHIR.Quantity
      )
  )