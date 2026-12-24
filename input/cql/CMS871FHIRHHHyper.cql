library CMS871FHIRHHHyper version '1.1.000-proposed'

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
include MedicationCommon version '0.3.000' called MedicationCommon // Round 2: was version '0.2.000' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "RXNORM": 'http://www.nlm.nih.gov/research/umls/rxnorm'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "Comfort Measures": 'http://cts.nlm.nih.gov/fhir/ValueSet/1.3.6.1.4.1.33895.1.3.0.45'
valueset "Diabetes": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.103.12.1001'
valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'
valueset "Glucose Lab Test Mass Per Volume": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.34'
valueset "Hypoglycemics Treatment Medications": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1196.394'
valueset "Intravenous route": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.222'
valueset "Methylprednisolone": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.25'
valueset "Present on Admission or Clinically Undetermined": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.197'
valueset "Solid Organ Transplant Diagnosis Codes": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.23'
valueset "Solid Organ Transplant Procedures": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.16'

code "0.005 ML dexAMETHasone 103.4 MG/ML Injection": '2045404' from "RXNORM" display '0.005 ML dexAMETHasone 103.4 MG/ML Injection'
code "Discharge to healthcare facility for hospice care (procedure)": '428371000124100' from "SNOMEDCT" display 'Discharge to healthcare facility for hospice care (procedure)'
code "Discharge to home for hospice care (procedure)": '428361000124107' from "SNOMEDCT" display 'Discharge to home for hospice care (procedure)'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Encounter With Existing Diabetes Diagnosis"
    union "Encounter With Hypoglycemic Medication"
    union "Encounter With Elevated Glucose Greater Than Or Equal To 200"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Encounter With Early Glucose Greater Than 600 Or With Comfort Or Hospice Care"

define "Numerator":
  "Encounter With Hyperglycemic Events"

define "Numerator Exclusions":
  "Encounter With Early Glucose Greater Than 600 Or With Comfort Or Hospice Care"

define "Measurement Population":
  "Denominator"

define "Qualifying Encounter":
  // Round 2: each inpatient encounter with its ED and observation encounters, from CQMElements, so that hospitalization() can be used in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"([USQualityCore.Encounter: "Encounter Inpatient"], CQMElements."Emergency Department Encounter" union CQMElements."Observation Encounter")) InpatientEncounter
    where InpatientEncounter.status.value = 'finished'
      and InpatientEncounter.period.start.value is not null
      and InpatientEncounter.period.end.value is not null
      and InpatientEncounter.period.start.value <= InpatientEncounter.period.end.value
      and InpatientEncounter.period.end.value during day of "Measurement Period"
      and CalculateAgeInYearsAt(FHIRHelpers.ToDate(Patient.birthDate), date from InpatientEncounter.period.start.value) >= 18

define "Encounter With Hospitalization Period":
  "Qualifying Encounter" InpatientEncounter
    // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
    let HospitalPeriod: InpatientEncounter.hospitalization ( )
    where HospitalPeriod.hasStart ( )
      and HospitalPeriod.hasEnd ( )
      and start of HospitalPeriod <= end of HospitalPeriod
    return Tuple {
      encounter: InpatientEncounter,
      hospitalizationPeriod: HospitalPeriod
    }

define "Initial Population With Hospitalization Period":
  "Encounter With Hospitalization Period" Hospitalization
    with "Initial Population" InpatientEncounter
      such that Hospitalization.encounter.id.value = InpatientEncounter.id.value

define "Resulted Glucose Observations":
  [USQualityCore.LaboratoryResultObservation: "Glucose Lab Test Mass Per Volume"] GlucoseTest
    where GlucoseTest.isResulted ( )

define "Encounter With Elevated Glucose Greater Than Or Equal To 200":
  "Encounter With Hospitalization Period" Hospitalization
    with "Resulted Glucose Observations" GlucoseTest
      such that GlucoseTest.glucoseObservationTime ( ) during Hospitalization.hospitalizationPeriod
        and GlucoseTest.glucoseResult ( ).unit = 'mg/dL'
        and GlucoseTest.glucoseResult ( ) >= 200 'mg/dL'
    return Hospitalization.encounter

