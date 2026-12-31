library CMS819FHIRHHORAE version '1.0.004'

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include CQMUSQualityCoreCommon version '0.2.000' called CQMUSQualityCoreCommon
include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements

/*include fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' called USQualityCoreCommon*/

/*include CQMCommon version '5.2.000' called CQMCommon*/


include CQMElements version '0.9.000' called CQMElements
include CQMInferences version '0.7.000' called CQMInferences
include CQMConcepts version '0.7.000' called CQMConcepts
include ClaimCommon version '0.6.000' called ClaimCommon
include ClaimElements version '0.6.000' called ClaimElements
include MedicationCommon version '0.3.000' called MedicationCommon
include SupplementalDataElements version '6.2.000' called SDE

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
  "Encounter With Opioid Administration Outside Of Operating Room 1"

define "Numerator":
  "Encounter With NonOperating Room Opioid And Antagonist Administration 1"

define "Opioid Administration":
  [USQualityCore.MedicationAdministration: "Opioids, All"] Opioids
    where Opioids.isCompleted ( )

define "Non Enteral Opioid Antagonist Administration":
  [USQualityCore.MedicationAdministration: "Opioid Antagonist"] AntagonistGiven
    where AntagonistGiven.dosage.route in "Routes of Administration for Opioid Antagonists"
      and AntagonistGiven.isCompleted ( )

define "Completed Inpatient Encounter":
  [USQualityCore.Encounter: "Encounter Inpatient"] InpatientEncounter
    where InpatientEncounter.status = 'finished'

define "Qualifying Encounter":
  ( CQMElements."Inpatient Hospitalization Encounters" ( "Completed Inpatient Encounter", CQMElements."Emergency Department Encounter"
    union CQMElements."Observation Encounter" ) ) InpatientHospitalization
    where InpatientHospitalization.period ends during day of "Measurement Period"
      and Patient.ageInYearsAt ( date from start of InpatientHospitalization.period ) >= 18

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define "SDE All Encounter Diagnoses With POA Indication":
  flatten ( "Initial Population" QualifyingEncounter
      return ( ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
          where ClaimDiagnosis.isRelatedTo ( QualifyingEncounter )
          return Tuple {
            encounterId: QualifyingEncounter.id,
            diagnosis: ClaimDiagnosis.diagnosis,
            POA: ClaimDiagnosis.onAdmission
          }
      )
  )

