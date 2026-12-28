library TobaccoCessationFHIR version '0.5.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '0.4.005'. The version has been incremented to '0.5.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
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

codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "LOINC": 'http://loinc.org'

valueset "Patient Expired": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.309'
valueset "Discharged to Home for Hospice Care": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.209'
valueset "Discharged to Health Care Facility for Hospice Care": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.207'
valueset "Palliative or Hospice Care": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.600.1.1579'
valueset "Tobacco Use Screening": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1278'
valueset "Tobacco User": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1170'
valueset "Tobacco Non User": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1189'
valueset "Tobacco Use Cessation Counseling": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1108.197'
valueset "Tobacco Use Cessation Pharmacotherapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1190'
valueset "Current Or Former Cigarette Smoker": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.53'
valueset "Smoking Status Pack Years SCT": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1267.5'
valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'

code "Yes (qualifier value)": '373066001' from "SNOMEDCT" display 'Yes (qualifier value)'
code "No (qualifier value)": '373067005' from "SNOMEDCT" display 'No (qualifier value)'
code "Tobacco use duration": '88029-4' from "LOINC" display 'Tobacco use duration'
code "Cigarettes smoked current (pack per day) - Reported": '8663-7' from "LOINC" display 'Cigarettes smoked current (pack per day) - Reported'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Inpatient Encounters With Age Greater Than Or Equal To 12":
  // Round 2: each inpatient encounter with its ED and observation encounters, from CQMElements, so that hospitalization() can be used in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"(["USQualityCore.Encounter": "Encounter Inpatient"], CQMElements."Emergency Department Encounter" union CQMElements."Observation Encounter")) InpatientHospitalEncounter
    where InpatientHospitalEncounter.status = 'finished'
      and InpatientHospitalEncounter.period ends during day of "Measurement Period"
      and Patient.ageInYearsAt ( date from start of InpatientHospitalEncounter.period ) >= 12

define "Encounters With Tobacco Use Screening":
  "Encounters With Tobacco Use Screening Non User Result"
    union "Encounters With Tobacco Use Screening User Result"

define "Encounters With Tobacco Use Screening Non User Result":
  ( "Denominator 1" InpatientEncounter
      with ["USCore.SmokingStatusProfile"] SmokingScreen
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
        such that SmokingScreen.effective.toInterval ( ) during InpatientEncounter.hospitalization ( )
          and SmokingScreen.status in { 'final', 'amended', 'corrected' }
          and ( SmokingScreen.value as FHIR.CodeableConcept ) in "Tobacco Non User"
  )
    union ( "Denominator 1" InpatientEncounter
        with ["USQualityCore.ObservationScreeningAssessment": "Tobacco Use Screening"] TobaccoScreen
          // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
          such that TobaccoScreen.effective.toInterval ( ) during InpatientEncounter.hospitalization ( )
            and TobaccoScreen.status in { 'final', 'amended', 'corrected' }
            and ( ( TobaccoScreen.value as FHIR.CodeableConcept ) in "Tobacco Non User"
                or TobaccoScreen.value ~ "No (qualifier value)"
            )
    )

define "Encounters With Tobacco Use Screening User Result":
  ( "Denominator 1" InpatientEncounter
      with ["USCore.SmokingStatusProfile"] SmokingScreen
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
        such that SmokingScreen.effective.toInterval ( ) during InpatientEncounter.hospitalization ( )
          and SmokingScreen.status in { 'final', 'amended', 'corrected' }
          and ( SmokingScreen.value as FHIR.CodeableConcept ) in "Tobacco User"
  )
    union ( "Denominator 1" InpatientEncounter
        with ["USQualityCore.ObservationScreeningAssessment": "Tobacco Use Screening"] TobaccoScreen
          // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
          such that TobaccoScreen.effective.toInterval ( ) during InpatientEncounter.hospitalization ( )
            and TobaccoScreen.status in { 'final', 'amended', 'corrected' }
            and ( ( TobaccoScreen.value as FHIR.CodeableConcept ) in "Tobacco User"
                or TobaccoScreen.value ~ "Yes (qualifier value)"
            )
    )

