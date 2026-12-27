library CMS816FHIRHHHypo version '1.1.000-proposed'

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
include CQMElements version '0.6.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.6.000' called CQMInferences // Round 2: was version '0.5.000' (#21)
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'
valueset "Glucose Lab Test Mass Per Volume": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.34'
valueset "Hypoglycemics Severe Hypoglycemia": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1196.393'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Denominator":
  "Initial Population"

define "Encounters With Severe Hypoglycemic Harm Event":
  from
    "Denominator" InpatientHospitalization,
    "Severe Hypoglycemic Harm Event" HypoglycemicEvent
    let GlucoseTestTime: HypoglycemicEvent.effective.earliest ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    HospitalizationInterval: InpatientHospitalization.hospitalization ( )
    where GlucoseTestTime during HospitalizationInterval
    return InpatientHospitalization

define "Glucose Test With Result Less Than 40":
  from
    "Denominator" InpatientHospitalization,
    "Hypoglycemic Medication Administration" HypoglycemicMedication,
    ["USQualityCore.LaboratoryResultObservation": "Glucose Lab Test Mass Per Volume"] GlucoseTest
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    let HospitalizationInterval: InpatientHospitalization.hospitalization ( ),
    HypoglycemicMedicationInterval: HypoglycemicMedication.effective.toInterval ( ),
    GlucoseTestTime: GlucoseTest.effective.earliest ( )
    where GlucoseTestTime during HospitalizationInterval
      and GlucoseTest.isResulted ( )
      and GlucoseTest.value < 40 'mg/dL'
      and GlucoseTest.value.unit = 'mg/dL'
      and HypoglycemicMedicationInterval ends 24 hours or less before or on GlucoseTestTime
      and HypoglycemicMedicationInterval overlaps HospitalizationInterval
    return GlucoseTest

define "Hypoglycemic Medication Administration":
  ["USQualityCore.MedicationAdministration": "Hypoglycemics Severe Hypoglycemia"] HypoMedication
    where HypoMedication.status = 'completed'

define "Initial Population":
  "Encounters With Hypoglycemic Medication Administration"

define "Numerator":
  "Encounters With Severe Hypoglycemic Harm Event"

define "Qualifying Encounter":
  // Round 2: each inpatient encounter with its ED and observation encounters, from CQMElements, so that hospitalization() can be used in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"(["USQualityCore.Encounter": "Encounter Inpatient"], CQMElements."Emergency Department Encounter" union CQMElements."Observation Encounter")) InpatientEncounter
    where Patient.ageInYearsAt ( date from start of InpatientEncounter.period ) >= 18
      and InpatientEncounter.period ends during day of "Measurement Period"
      and InpatientEncounter.status = 'finished'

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

define "Encounters With Hypoglycemic Medication Administration":
  "Qualifying Encounter" InpatientHospitalization
    with "Hypoglycemic Medication Administration" HypoglycemicMedication
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that HypoglycemicMedication.effective.toInterval ( ) starts during InpatientHospitalization.hospitalization ( )

define "Low Glucose Test Followed By Glucose Test Result Greater Than 80":
  from
    "Denominator" InpatientHospitalization,
    "Glucose Test With Result Less Than 40" LowGlucoseTest,
    ["USQualityCore.LaboratoryResultObservation": "Glucose Lab Test Mass Per Volume"] FollowupGlucoseTest
    let GlucoseTestTime: LowGlucoseTest.effective.earliest ( ),
    FollowupGlucoseTestTime: FollowupGlucoseTest.effective.earliest ( )
    where FollowupGlucoseTestTime 5 minutes or less after GlucoseTestTime
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      and GlucoseTestTime during InpatientHospitalization.hospitalization ( )
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      and FollowupGlucoseTestTime during InpatientHospitalization.hospitalization ( )
      and FollowupGlucoseTest.id !~ LowGlucoseTest.id
      and FollowupGlucoseTest.isResulted ( )
      and FollowupGlucoseTest.value > 80 'mg/dL'
      and FollowupGlucoseTest.value.unit = 'mg/dL'
    return LowGlucoseTest

define "Severe Hypoglycemic Harm Event":
  "Glucose Test With Result Less Than 40" LowGlucoseTest
    where not ( LowGlucoseTest.id in "Low Glucose Test Followed By Glucose Test Result Greater Than 80".id )

// Round 2: removed the local hospitalizationWithPriorEDAndObservation(), which grouped each inpatient encounter with prior ED and observation encounters on every call; its calls are hospitalization() from CQMElements, on the inpatient encounters grouped once by CQMElements."Inpatient Hospitalization Encounters" (#21, #69)