define "Encounter With Existing Diabetes Diagnosis":
  "Encounter With Hospitalization Period" Hospitalization
    where ( exists ( [USQualityCore.ConditionEncounterDiagnosis: "Diabetes"] DiabetesEncounter
          let OnsetPeriod: DiabetesEncounter.onset.toInterval ( )
          where DiabetesEncounter.isVerified ( )
            and ( DiabetesEncounter.encounter.references ( Hospitalization.encounter )
                or exists ( Hospitalization.encounter.diagnosis EncounterDiagnosis
                    where EncounterDiagnosis.condition.references ( DiabetesEncounter )
                )
                or Hospitalization.encounter.reasonReference.references ( DiabetesEncounter )
                or exists ( Hospitalization.encounter.reasonCode EncounterReason
                    where FHIRHelpers.ToConcept ( EncounterReason ) in "Diabetes"
                )
            )
            and OnsetPeriod.hasStart ( )
            and OnsetPeriod starts before end of Hospitalization.hospitalizationPeriod
      )
        or exists ( [USQualityCore.ConditionProblemsHealthConcerns: "Diabetes"] DiabetesProblem
            let OnsetPeriod: DiabetesProblem.onset.toInterval ( )
            where DiabetesProblem.isVerified ( )
              and OnsetPeriod.hasStart ( )
              and OnsetPeriod starts before end of Hospitalization.hospitalizationPeriod
        )
    )
    return Hospitalization.encounter

define "Administered Medications":
  [USQualityCore.MedicationAdministration] Administration
    where Administration.isCompleted ( )
      or Administration.isInProgress ( )

define "Hypoglycemic Medication Administrations":
  "Administered Medications" HypoglycemicAdministration
    where FHIRHelpers.ToConcept ( "GetMedicationCodeForAdministration"(HypoglycemicAdministration) ) in "Hypoglycemics Treatment Medications"

define "Encounter With Hypoglycemic Medication":
  "Encounter With Hospitalization Period" Hospitalization
    with "Hypoglycemic Medication Administrations" HypoglycemicAdministration
      such that HypoglycemicAdministration.effective.toInterval ( ) starts during Hospitalization.hospitalizationPeriod
    return Hospitalization.encounter

define "Days In Hospitalization":
  "Encounter With Hospitalization Period" Hospitalization
    let RelevantPeriod: Hospitalization.hospitalizationPeriod.hospitalDaysMax10 ( )
    with "Measurement Population" InpatientEncounter
      such that Hospitalization.encounter.id.value = InpatientEncounter.id.value
    return Tuple {
      encounter: Hospitalization.encounter,
      hospitalizationPeriod: Hospitalization.hospitalizationPeriod,
      relevantPeriod: RelevantPeriod,
      // Avoid calling toDayNumbers() with an upper bound of zero.
      
      relevantDays: if duration in hours of RelevantPeriod >= 24 then RelevantPeriod.safeDaysInPeriod ( ) 
        else List < Tuple {
        dayIndex Integer,
        dayPeriod Interval<DateTime>
      } > { }
    }

define "Days With Glucose Results":
  "Days In Hospitalization" InpatientHospitalDays
    return Tuple {
      encounter: InpatientHospitalDays.encounter,
      relevantPeriod: InpatientHospitalDays.relevantPeriod,
      relevantDays: ( InpatientHospitalDays.relevantDays EncounterDay
          let DayGlucoseTests: ( "Resulted Glucose Observations" GlucoseTest
              where GlucoseTest.glucoseObservationTime ( ) during EncounterDay.dayPeriod
          )
          return Tuple {
            dayNumber: EncounterDay.dayIndex,
            dayPeriod: EncounterDay.dayPeriod,
            hasSevereResult: exists ( DayGlucoseTests GlucoseTest
                let GlucoseResult: GlucoseTest.glucoseResult ( )
                where GlucoseResult.unit = 'mg/dL'
                  and GlucoseResult > 300 'mg/dL'
            ),
            hasElevatedResult: exists ( DayGlucoseTests GlucoseTest
                let GlucoseResult: GlucoseTest.glucoseResult ( )
                where GlucoseResult.unit = 'mg/dL'
                  and GlucoseResult >= 200 'mg/dL'
            ),
            // Preserve "any non-null result", not "any numeric mg/dL result".
            
            hasNoGlucoseTest: not exists ( DayGlucoseTests GlucoseTest
                where GlucoseTest.value is not null
            )
          }
      )
    }

