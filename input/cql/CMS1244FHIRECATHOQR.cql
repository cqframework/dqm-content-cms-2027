library CMS1244FHIRECATHOQR version '1.1.000-proposed'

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
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "RoleCode": 'http://terminology.hl7.org/CodeSystem/v3-RoleCode'

valueset "Admit Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1111.164'
valueset "Mental Health Diagnosis without Substance Use Disorders": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1046.285'
valueset "Decision to Admit to Hospital Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.294'
valueset "Emergency Department Evaluation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1111.163'
valueset "Emergency Department Evaluation and Management Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1010'
valueset "Emergency Department Location": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1046.284'
valueset "Emergency Department Treatment Location": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1046.278'
valueset "Observation Services": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1111.143'
valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'
valueset "Triage": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1046.279'

code "Patient bed assigned (finding)": '5751000175101' from "SNOMEDCT" display 'Patient bed assigned (finding)'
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

define "Admitted To Inpatient 240 Minutes Before Departure":
  "ED Encounters With Inpatient Stays" EDEncounterInpatient
    where EDEncounterInpatient.holdingInEDAfterAdmission ( ) more than 240 minutes before EDEncounterInpatient.edDepartureTime ( )

define "Boarded Time Greater Than 240 Minutes":
  "Decision to Admit Encounter Order"
    union "Decision to Admit Using Assessment"
    union "Time Of Admit Order Or Bed Assignment To Departure Greater Than 240 Minutes"
    union "Admitted To Inpatient 240 Minutes Before Departure"

define "Boarded Time Greater Than 240 Minutes and No Observation Stay":
  ( "Boarded Time Greater Than 240 Minutes" Boarding
      where not exists ( "ED Observation Status" EDObs
          where EDObs.period overlaps Interval[start of Boarding.period, end of Boarding.period + 60 minutes]
      )
  )

define "ED Encounters With Inpatient Stays":
  "Denominator" EDEncounter
    with "Inpatient Encounter" Inpatient
      such that start of Inpatient.period during Interval[start of EDEncounter.period, end of EDEncounter.period + 1 day]

define "Decision to Admit Encounter Order":
  "ED Encounters With Inpatient Stays" EDEncounterInpatient
    where EDEncounterInpatient.admitDecisionUsingEncounterOrder ( ) more than 240 minutes before EDEncounterInpatient.edDepartureTime ( )

define "Decision to Admit Using Assessment":
  "ED Encounters With Inpatient Stays" EDEncounterInpatient
    where EDEncounterInpatient.admitDecisionUsingAssessment ( ) more than 240 minutes before EDEncounterInpatient.edDepartureTime ( )

define "ED Arrival Left Without Being Seen":
  "Denominator" EDEncounter
    where EDEncounter.hospitalization.dischargeDisposition ~ "Patient left without being seen (finding)"

define "ED Evaluation and Management":
  [USQualityCore.Encounter: "Emergency Department Evaluation and Management Visit"] EDEvalManagementVisit
    where EDEvalManagementVisit.period ends during day of "Measurement Period"

define "ED Encounter or Triage of Patients 18 Years and Older":
  "Denominator" EDEncounter
    where AgeInYearsAt(date from start of "Measurement Period") >= 18

define "ED Encounter or Triage of Patients Less Than 18 Years":
  "Denominator" EDEncounter
    where AgeInYearsAt(date from start of "Measurement Period") < 18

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
    with "Denominator" EDEncounter
      such that EDObsEncounter.period overlaps Interval[start of EDEncounter.period, end of EDEncounter.period + 60 minutes]
        and start of EDObsEncounter.period > start of EDEncounter.period

define "ED Triage":
  [USQualityCore.Encounter: "Triage"] EDTriage
    where EDTriage.period ends during day of "Measurement Period"

define "ED Triage Excluding Those Overlaps With ED Encounters":
  "ED Triage" EDTriageinMP
    where not exists ( "ED Evaluation and Management" EDEvalManagementInMP
        where ( ( EDTriageinMP.period overlaps EDEvalManagementInMP.period )
            or ( EDTriageinMP.period ends 120 minutes or less before start of EDEvalManagementInMP.period )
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

define "Time Of Admit Order Or Bed Assignment To Departure Greater Than 240 Minutes":
  "ED Encounters With Inpatient Stays" EDEncounterInpatient
    where EDEncounterInpatient.admitInpatientOrBedAssignmentEncounterOrder ( ) more than 240 minutes before EDEncounterInpatient.edDepartureTime ( )

define "Time To Treatment Room Missing Or Greater Than 60 Minutes":
  "Denominator" EDEncounter
    where EDEncounter."edArrivalTime" ( ) is not null
      and ( EDEncounter."edTreatmentRoomTimeArrivalTime" ( ) is null
          or EDEncounter."edArrivalTime" ( ) more than 60 minutes before EDEncounter."edTreatmentRoomTimeArrivalTime" ( )
      )

define "Assessment In ED":
  ["ObservationClinicalResult": "Emergency Department Evaluation"]
    union ["SimpleObservation": "Emergency Department Evaluation"] ObsInED
      where ObsInED.value as FHIR.CodeableConcept in "Admit Inpatient"

define fluent function "admitDecisionUsingAssessment"(EDEncounterInpatient Encounter):
  First("Assessment In ED" EDEvaluation
      where EDEvaluation.effective.toInterval() starts during EDEncounterInpatient.period
        and EDEvaluation.status in { 'final', 'amended', 'corrected' }
      return start of EDEvaluation.effective.toInterval()
      sort ascending
  )

define "ED To Inpatient Order":
  [ServiceRequest: "Decision to Admit to Hospital Inpatient"]

define fluent function "admitDecisionUsingEncounterOrder"(EDEncounterInpatient Encounter):
  First("ED To Inpatient Order" AdmitOrder
      where AdmitOrder.authoredOn during EDEncounterInpatient.period
      return AdmitOrder.authoredOn
      sort ascending
  )

define "Inpatient Encounter":
  [USQualityCore.Encounter: "Encounter Inpatient"] IP
    where start of IP.period during Interval[start of "Measurement Period", end of "Measurement Period" + 1 day]

define "Inpatient Or Bed Assignment Encounter Order":
  ( [ServiceRequest: "Encounter Inpatient"]
      union [ServiceRequest: "Patient bed assigned (finding)"]
  )

define fluent function "admitInpatientOrBedAssignmentEncounterOrder"(Encounter Encounter):
  First(("Inpatient Or Bed Assignment Encounter Order") AdmitInpatientOrder
      where AdmitInpatientOrder.authoredOn during Encounter.period
      return AdmitInpatientOrder.authoredOn
      sort ascending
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

define fluent function holdingInEDAfterAdmission(EDEncounterInpatient Encounter):
  First("Inpatient Encounter" AdmittedInpatient
      where start of AdmittedInpatient.period during EDEncounterInpatient.period
      return start of AdmittedInpatient.period
      sort ascending
  )

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"