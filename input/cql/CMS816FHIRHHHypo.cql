library CMS816FHIRHHHypo version '1.0.002'

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMCommon version '5.2.000' called CQMCommon
include CQMElements version '0.5.000' called CQMElements
include CQMInferences version '0.5.000' called CQMInferences
include CQMConcepts version '0.5.000' called CQMConcepts
include ClaimCommon version '0.5.000' called ClaimCommon
include ClaimElements version '0.5.000' called ClaimElements
include SupplementalDataElements version '6.1.000' called SDE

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
    HospitalizationInterval: InpatientHospitalization.hospitalizationWithPriorEDAndObservation ( )
    where GlucoseTestTime during HospitalizationInterval
    return InpatientHospitalization

define "Glucose Test With Result Less Than 40":
  from
    "Denominator" InpatientHospitalization,
    "Hypoglycemic Medication Administration" HypoglycemicMedication,
    ["USQualityCore.LaboratoryResultObservation": "Glucose Lab Test Mass Per Volume"] GlucoseTest
    let HospitalizationInterval: InpatientHospitalization.hospitalizationWithPriorEDAndObservation ( ),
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
  ["USQualityCore.Encounter": "Encounter Inpatient"] InpatientEncounter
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
      such that HypoglycemicMedication.effective.toInterval ( ) starts during InpatientHospitalization.hospitalizationWithPriorEDAndObservation ( )

define "Low Glucose Test Followed By Glucose Test Result Greater Than 80":
  from
    "Denominator" InpatientHospitalization,
    "Glucose Test With Result Less Than 40" LowGlucoseTest,
    ["USQualityCore.LaboratoryResultObservation": "Glucose Lab Test Mass Per Volume"] FollowupGlucoseTest
    let GlucoseTestTime: LowGlucoseTest.effective.earliest ( ),
    FollowupGlucoseTestTime: FollowupGlucoseTest.effective.earliest ( )
    where FollowupGlucoseTestTime 5 minutes or less after GlucoseTestTime
      and GlucoseTestTime during InpatientHospitalization.hospitalizationWithPriorEDAndObservation ( )
      and FollowupGlucoseTestTime during InpatientHospitalization.hospitalizationWithPriorEDAndObservation ( )
      and FollowupGlucoseTest.id !~ LowGlucoseTest.id
      and FollowupGlucoseTest.isResulted ( )
      and FollowupGlucoseTest.value > 80 'mg/dL'
      and FollowupGlucoseTest.value.unit = 'mg/dL'
    return LowGlucoseTest

define "Severe Hypoglycemic Harm Event":
  "Glucose Test With Result Less Than 40" LowGlucoseTest
    where not ( LowGlucoseTest.id in "Low Glucose Test Followed By Glucose Test Result Greater Than 80".id )

define fluent function hospitalizationWithPriorEDAndObservation(InpatientEncounter USQualityCore.Encounter):
  ( singleton from ( ( CQMElements."Hospitalization Encounters" ( { InpatientEncounter }
      union ( CQMElements."Observation Encounter" Obs
          where start of Obs.period before start of InpatientEncounter.period
      )
      union ( CQMElements."Emergency Department Encounter" ED
          where start of ED.period before start of InpatientEncounter.period
      ) ) ) GroupedEncounter
      where GroupedEncounter.id = InpatientEncounter.id
  ) ) GroupedHospitalization
    return Interval[start of First(GroupedHospitalization.includedEncounters()).period, end of InpatientEncounter.period]