define "Days With Hyperglycemic Events":
  "Days With Glucose Results" EncounterWithResultDays
    let EligibleEventDays: ( EncounterWithResultDays.relevantDays EncounterDay
        where EncounterDay.dayNumber > 1
        return Tuple {
          dayIndex: EncounterDay.dayNumber,
          dayPeriod: EncounterDay.dayPeriod,
          hasHyperglycemicEvent: EncounterDay.hasSevereResult
            or ( EncounterDay.dayNumber > 2
                and EncounterDay.hasNoGlucoseTest
                and exists ( EncounterWithResultDays.relevantDays PreviousDay
                    where PreviousDay.dayNumber = EncounterDay.dayNumber - 1
                      and PreviousDay.hasElevatedResult
                )
                and exists ( EncounterWithResultDays.relevantDays TwoDaysPrevious
                    where TwoDaysPrevious.dayNumber = EncounterDay.dayNumber - 2
                      and TwoDaysPrevious.hasElevatedResult
                )
            )
        }
    )
    return Tuple {
      encounter: EncounterWithResultDays.encounter,
      relevantPeriod: EncounterWithResultDays.relevantPeriod,
      eligibleEventDays: EligibleEventDays
    }

define "Encounter With Hyperglycemic Events":
  "Days With Hyperglycemic Events" HyperglycemicEventDays
    where exists ( HyperglycemicEventDays.eligibleEventDays EligibleEventDay
        where EligibleEventDay.hasHyperglycemicEvent
    )
    return HyperglycemicEventDays.encounter

define "Comfort Measures Care":
  ( [USQualityCore.Procedure: "Comfort Measures"] ComfortProcedure
      where ComfortProcedure.status.value = 'completed'
  )
    union ( [USQualityCore.ServiceRequest: "Comfort Measures"] ComfortRequest
        where ComfortRequest.status.value in { 'active', 'completed' }
          and ComfortRequest.intent.value in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }
          and ComfortRequest.doNotPerform.value is not true
    )

define "Encounter With Comfort Measures During Hospitalization":
  "Initial Population With Hospitalization Period" Hospitalization
    with "Comfort Measures Care" ComfortCare
      such that ( case
          when ComfortCare is USQualityCore.Procedure then ( ComfortCare as USQualityCore.Procedure ).performed.toInterval ( )
          when ComfortCare is USQualityCore.ServiceRequest then ( ComfortCare as USQualityCore.ServiceRequest ).authoredOn.toInterval ( ) 
          else null as Interval<DateTime>end
      ) starts during Hospitalization.hospitalizationPeriod
    return Hospitalization.encounter

define "Encounter With Discharge For Hospice Care":
  "Initial Population" InpatientEncounter
    let DischargeDisposition: FHIRHelpers.ToConcept ( InpatientEncounter.hospitalization.dischargeDisposition )
    where DischargeDisposition ~ "Discharge to home for hospice care (procedure)"
      or DischargeDisposition ~ "Discharge to healthcare facility for hospice care (procedure)"

define "Encounter With Glucose Greater Than 600 Within 1 Hour Prior To And 6 Hours After Encounter Start":
  "Initial Population With Hospitalization Period" Hospitalization
    with "Resulted Glucose Observations" GlucoseTest
      such that GlucoseTest.glucoseResult ( ).unit = 'mg/dL'
        and GlucoseTest.glucoseResult ( ) > 600 'mg/dL'
        and GlucoseTest.glucoseObservationTime ( ) during Interval[start of Hospitalization.hospitalizationPeriod - 1 hour, start of Hospitalization.hospitalizationPeriod + 6 hours]
        and GlucoseTest.glucoseObservationTime ( ) before Hospitalization.encounter.period.end.value
    return Hospitalization.encounter

define "Encounter With Early Glucose Greater Than 600 Or With Comfort Or Hospice Care":
  "Encounter With Glucose Greater Than 600 Within 1 Hour Prior To And 6 Hours After Encounter Start"
    union "Encounter With Comfort Measures During Hospitalization"
    union "Encounter With Discharge For Hospice Care"

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define "SDE All Encounter Diagnoses With POA Indication":
  flatten ( "Initial Population" InpatientEncounter
      return "GetEncounterDiagnosisRows"(InpatientEncounter)
  )

