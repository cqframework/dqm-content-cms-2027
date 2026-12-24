library CMS1264FHIRECATREHQR version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.001'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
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
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "RoleCode": 'http://terminology.hl7.org/CodeSystem/v3-RoleCode'

valueset "Mental Health Diagnosis without Substance Use Disorders": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1046.285'
valueset "Decision to Transfer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1046.286'
valueset "Emergency Department Evaluation and Management Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1010'
valueset "Emergency Department Location": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1046.284'
valueset "Emergency Department Treatment Location": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1046.278'
valueset "Observation Services": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1111.143'
valueset "Triage": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1046.279'

code "Patient left without being seen (finding)": '21541000119102' from "SNOMEDCT" display 'Patient left without being seen (finding)'
code "Emergency room": 'ER' from "RoleCode" display 'Emergency room'
code "Emergency trauma unit": 'ETU' from "RoleCode" display 'Emergency trauma unit'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "ED Evaluation and Management"
    union "ED Triage Excluding Those Overlaps With ED Encounters"

define "Denominator":
  "Initial Population"

define "Numerator":
  "Time To Treatment Room Missing Or Greater Than 60 Minutes"
    union "ED Arrival Left Without Being Seen"
    union "Boarded Time Greater Than 240 Minutes and No Observation Stay"
    union "ED Length of Stay Greater Than 480 Minutes and No Observation Stay"

define "Pediatric With No Mental Health Diagnosis":
  ( "ED Encounter or Triage of Patients Less Than 18 Years" PediatricEDEncounters
      where not ( PediatricEDEncounters.hasPrincipalDiagnosisOf ( "Mental Health Diagnosis without Substance Use Disorders" ) )
  )

define "Adult With No Mental Health Diagnosis":
  ( "ED Encounter or Triage of Patients 18 Years and Older" AdultEDEncounters
      where not ( AdultEDEncounters.hasPrincipalDiagnosisOf ( "Mental Health Diagnosis without Substance Use Disorders" ) )
  )

define "Pediatric With Mental Health Diagnosis":
  ( "ED Encounter or Triage of Patients Less Than 18 Years" PediatricEDEncounters
      where ( PediatricEDEncounters.hasPrincipalDiagnosisOf ( "Mental Health Diagnosis without Substance Use Disorders" ) )
  )

define "Adult With Mental Health Diagnosis":
  ( "ED Encounter or Triage of Patients 18 Years and Older" AdultEDEncounters
      where ( AdultEDEncounters.hasPrincipalDiagnosisOf ( "Mental Health Diagnosis without Substance Use Disorders" ) )
  )

define "Stratification 1":
  "Pediatric With No Mental Health Diagnosis"

define "Stratification 2":
  "Adult With No Mental Health Diagnosis"

define "Stratification 3":
  "Pediatric With Mental Health Diagnosis"

define "Stratification 4":
  "Adult With Mental Health Diagnosis"

define "Boarded Time Greater Than 240 Minutes":
  "Denominator" EDEncounter
    where EDEncounter.TransferDecisionUsingOrder ( ) more than 240 minutes before EDEncounter.edDepartureTime ( )

define "Boarded Time Greater Than 240 Minutes and No Observation Stay":
  ( "Boarded Time Greater Than 240 Minutes" Boarding
      where not exists ( "ED Observation Status" EDObs
          where EDObs.period overlaps Interval[start of Boarding.period, end of Boarding.period + 60 minutes]
      )
  )

define "ED Arrival Left Without Being Seen":
  "Denominator" EDEncounter
    where EDEncounter.hospitalization.dischargeDisposition ~ "Patient left without being seen (finding)"

define "ED Evaluation and Management":
  [USQualityCore.Encounter: "Emergency Department Evaluation and Management Visit"] EDEvalManagementVisit
    where EDEvalManagementVisit.period ends during day of "Measurement Period"

define "ED Encounter or Triage of Patients 18 Years and Older":
  "Denominator" EDEncounter
    where AgeInYearsAt(date from start of EDEncounter.period) >= 18

define "ED Encounter or Triage of Patients Less Than 18 Years":
  "Denominator" EDEncounter
    where AgeInYearsAt(date from start of EDEncounter.period) < 18

define "ED Length of Stay Greater Than 480 Minutes":
  "Denominator" EDEncounter
    where EDEncounter.edArrivalTime ( ) more than 480 minutes before EDEncounter.edDepartureTime ( )

define "ED Length of Stay Greater Than 480 Minutes and No Observation Stay":
  ( "ED Length of Stay Greater Than 480 Minutes" EDStay
      where not exists ( "ED Observation Status" EDObs
          where EDObs.period overlaps Interval[start of EDStay.period, end of EDStay.period + 60 minutes]
      )
  )

define "ED Observation Status":
  [USQualityCore.Encounter: "Observation Services"] EDObsEncounter
    with "Denominator" EDStay
      such that EDObsEncounter.period overlaps Interval[start of EDStay.period, end of EDStay.period + 60 minutes]
        and start of EDObsEncounter.period > start of EDStay.period

define "ED Triage":
  [USQualityCore.Encounter: "Triage"] EDTriage
    where EDTriage.period ends during day of "Measurement Period"

