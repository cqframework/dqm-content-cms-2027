library CMS819FHIRHHORAE version '1.0.003'

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' called USQualityCoreCommon
include CQMCommon version '5.2.000' called CQMCommon
include CQMElements version '0.5.000' called CQMElements
include CQMInferences version '0.5.000' called CQMInferences
include CQMConcepts version '0.5.000' called CQMConcepts
include ClaimCommon version '0.5.000' called ClaimCommon
include ClaimElements version '0.5.000' called ClaimElements
include MedicationCommon version '0.2.000' called MedicationCommon
include SupplementalDataElements version '6.1.000' called SDE

codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307' 
/*valueset "Neuraxial Anesthesia": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.24'*/

valueset "Operating Room Suite": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.141'
valueset "Opioid Antagonist": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.119'
valueset "Opioids, All": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1196.226'
valueset "Pruritus": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.21'
valueset "Routes of Administration for Opioid Antagonists": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.187'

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
  ["USQualityCore.Encounter": "Encounter Inpatient"] InpatientEncounter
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
//logic commented to workaround CQL error MADIE-2454
/*define "SDE Pruritus With Neuraxial Anesthesia":
  from 
    "Numerator" InpatientHospitalization,
    ["USQualityCore.Procedure": "Neuraxial Anesthesia"] NeuraxialProcedure,
    [FHIR.Condition: "Pruritus"] PruritusDiagnosis
  let 
    HospitalizationPeriod: InpatientHospitalization.hospitalizationWithPriorEDAndObservation()
  where 
      (
        PruritusDiagnosis.prevalenceInterval() starts during HospitalizationPeriod
          or 
          (
            (PruritusDiagnosis.encounter.references(InpatientHospitalization) 
            or PruritusDiagnosis.recordedDate during HospitalizationPeriod 
            or PruritusDiagnosis.assertedDate() during HospitalizationPeriod
            )
              and PruritusDiagnosis.isActive()
          )
      )
        and NeuraxialProcedure.status = 'completed'
        and NeuraxialProcedure.performed.toInterval() starts during HospitalizationPeriod
    return {
      encounterId: InpatientHospitalization.id,
      code: PruritusDiagnosis.code
      }*/



define "Encounter With Opioid Administration Outside Of Operating Room":
  "Qualifying Encounter" InpatientHospitalization
    with "Opioid Administration" OpioidGiven
      such that OpioidGiven.effective.toInterval ( ) starts during InpatientHospitalization.hospitalizationWithPriorEDAndObservation ( )
        and not exists ( InpatientHospitalization.location EncounterLocation
            with [Location] ProceduralLocation
              such that EncounterLocation.location.references ( ProceduralLocation )
                and exists ( ProceduralLocation.type LocationType
                    where LocationType in "Operating Room Suite"
                )
                and OpioidGiven.effective.toInterval ( ) starts during EncounterLocation.period.toInterval ( )
        )

define "Encounter With NonOperating Room Opioid And Antagonist Administration":
  from
    "Non Enteral Opioid Antagonist Administration" NonEnteralOpioidAntagonistGiven,
    "Opioid Administration" OpioidGiven,
    "Denominator" InpatientHospitalization
    let OpioidGivenTime: OpioidGiven.effective.toInterval ( ),
    HospitalizationPeriod: InpatientHospitalization.hospitalizationWithPriorEDAndObservation ( ),
    NonEntOpioidAntagonistGiveTime: NonEnteralOpioidAntagonistGiven.effective.toInterval ( )
    where NonEntOpioidAntagonistGiveTime starts during HospitalizationPeriod
      and OpioidGivenTime starts during HospitalizationPeriod
      and OpioidGivenTime ends 12 hours or less before start of NonEntOpioidAntagonistGiveTime
      and not exists ( InpatientHospitalization.location EncounterLocation
          with [Location] ProceduralLocation
            such that EncounterLocation.location.references ( ProceduralLocation )
              and exists ( ProceduralLocation.type LocationType
                  where LocationType in "Operating Room Suite"
              )
              and NonEntOpioidAntagonistGiveTime starts during EncounterLocation.period.toInterval ( )
      )
    return InpatientHospitalization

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

define function Period(start System.DateTime, 
end System.DateTime, endClosed System.Boolean):
  if endClosed
    or end is not null then Interval[start, end]
    else Interval[start, end )

define fluent function prevalencePeriod(condition Condition):
  Period(start of condition.onset.toInterval(), 
    end of condition.abatementInterval(), condition.isActive()
  )