define "SDE SOT Recipient":
  ( "Initial Population With Hospitalization Period" Hospitalization
      with [USQualityCore.Procedure: "Solid Organ Transplant Procedures"] TransplantProcedure
        such that TransplantProcedure.status.value = 'completed'
          and TransplantProcedure.performed.toInterval ( ) overlaps Interval[start of Hospitalization.hospitalizationPeriod - 1 year, end of Hospitalization.hospitalizationPeriod]
      return Hospitalization.encounter
  )
    union ( "Initial Population" InpatientEncounter
        where exists ( ( "GetEncounterDiagnosisRows"(InpatientEncounter) ) TransplantDiagnosis
            where TransplantDiagnosis.diagnosis in "Solid Organ Transplant Diagnosis Codes"
              and TransplantDiagnosis.POA in "Present on Admission or Clinically Undetermined"
        )
    )

define "Pulse Methylprednisolone Administrations":
  "Administered Medications" MethylprednisoloneAdministration
    let MedicationCode: FHIRHelpers.ToConcept ( "GetMedicationCodeForAdministration"(MethylprednisoloneAdministration) ),
    AdministeredDose: MethylprednisoloneAdministration.administrationDose ( )
    where MedicationCode in "Methylprednisolone"
      and AdministeredDose.unit = 'mg'
      and AdministeredDose between 500 'mg' and 1000 'mg'
      and FHIRHelpers.ToConcept ( MethylprednisoloneAdministration.dosage.route ) in "Intravenous route"

define "Pulse Dexamethasone Administrations":
  "Administered Medications" DexamethasoneAdministration
    let MedicationCode: FHIRHelpers.ToConcept ( "GetMedicationCodeForAdministration"(DexamethasoneAdministration) ),
    AdministeredDose: DexamethasoneAdministration.administrationDose ( )
    where MedicationCode ~ "0.005 ML dexAMETHasone 103.4 MG/ML Injection"
      and AdministeredDose.unit = 'mg'
      and AdministeredDose between 50 'mg' and 200 'mg'
      and FHIRHelpers.ToConcept ( DexamethasoneAdministration.dosage.route ) in "Intravenous route"

define "SDE Pulse Glucocorticoid Therapy Recipient":
  ( "Initial Population With Hospitalization Period" Hospitalization
      with "Pulse Methylprednisolone Administrations" MethylprednisoloneAdministration
        such that MethylprednisoloneAdministration.effective.toInterval ( ) during Hospitalization.hospitalizationPeriod
      return Hospitalization.encounter
  )
    union ( "Initial Population With Hospitalization Period" Hospitalization
        with "Pulse Dexamethasone Administrations" DexamethasoneAdministration
          such that DexamethasoneAdministration.effective.toInterval ( ) during Hospitalization.hospitalizationPeriod
        return Hospitalization.encounter
    )

define function "Denominator Observations"(qualifyingEncounter USQualityCore.Encounter):
  singleton from ( "Days With Hyperglycemic Events" EncounterWithEventDays
      where EncounterWithEventDays.encounter.id.value = qualifyingEncounter.id.value
      return all if qualifyingEncounter.id.value in "Denominator Exclusions".id.value then 0 
        else Count(EncounterWithEventDays.eligibleEventDays)
  )

define fluent function safeDaysInPeriod(period Interval<DateTime>):
  ( expand { Interval[1, ( duration in days between start of period and end of period )]} ) DayNumber
    let startPeriod: start of period + ( 24 hours * ( end of DayNumber - 1 ) ),
    endPeriod: if hours between startPeriod and end of period < 24 then startPeriod 
      else start of period + ( 24 hours * end of DayNumber )
    return Tuple {
      dayIndex: end of DayNumber,
      dayPeriod: Interval[startPeriod, endPeriod )
    }

define function "Numerator Observations"(qualifyingEncounter USQualityCore.Encounter):
  singleton from ( "Days With Hyperglycemic Events" EncounterWithEventDays
      where EncounterWithEventDays.encounter.id.value = qualifyingEncounter.id.value
      return all if qualifyingEncounter.id.value in "Numerator Exclusions".id.value then 0 
        else Count(EncounterWithEventDays.eligibleEventDays EligibleEventDay
          where EligibleEventDay.hasHyperglycemicEvent
      )
  )

/*
@description: Creates 24-hour hospitalization day intervals using an integer day count.
@comment: Coerces the calculated day count to Integer before Expand so mixed Integer/Decimal
interval boundaries do not cause a runtime type mismatch in FHIRCommon toDayNumbers().
*/