define "Encounters With Identified Tobacco User And Tobacco Cessation Intervention Received":
  "Encounters Where 12 To 17 Years Of Age With Tobacco User Result And Received Cessation Intervention"
    union "Encounters Where 18 Or Older Years Of Age With Tobacco User Result And Received Cessation Intervention Without Medication"
    union "Encounters Where 18 Or Older Years Of Age With Tobacco User Result And Received Cessation Intervention With Medication"

define "Encounters Where 12 To 17 Years Of Age With Tobacco User Result And Received Cessation Intervention":
  "Denominator 2" InpatientEncounter
    with ["USQualityCore.Procedure": "Tobacco Use Cessation Counseling"] TobaccoCessationProcedure
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that TobaccoCessationProcedure.performed.toInterval ( ) during InpatientEncounter.hospitalization ( )
        and TobaccoCessationProcedure.status ~ 'completed'
        and AgeInYearsAt(date from start of InpatientEncounter.period) in Interval[12, 17]

define "Encounters Where 18 Or Older Years Of Age With Tobacco User Result And Received Cessation Intervention":
  "Denominator 2" InpatientEncounter
    with ["USQualityCore.Procedure": "Tobacco Use Cessation Counseling"] TobaccoCessationProcedure
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that TobaccoCessationProcedure.performed.toInterval ( ) during InpatientEncounter.hospitalization ( )
        and TobaccoCessationProcedure.status ~ 'completed'
        and AgeInYearsAt(date from start of InpatientEncounter.period) >= 18

define "Encounters Where 18 Or Older Years Of Age With Tobacco User Result And Received Cessation Intervention With Medication":
  ( "Encounters Where 18 Or Older Years Of Age With Tobacco User Result And Received Cessation Intervention" TobaccoCessationEncounter
      with ["USQualityCore.MedicationRequest": "Tobacco Use Cessation Pharmacotherapy"] CessationMedicationDischarge
        such that ( CessationMedicationDischarge.isCommunity ( )
            or CessationMedicationDischarge.isDischarge ( )
        )
          and CessationMedicationDischarge.status in { 'active', 'completed' }
          and CessationMedicationDischarge.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }
          and CessationMedicationDischarge.authoredOn during TobaccoCessationEncounter.period
  )
    union ( "Encounters Where 18 Or Older Years Of Age With Tobacco User Result And Received Cessation Intervention" TobaccoCessationEncounter
        with ["USQualityCore.MedicationAdministration": "Tobacco Use Cessation Pharmacotherapy"] CessationMedicationAdmin
          such that CessationMedicationAdmin.status = 'completed'
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and CessationMedicationAdmin.effective.toInterval ( ) starts during TobaccoCessationEncounter.hospitalization ( )
    )

define "Encounters Where 18 Or Older Years Of Age With Tobacco User Result And Received Cessation Intervention Without Medication":
  "Encounters Where 18 Or Older Years Of Age With Tobacco User Result And Received Cessation Intervention"
    except "Encounters Where 18 Or Older Years Of Age With Tobacco User Result And Received Cessation Intervention With Medication"

define "Initial Population":
  "Inpatient Encounters With Age Greater Than Or Equal To 12"

define "Denominator Exclusion":
  ( "Denominator 1" InpatientEncounter
      where InpatientEncounter.status = 'finished'
        and ( InpatientEncounter.hospitalization.dischargeDisposition in "Patient Expired"
            or InpatientEncounter.hospitalization.dischargeDisposition in "Discharged to Health Care Facility for Hospice Care"
            or InpatientEncounter.hospitalization.dischargeDisposition in "Discharged to Home for Hospice Care"
        )
  )
    union "Encounters With Intervention Hospice Or Palliative Care"

define "Encounters With Intervention Hospice Or Palliative Care":
  "Denominator 1" InpatientEncounter
    with ( ( ["USQualityCore.ServiceRequest": "Palliative or Hospice Care"] PalliativeOrHospiceCareOrder
        where PalliativeOrHospiceCareOrder.status in { 'active', 'completed' }
          and PalliativeOrHospiceCareOrder.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }
    )
      union ( ["USQualityCore.Procedure": "Palliative or Hospice Care"] PalliativeOrHospiceCarePerformed
          where PalliativeOrHospiceCarePerformed.status in { 'completed', 'in-progress' }
      ) ) PalliativeOrHospiceCare
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that ( Coalesce(start of PalliativeOrHospiceCare.performed.toInterval(), PalliativeOrHospiceCare.authoredOn) during InpatientEncounter.hospitalization ( ) )