define "SDE Pruritus With Neuraxial Anesthesia":
  from
    "Numerator" InpatientHospitalization,
    [USQualityCore.Procedure: "Neuraxial Anesthesia"] NeuraxialProcedure,
    [FHIR.Condition: "Pruritus"] PruritusDiagnosis
    let HospitalizationPeriod: InpatientHospitalization.hospitalization ( )
    where ( PruritusDiagnosis.prevalenceInterval ( ) starts during HospitalizationPeriod
        or ( ( exists ( ( InpatientHospitalization.includedEncounters ( ) ) IncludedEncounter
                where PruritusDiagnosis.encounter.references ( IncludedEncounter )
            )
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

// Round 2: commented out because it is no longer used: the populations use "Encounter With Opioid Administration Outside Of Operating Room 1". fqm-execution evaluates every definition in the library, used or not, and in MADiE (cql-execution 3.3.2) this one fails every test case with "Patient Source does not support Is operation" (CQMElements 219:15): through hospitalizationWithPriorEDAndObservation() it passes the hospitalization records "Qualifying Encounter" builds back to CQMElements."Hospitalization Encounters", so includedEncounters() tests a CQL-built encounter with "is FHIR.Encounter".
/*define "Encounter With Opioid Administration Outside Of Operating Room":
  "Qualifying Encounter" InpatientHospitalization
    with "Opioid Administration" OpioidGiven
      such that OpioidGiven.effective.toInterval ( ) starts during InpatientHospitalization.hospitalizationWithPriorEDAndObservation ( )
        and not exists ( InpatientHospitalization.location EncounterLocation
            with [Location] ProceduralLocation
              such that EncounterLocation.location.references ( ProceduralLocation )
                and exists ( ProceduralLocation.type LocationType
                    where LocationType ~ "Operating Room/Suite"
                )
                and OpioidGiven.effective.toInterval ( ) starts during EncounterLocation.period.toInterval ( )
        )*/

define "Encounter With Opioid Administration Outside Of Operating Room 1":
  "Qualifying Encounter" InpatientHospitalization
    with "Opioid Administration" OpioidGiven
      such that OpioidGiven.effective.toInterval ( ) starts during InpatientHospitalization.hospitalization ( )
        and exists ( ( InpatientHospitalization.includedEncounters ( ) ) IncludedEncounter
            where OpioidGiven.context.references ( IncludedEncounter )
        )
        and InpatientHospitalization.IsNotInOperatingRoomDuringHospitalization ( OpioidGiven.effective.toInterval ( ) )

// Round 2: commented out because it is no longer used: the populations use "Encounter With NonOperating Room Opioid And Antagonist Administration 1". fqm-execution evaluates every definition in the library, used or not, and in MADiE (cql-execution 3.3.2) this one fails every test case with "Patient Source does not support Is operation" (CQMElements 219:15): through hospitalizationWithPriorEDAndObservation() it passes the hospitalization records "Qualifying Encounter" builds back to CQMElements."Hospitalization Encounters", so includedEncounters() tests a CQL-built encounter with "is FHIR.Encounter".
/*define "Encounter With NonOperating Room Opioid And Antagonist Administration":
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
                  where LocationType ~ "Operating Room/Suite"
              )
              and NonEntOpioidAntagonistGiveTime starts during EncounterLocation.period.toInterval ( )
      )
    return InpatientHospitalization*/

define "Encounter With NonOperating Room Opioid And Antagonist Administration 1":
  from
    "Denominator" InpatientHospitalization,
    "Opioid Administration" OpioidGiven,
    "Non Enteral Opioid Antagonist Administration" NonEnteralOpioidAntagonistGiven
    let HospitalizationPeriod: InpatientHospitalization.hospitalization ( ),
    IncludedEncounters: InpatientHospitalization.includedEncounters ( ),
    OpioidGivenTime: OpioidGiven.effective.toInterval ( ),
    NonEntOpioidAntagonistGiveTime: NonEnteralOpioidAntagonistGiven.effective.toInterval ( )
    where OpioidGivenTime starts during HospitalizationPeriod
      and NonEntOpioidAntagonistGiveTime starts during HospitalizationPeriod
      and exists ( IncludedEncounters IncludedEncounter
          where OpioidGiven.context.references ( IncludedEncounter )
      )
      and exists ( IncludedEncounters IncludedEncounter
          where NonEnteralOpioidAntagonistGiven.context.references ( IncludedEncounter )
      )
      and OpioidGivenTime ends 12 hours or less before start of NonEntOpioidAntagonistGiveTime
      and InpatientHospitalization.IsNotInOperatingRoomDuringHospitalization ( OpioidGivenTime )
      and InpatientHospitalization.IsNotInOperatingRoomDuringHospitalization ( NonEntOpioidAntagonistGiveTime )
    return InpatientHospitalization

// Round 2: commented out because it is no longer used: it was called only by the two definitions above that are no longer used, and hospitalization() and includedEncounters() from CQMElements replace it. Called on the hospitalization records "Qualifying Encounter" builds, it fails in MADiE (cql-execution 3.3.2) with "Patient Source does not support Is operation" (CQMElements 219:15).
/*define fluent function hospitalizationWithPriorEDAndObservation(InpatientEncounter USQualityCore.Encounter):
  ( singleton from ( ( CQMElements."Hospitalization Encounters" ( { InpatientEncounter }
      union ( CQMElements."Observation Encounter" Obs
          where start of Obs.period before start of InpatientEncounter.period
      )
      union ( CQMElements."Emergency Department Encounter" ED
          where start of ED.period before start of InpatientEncounter.period
      ) ) ) GroupedEncounter
      where GroupedEncounter.id = InpatientEncounter.id
  ) ) GroupedHospitalization
    return Interval[start of First(GroupedHospitalization.includedEncounters()).period, end of InpatientEncounter.period]*/

define "Operating Room Locations":
  [USQualityCore.Location] FacilityLocation
    where exists ( FacilityLocation.type LocationType
        where LocationType ~ "Operating Room/Suite"
    )

define fluent function IsNotInOperatingRoomDuringHospitalization(InpatientHospitalization USQualityCore.Encounter, AdministrationPeriod Interval<DateTime>):
  not exists ( ( InpatientHospitalization.hospitalizationLocations ( ) ) EncounterLocation
      with "Operating Room Locations" OperatingRoom
        such that EncounterLocation.location.references ( OperatingRoom )
      where AdministrationPeriod starts during EncounterLocation.period.toInterval ( )
  )



/*define function Period(start System.DateTime, end System.DateTime, endClosed System.Boolean):
  if endClosed or end is not null then
    Interval[start, end]
  else
    Interval[start, end)*/
    
/*define fluent function prevalencePeriod(condition Condition):
  Period(
    start of condition.onset.toInterval(), 
    end of condition.abatementInterval(), 
    condition.isActive()
  )*/