define fluent function safeDaysInPeriod(period Interval<DateTime>):
  ( expand { Interval[1, ToInteger(duration in days between start of period and 
    end of period
  )]} ) DayNumber
    let startPeriod: start of period + ( 24 hours * ( end of DayNumber - 1 ) ),
    endPeriod: if hours between startPeriod and end of period < 24 then startPeriod 
      else start of period + ( 24 hours * end of DayNumber )
    return Tuple {
      dayIndex: end of DayNumber,
      dayPeriod: Interval[startPeriod, endPeriod )
    }

define fluent function hospitalDaysMax10(period Interval<DateTime>):
  if period.hasStart ( )
    and period.hasEnd ( )
    and start of period <= end of period then Interval[start of period, Min({ 
    end of period, start of period + 10 days }
  )]
    else null as Interval<DateTime>

define fluent function glucoseObservationTime(glucoseTest FHIR.Observation):
  ( glucoseTest.effective.toInterval ( ) ) EffectivePeriod
    return if EffectivePeriod.hasStart ( ) then start of EffectivePeriod 
      else if EffectivePeriod.hasEnd ( ) then end of EffectivePeriod 
      else null as DateTime

define fluent function glucoseResult(glucoseTest FHIR.Observation):
  FHIRHelpers.ToQuantity ( glucoseTest.value as FHIR.Quantity )

define fluent function administrationDose(administration USQualityCore.MedicationAdministration):
  FHIRHelpers.ToQuantity ( administration.dosage.dose as FHIR.Quantity )

define function "GetEncounterDiagnosisRows"(inpatientEncounter USQualityCore.Encounter):
  inpatientEncounter.diagnosis EncounterDiagnosis
    let DiagnosisCondition: "ResolveConditionForEncounterDiagnosis"(inpatientEncounter, EncounterDiagnosis.condition)
    return all Tuple {
      encounterId: inpatientEncounter.id.value,
      diagnosis: FHIRHelpers.ToConcept ( DiagnosisCondition.code ),
      POA: FHIRHelpers.ToConcept ( EncounterDiagnosis.presentOnAdmission ( ) )
    }

define function "MatchesResourceReference"(resourceReference FHIR.Reference, resourceType String, resourceId String):
  resourceReference.reference.value is not null
    and resourceId is not null
    and ( resourceReference.reference.value = ( resourceType & '/' & resourceId )
        or ( ( StartsWith(resourceReference.reference.value, 'http://')
              or StartsWith(resourceReference.reference.value, 'https://')
          )
            and EndsWith(resourceReference.reference.value, '/' & resourceType & '/' & resourceId)
        )
    )

define function "ResolveConditionForEncounterDiagnosis"(inpatientEncounter USQualityCore.Encounter, diagnosisReference FHIR.Reference):
  if diagnosisReference.reference.value is null then null as FHIR.Condition 
    else if StartsWith(diagnosisReference.reference.value, '#') then singleton from ( inpatientEncounter.contained ContainedResource
      where ContainedResource is FHIR.Condition
        and ( '#' & ContainedResource.id.value ) = diagnosisReference.reference.value
      return all ContainedResource as FHIR.Condition
  ) 
    else singleton from ( [FHIR.Condition] DiagnosisCondition
      where "MatchesResourceReference"(diagnosisReference, 'Condition', DiagnosisCondition.id.value)
  )

define function "GetMedicationCodeForAdministration"(administration USQualityCore.MedicationAdministration):
  case
    when administration.medication is FHIR.CodeableConcept then administration.medication as FHIR.CodeableConcept
    when administration.medication is FHIR.Reference then "ResolveReferencedMedicationCode"(administration, administration.medication as FHIR.Reference) 
    else null as FHIR.CodeableConcept end

define function "ResolveReferencedMedicationCode"(administration USQualityCore.MedicationAdministration, medicationReference FHIR.Reference):
  if medicationReference.reference.value is null then null as FHIR.CodeableConcept 
    else if StartsWith(medicationReference.reference.value, '#') then singleton from ( administration.contained ContainedResource
      where ContainedResource is FHIR.Medication
        and ( '#' & ContainedResource.id.value ) = medicationReference.reference.value
      return all ( ContainedResource as FHIR.Medication ).code
  ) 
    else singleton from ( [USQualityCore.Medication] ReferencedMedication
      where "MatchesResourceReference"(medicationReference, 'Medication', ReferencedMedication.id.value)
      return all ReferencedMedication.code
  )