define "Encounters With Pack Years Screening":
  ( "Denominator 3" InpatientEncounter
      with ["USQualityCore.ObservationScreeningAssessment": "Smoking Status Pack Years SCT"] PackYrScreen
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
        such that PackYrScreen.effective.toInterval ( ) during InpatientEncounter.hospitalization ( )
          and PackYrScreen.status in { 'final', 'amended', 'corrected' }
          and ( PackYrScreen.value as Quantity ).value is not null
  )
    union ( from
        "Denominator 3" InpatientEncounter,
        "Packs Per Day For Pack Year Calculation" PacksPerDay,
        "Smoking Duration In Years" SmokingDuration
        let PacksPerDayTime: PacksPerDay.effective.toInterval ( ),
        SmokingDurationTime: SmokingDuration.effective.toInterval ( ),
        PackYears: ( PacksPerDay.value as Quantity ).value * ( SmokingDuration.value as Quantity ).value
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
        where PacksPerDayTime during InpatientEncounter.hospitalization ( )
          // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
          and SmokingDurationTime during InpatientEncounter.hospitalization ( )
          and PacksPerDayTime same day as SmokingDurationTime
          and PackYears is not null
        return InpatientEncounter
    )

define "Packs Per Day For Pack Year Calculation":
  ["USQualityCore.ObservationScreeningAssessment": "Cigarettes smoked current (pack per day) - Reported"] PacksPerDay
    where PacksPerDay.status in { 'final', 'amended', 'corrected' }
      and PacksPerDay.value is Quantity
      and ( PacksPerDay.value as Quantity ).value is not null

define "Smoking Duration In Years":
  ["USQualityCore.ObservationScreeningAssessment": "Tobacco use duration"] PackYr
    where PackYr.status in { 'final', 'amended', 'corrected' }
      and PackYr.value is Quantity
      and ( PackYr.value as Quantity ).value is not null

define "Encounters With Current Or Former Cigarette Smoker Result":
  ( "Encounters With Tobacco Use Screening" EncounterWithScreen
      with ["USCore.SmokingStatusProfile"] SmokingScreen
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
        such that SmokingScreen.effective.toInterval ( ) during EncounterWithScreen.hospitalization ( )
          and SmokingScreen.status in { 'final', 'amended', 'corrected' }
          and ( SmokingScreen.value as FHIR.CodeableConcept ) in "Current Or Former Cigarette Smoker"
  )
    union ( "Encounters With Tobacco Use Screening" EncounterWithScreen
        with ["USQualityCore.ObservationScreeningAssessment": "Tobacco Use Screening"] TobaccoScreen
          // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
          such that TobaccoScreen.effective.toInterval ( ) during EncounterWithScreen.hospitalization ( )
            and TobaccoScreen.status in { 'final', 'amended', 'corrected' }
            and ( TobaccoScreen.value as FHIR.CodeableConcept ) in "Current Or Former Cigarette Smoker"
    )

define "Denominator 1":
  "Initial Population"

define "Numerator 1":
  "Encounters With Tobacco Use Screening"

define "Denominator 2":
  "Encounters With Tobacco Use Screening User Result"

define "Numerator 2":
  "Encounters With Identified Tobacco User And Tobacco Cessation Intervention Received"

define "Denominator 3":
  "Encounters With Current Or Former Cigarette Smoker Result"

define "Numerator 3":
  "Encounters With Pack Years Screening"

define "Stratification 1":
  "Initial Population" InpatientHospitalEncounter
    where AgeInYearsAt(date from start of InpatientHospitalEncounter.period) in Interval[12, 17]

define "Stratification 2":
  "Initial Population" InpatientHospitalEncounter
    where AgeInYearsAt(date from start of InpatientHospitalEncounter.period) in Interval[18, 64]

define "Stratification 3":
  "Initial Population" InpatientHospitalEncounter
    where AgeInYearsAt(date from start of InpatientHospitalEncounter.period) >= 65

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

// Round 2: removed the local hospitalizationWithPriorEDAndObservation(), which grouped each inpatient encounter with prior ED and observation encounters on every call; its calls are hospitalization() from CQMElements, on the inpatient encounters grouped once by CQMElements."Inpatient Hospitalization Encounters" (#21, #69)