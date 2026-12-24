library CMS0177FHIRChildMDDSuicideAssmt version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.001'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0-ballot' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0-ballot' called USCoreElements
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)
include Status version '2.1.000' called Status

codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "Group Psychotherapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1187'
valueset "Major Depressive Disorder Active": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1491'
valueset "Office Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1001'
valueset "Outpatient Consultation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1008'
valueset "Psych Visit Diagnostic Evaluation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1492'
valueset "Psych Visit for Family Psychotherapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1018'
valueset "Psych Visit Psychotherapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1496'
valueset "Psychoanalysis": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1141'
valueset "Telephone Visits": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1080'

code "Suicide risk assessment (procedure)": '225337009' from "SNOMEDCT" display 'Suicide risk assessment (procedure)'

parameter "Measurement Period" Interval<DateTime>default Interval[@2028-01-01T00:00:00.000Z, @2029-01-01T00:00:00.000Z )

context Patient

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define "Initial Population":
  "Major Depressive Disorder Encounter" MDDEncounter
    where "AgeInYearsAt"(date from start of "Measurement Period") >= 6
      and "AgeInYearsAt"(date from start of "Measurement Period") <= 16

define "Denominator":
  "Initial Population"

define "Numerator":
  "Major Depressive Disorder Encounter" MDDEncounter
    with [USQualityCore.Procedure: "Suicide risk assessment (procedure)"] SuicideRiskAssessment
      such that SuicideRiskAssessment.status = 'completed'
        and SuicideRiskAssessment.performed.toInterval ( ) during MDDEncounter.period

define "Major Depressive Disorder Encounter":
  "Encounter With Condition Major Depressive Disorder"
    union "Encounter With Reason Major Depressive Disorder"

define "Encounter With Condition Major Depressive Disorder":
  ( [USQualityCore.Encounter: "Office Visit"]
    union [USQualityCore.Encounter: "Outpatient Consultation"]
    union [USQualityCore.Encounter: "Psych Visit Diagnostic Evaluation"]
    union [USQualityCore.Encounter: "Psych Visit for Family Psychotherapy"]
    union [USQualityCore.Encounter: "Psych Visit Psychotherapy"]
    union [USQualityCore.Encounter: "Psychoanalysis"]
    union [USQualityCore.Encounter: "Group Psychotherapy"]
    union [USQualityCore.Encounter: "Telephone Visits"] ) ValidEncounter
    where ValidEncounter.status = 'finished'
      and ValidEncounter.period during day of "Measurement Period"
      // Original:
      // and exists ( ( [USQualityCore.ConditionProblemsHealthConcerns: "Major Depressive Disorder Active"] MDDConditionProb
      //       where ValidEncounter.reasonReference.references ( MDDConditionProb )
      //   )
      //     union ( [USQualityCore.ConditionEncounterDiagnosis: "Major Depressive Disorder Active"] MDDEncDx
      //         where ValidEncounter.reasonReference.references ( MDDEncDx )
      //     )
      // )
      
      
      
      
      
      
      
      
      and exists ( [FHIR.Condition: "Major Depressive Disorder Active"] MDDCondition
          where ValidEncounter.reasonReference.references ( MDDCondition )
            or ValidEncounter.diagnosis.condition.references ( MDDCondition )
      )

define "Encounter With Reason Major Depressive Disorder":
  ( [USQualityCore.Encounter: "Office Visit"]
    union [USQualityCore.Encounter: "Outpatient Consultation"]
    union [USQualityCore.Encounter: "Psych Visit Diagnostic Evaluation"]
    union [USQualityCore.Encounter: "Psych Visit for Family Psychotherapy"]
    union [USQualityCore.Encounter: "Psych Visit Psychotherapy"]
    union [USQualityCore.Encounter: "Psychoanalysis"]
    union [USQualityCore.Encounter: "Group Psychotherapy"]
    union [USQualityCore.Encounter: "Telephone Visits"] ) ValidEncounter
    where ValidEncounter.status = 'finished'
      and ValidEncounter.period during day of "Measurement Period"
      and ValidEncounter.reasonCode in "Major Depressive Disorder Active"