library CMS1317AdvancedCarePlanningFHIR version '0.6.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '0.5.000'. The version has been incremented to '0.6.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMElements version '0.6.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)

codesystem "CPT": 'http://www.ama-assn.org/go/cpt'
codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "Advance Care Planning Documentation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1170.45'
valueset "Advance Directive Documentation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1170.43'
valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'
valueset "Ethnicity": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.837'
valueset "Federal Administrative Sex": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1021.121'
valueset "Healthcare Agent and Power of Attorney Documentation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1170.42'
valueset "Payer Type": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.3591'
valueset "Portable Medical Order Documentation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1170.48'
valueset "Race": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.836'

code "Do not resuscitate": 'Z66' from "ICD10CM" display 'Do not resuscitate'
code "Goals, preferences, and priorities for medical treatment": '75773-2' from "LOINC" display 'Goals, preferences, and priorities for medical treatment'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  exists "Adult Inpatient Encounters During Measurement Period"

define "Adult Inpatient Encounters During Measurement Period":
  ( CQMElements."Hospitalization Encounters" ( CQMElements."Inpatient Encounter"
    union CQMElements."Emergency Department Encounter"
    union CQMElements."Outpatient Surgery Encounter" ) ) Hospitalization
    where Hospitalization.type in CQMConcepts."Encounter Inpatient"
      and Patient.ageInYearsAt ( start of "Measurement Period" ) >= 18
      and Hospitalization.status = 'finished'
      and Hospitalization.period ends during day of "Measurement Period"

define "Denominator":
  "Initial Population"

define "Numerator":
  if "Has Advance Care Plan Document Before End Of Encounter" then true 
    else "Has Discussion Of Advance Care Goals Preferences And Priorities With Decision During Encounter"
    or "Has Do Not Resuscitate Order During Encounter"

define "Has Advance Care Plan Document Before End Of Encounter":
  exists ( ( [USQualityCore.Procedure: "Advance Directive Documentation"]
      union [USQualityCore.Procedure: "Healthcare Agent and Power of Attorney Documentation"]
      union [USQualityCore.Procedure: "Portable Medical Order Documentation"] ) ACPDocumentPx
      with "Adult Inpatient Encounters During Measurement Period" InpatientEncounter
        such that Coalesce(start of ACPDocumentPx.performed.toInterval(), FHIRHelpers.ToDateTime(ACPDocumentPx.recorded())) before end of InpatientEncounter.period
          and ACPDocumentPx.status = 'completed'
  )
    or exists ( ( [USQualityCore.ServiceRequest: "Advance Directive Documentation"]
        union [USQualityCore.ServiceRequest: "Healthcare Agent and Power of Attorney Documentation"]
        union [USQualityCore.ServiceRequest: "Portable Medical Order Documentation"] ) ACPDocumentOrder
        with "Adult Inpatient Encounters During Measurement Period" InpatientEncounter
          such that ACPDocumentOrder.authoredOn.toInterval ( ) before end of InpatientEncounter.period
            and ACPDocumentOrder.status = 'completed'
            and ACPDocumentOrder.intent = 'order'
    )

define "Has Discussion Of Advance Care Goals Preferences And Priorities With Decision During Encounter":
  exists ( ( [USQualityCore.Procedure: "Advance Care Planning Documentation"]
      union [USQualityCore.Procedure: "Goals, preferences, and priorities for medical treatment"] ) ACPDiscussionProcedure
      with "Adult Inpatient Encounters During Measurement Period" InpatientEncounter
        such that Coalesce(start of ACPDiscussionProcedure.performed.toInterval(), FHIRHelpers.ToDateTime(ACPDiscussionProcedure.recorded())) during day of InpatientEncounter.period
          and ACPDiscussionProcedure.status = 'completed'
  )
    or exists ( ( [USQualityCore.ObservationScreeningAssessment: "Advance Care Planning Documentation"]
        union [USQualityCore.ObservationScreeningAssessment: "Goals, preferences, and priorities for medical treatment"] ) ACPDiscussionAssessment
        with "Adult Inpatient Encounters During Measurement Period" InpatientEncounter
          such that Coalesce(start of ACPDiscussionAssessment.effective.toInterval(), FHIRHelpers.ToDateTime(ACPDiscussionAssessment.issued)) during day of InpatientEncounter.period
            and ACPDiscussionAssessment.status in { 'final', 'amended', 'corrected' }
    )

define "Has Do Not Resuscitate Order During Encounter":
  exists ( [USQualityCore.ServiceRequest: "Do not resuscitate"] DoNotResuscitate
      with "Adult Inpatient Encounters During Measurement Period" EncounterInpatient
        such that DoNotResuscitate.authoredOn during day of EncounterInpatient.period
          and DoNotResuscitate.status = 'completed'
          and DoNotResuscitate.intent = 'order'
  )

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."Federal Administrative Sex"