define "ED Triage Excluding Those Overlaps With ED Encounters":
  "ED Triage" EDTriageinMP
    where not exists ( "ED Evaluation and Management" EDEvalManagementinMP
        where ( ( EDTriageinMP.period overlaps EDEvalManagementinMP.period )
            or ( EDTriageinMP.period ends 120 minutes or less before start of EDEvalManagementinMP.period )
        )
    )

define "ED Triage Overlaps With Evaluation Management":
  "ED Triage" EDTriageinMP
    with "Denominator" EDEncounter
      such that ( ( EDTriageinMP.period overlaps EDEncounter.period )
          or ( EDTriageinMP.period ends 120 minutes or less before start of EDEncounter.period )
      )

define "ED Triage and Evaluation Management":
  "Denominator"
    union "ED Triage Overlaps With Evaluation Management"

define "Time To Treatment Room Missing Or Greater Than 60 Minutes":
  "Denominator" EDEncounter
    where EDEncounter."edArrivalTime" ( ) is not null
      and ( EDEncounter."edTreatmentRoomTimeArrivalTime" ( ) is null
          or EDEncounter."edArrivalTime" ( ) more than 60 minutes before EDEncounter."edTreatmentRoomTimeArrivalTime" ( )
      )

define fluent function "edArrivalTime"(EDEncounter Encounter):
  First("ED Triage and Evaluation Management".location EDLocation
      with [Location] Location
        such that EDLocation.location.references(Location)
          and exists(Location.type LocationType
              where LocationType in "Emergency Department Location"
                or LocationType ~ "Emergency room"
                or LocationType ~ "Emergency trauma unit"
          )
          and start of EDLocation.period is not null
          and(EDLocation.period overlaps EDEncounter.period
              or(EDLocation.period ends 120 minutes or less before start of EDEncounter.period
                  and exists("ED Evaluation and Management" E
                      where E = EDEncounter
                  )
                  and exists("ED Triage" T
                      where exists(T.location TL
                          with [Location] TriageLocation
                            such that TL.location.references(TriageLocation)
                              and exists(TriageLocation.type LocationType
                                  where LocationType in "Emergency Department Location"
                                    or LocationType ~ "Emergency room"
                                    or LocationType ~ "Emergency trauma unit"
                              )
                          where TL.period = EDLocation.period
                      )
                  )
              )
          )
      return start of EDLocation.period
      sort ascending
  )

define fluent function "edDepartureTime"(EDEncounter Encounter):
  Last("ED Triage and Evaluation Management".location EDLocation
      with [Location] Location
        such that EDLocation.location.references(Location)
          and exists(Location.type LocationType
              where LocationType in "Emergency Department Location"
                or LocationType ~ "Emergency room"
                or LocationType ~ "Emergency trauma unit"
          )
          and 
          end of EDLocation.period is not null
          and(EDLocation.period overlaps EDEncounter.period
              or(EDLocation.period ends 120 minutes or less before start of EDEncounter.period
                  and exists("ED Evaluation and Management" E
                      where E = EDEncounter
                  )
                  and exists("ED Triage" T
                      where exists(T.location TL
                          with [Location] TriageLocation
                            such that TL.location.references(TriageLocation)
                              and exists(TriageLocation.type LocationType
                                  where LocationType in "Emergency Department Location"
                                    or LocationType ~ "Emergency room"
                                    or LocationType ~ "Emergency trauma unit"
                              )
                          where TL.period = EDLocation.period
                      )
                  )
              )
          )
      return 
      end of EDLocation.period
      sort ascending
  )

define fluent function "edTreatmentRoomTimeArrivalTime"(EDEncounter Encounter):
  First(EDEncounter.location Location
      with [Location] TreatmentLocation
        such that Location.location.references(TreatmentLocation)
          and TreatmentLocation.type in "Emergency Department Treatment Location"
      where start of Location.period is not null
      return start of Location.period
      sort ascending
  )

define fluent function "TransferDecisionUsingOrder"(EDEncounter Encounter):
  Last([ServiceRequest: "Decision to Transfer"] TransferOrder
      where TransferOrder.authoredOn during EDEncounter.period
        and TransferOrder.intent = 'order'
        and TransferOrder.status in { 'active', 'completed' }
      return TransferOrder.authoredOn
      sort ascending
  )

define fluent function hasPrincipalDiagnosisOf(TheEncounter FHIR.Encounter, diagnosisValueSet System.ValueSet):
  exists ( ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
      where ( ClaimDiagnosis.encounter.references ( TheEncounter )
          or ClaimDiagnosis.serviced during TheEncounter.period
          or ClaimDiagnosis.claim.billablePeriod during TheEncounter.period
      )
        and ( ( ClaimDiagnosis.diagnosis as CodeableConcept ) in diagnosisValueSet
            or exists ( [FHIR.Condition] DxCondition
                where ( ClaimDiagnosis.diagnosis as Reference ).references ( DxCondition )
                  and DxCondition.code in diagnosisValueSet
            )
        )
        and ClaimDiagnosis.diagnosisType.isPrincipalDiagnosis ( )
  )
    or exists ( TheEncounter.diagnosis EncDx
        with [FHIR.Condition] EncDxCondition
          such that EncDx.condition.references ( EncDxCondition )
            and EncDxCondition.code in diagnosisValueSet
        where EncDx.use ~ FHIRCommon."Billing"
          and EncDx.rank = 1
    )

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"