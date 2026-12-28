library CMS819FHIRHHORAE version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.004'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMUSQualityCoreCommon version '0.2.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include CQMElements version '0.8.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.7.000' called CQMInferences // Round 2: was version '0.5.000' (#21)
include CQMConcepts version '0.7.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
include MedicationCommon version '0.3.000' called MedicationCommon // Round 2: was version '0.2.000' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "HSLOC": 'https://www.cdc.gov/nhsn/cdaportal/terminology/codesystem/hsloc.html'

valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'
valueset "Neuraxial Anesthesia": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.24'
valueset "Opioid Antagonist": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.119'
valueset "Opioids, All": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1196.226'
valueset "Pruritus": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.21'
valueset "Routes of Administration for Opioid Antagonists": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.187'

code "Operating Room/Suite": '1096-7' from "HSLOC" display 'Operating Room/Suite'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Denominator":
  "Initial Population"

define "Initial Population":
  "Encounter With Opioid Administration Outside Of Operating Room"

define "Numerator":
  "Encounter With NonOperating Room Opioid And Antagonist Administration"

define "Opioid Administration":
  ["USQualityCore.MedicationAdministration": "Opioids, All"] Opioids
    where Opioids.isCompleted ( )
      and Opioids.isInpatient ( )

define "Non Enteral Opioid Antagonist Administration":
  ["USQualityCore.MedicationAdministration": "Opioid Antagonist"] AntagonistGiven
    where AntagonistGiven.dosage.route in "Routes of Administration for Opioid Antagonists"
      and AntagonistGiven.isCompleted ( )
      and AntagonistGiven.isInpatient ( )

define "Qualifying Encounter":
  // Round 2: each inpatient encounter with its ED and observation encounters, from CQMElements, so that hospitalization() can be used in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"(["USQualityCore.Encounter": "Encounter Inpatient"], CQMElements."Emergency Department Encounter" union CQMElements."Observation Encounter")) InpatientEncounter
    where InpatientEncounter.status = 'finished'
      and InpatientEncounter.period ends during day of "Measurement Period"
      and Patient.ageInYearsAt ( date from start of InpatientEncounter.period ) >= 18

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
        where ( ClaimDiagnosis.encounter.references ( QualifyingEncounter )
            or ClaimDiagnosis.serviced during QualifyingEncounter.period
            or ClaimDiagnosis.claim.billablePeriod during QualifyingEncounter.period
        )
    )
    return Tuple {
      encounterId: QualifyingEncounter.id,
      diagnosis: ClaimDiagnoses.diagnosis,
      POA: ClaimDiagnoses.onAdmission
    }

define "SDE Pruritus With Neuraxial Anesthesia":
  from
    "Numerator" InpatientHospitalization,
    ["USQualityCore.Procedure": "Neuraxial Anesthesia"] NeuraxialProcedure,
    [FHIR.Condition: "Pruritus"] PruritusDiagnosis
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    let HospitalizationPeriod: InpatientHospitalization.hospitalization ( )
    where ( PruritusDiagnosis.prevalenceInterval ( ) starts during HospitalizationPeriod
        or ( ( PruritusDiagnosis.encounter.references ( InpatientHospitalization )
              or PruritusDiagnosis.recordedDate during HospitalizationPeriod
              or PruritusDiagnosis.assertedDate ( ) during HospitalizationPeriod
          )
            and PruritusDiagnosis.isActive ( )
        )
    )
      and NeuraxialProcedure.status = 'completed'
      and NeuraxialProcedure.performed.toInterval ( ) starts during HospitalizationPeriod
    return {
      encounterId: InpatientHospitalization.id,
      code: PruritusDiagnosis.code
    }

define "Encounter With Opioid Administration Outside Of Operating Room":
  "Qualifying Encounter" InpatientHospitalization
    with "Opioid Administration" OpioidGiven
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that OpioidGiven.effective.toInterval ( ) starts during InpatientHospitalization.hospitalization ( )
        and not exists ( InpatientHospitalization.location EncounterLocation
            with [Location] ProceduralLocation
              such that EncounterLocation.location.references ( ProceduralLocation )
                and exists ( ProceduralLocation.type LocationType
                    where LocationType ~ "Operating Room/Suite"
                )
                and OpioidGiven.effective.toInterval ( ) starts during EncounterLocation.period.toInterval ( )
        )

define "Encounter With NonOperating Room Opioid And Antagonist Administration":
  from
    "Non Enteral Opioid Antagonist Administration" NonEnteralOpioidAntagonistGiven,
    "Opioid Administration" OpioidGiven,
    "Denominator" InpatientHospitalization
    let OpioidGivenTime: OpioidGiven.effective.toInterval ( ),
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    HospitalizationPeriod: InpatientHospitalization.hospitalization ( ),
    NonEntOpioidAntagonistGiveTime: NonEnteralOpioidAntagonistGiven.effective.toInterval ( )
    where NonEntOpioidAntagonistGiveTime starts during HospitalizationPeriod
      and OpioidGivenTime starts during HospitalizationPeriod
      and OpioidGivenTime ends 12 hours or less before start of NonEntOpioidAntagonistGiveTime
      and not exists ( InpatientHospitalization.location EncounterLocation
          with [Location] ProceduralLocation
            such that EncounterLocation.location.references ( ProceduralLocation )
              and exists ( ProceduralLocation.type LocationType
                  where LocationType ~ "Operating Room/Suite"
              )
              and NonEntOpioidAntagonistGiveTime starts during EncounterLocation.period.toInterval ( )
      )
    return InpatientHospitalization

// Round 2: removed the local hospitalizationWithPriorEDAndObservation(), which grouped each inpatient encounter with prior ED and observation encounters on every call; its calls are hospitalization() from CQMElements, on the inpatient encounters grouped once by CQMElements."Inpatient Hospitalization Encounters" (#21, #69)

define function Period(start System.DateTime, 
end System.DateTime, endClosed System.Boolean):
  if endClosed
    or end is not null then Interval[start, end]
    else Interval[start, end )

define fluent function prevalencePeriod(condition Condition):
  Period(start of condition.onset.toInterval(), 
    end of condition.abatementInterval(), condition.isActive()
  )