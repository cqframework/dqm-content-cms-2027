library CMS72FHIRSTKAntithromboticDay2 version '1.1.000-proposed'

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
include CQMElements version '0.6.000' called CQMElements // Round 2: added in place of the deprecated CQMCommon (#21)
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
include JCCommon version '8.40.000-proposed' called JC // Round 2: proposed version, was '8.39.000'
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'

valueset "Antithrombotic Therapy for Ischemic Stroke": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1110.62'
valueset "INR": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.213'
valueset "Intravenous or Intraarterial Thrombolytic tPA Therapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.21'
valueset "Medical Reason for Not Providing Treatment": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.473'
valueset "Patient Refusal": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.93'
valueset "Pharmacological Contraindications For Antithrombotic Therapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1110.52'
valueset "Thrombolytic tPA Therapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.226'

code "Status post administration of tPA (rtPA) in a different facility within the last 24 hours prior to admission to current facility": 'Z92.82' from "ICD10CM" display 'Status post administration of tPA (rtPA) in a different facility within the last 24 hours prior to admission to current facility'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  JC."Ischemic Stroke Encounter"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Encounter Less Than Two Days"
    union "Encounter With Comfort Measures During Day Of Or Day After Arrival"
    union "Encounter With Thrombolytic Therapy Given Prior To Arrival Or During Hospitalization"

define "Encounter Less Than Two Days":
  JC."Ischemic Stroke Encounter" IschemicStrokeEncounter
    // Round 2: hospitalizationLengthOfStay() from CQMElements in place of hospitalizationWithObservation().lengthInDays() from the deprecated CQMCommon (#21, #69)
    where IschemicStrokeEncounter.hospitalizationLengthOfStay ( ) < 2

define "Encounter With Comfort Measures During Day Of Or Day After Arrival":
  JC."Ischemic Stroke Encounter" IschemicStrokeEncounter
    with JC."Intervention Comfort Measures" ComfortMeasure
      // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
      such that Coalesce(start of ComfortMeasure.performed.toInterval(), ComfortMeasure.authoredOn) during day of ( start of IschemicStrokeEncounter.hospitalization ( ) ).calendarDayOfOrDayAfter ( )

define "Encounter With Thrombolytic Therapy Given Prior To Arrival Or During Hospitalization":
  "Encounter With Thrombolytic Therapy Medication Or Procedures"
    union "Encounter With Thrombolytic Therapy Prior To Arrival"
    union "Encounter With Thrombolytic Therapy Documented As Already Given"

define "Encounter With Thrombolytic Therapy Medication Or Procedures":
  JC."Ischemic Stroke Encounter" IschemicStrokeEncounter
    with "Thrombolytic Therapy Medication Or Procedures" ThrombolyticTherapy
      // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
      such that ThrombolyticTherapy.effective.toInterval ( ) starts during Interval[start of IschemicStrokeEncounter.hospitalization ( ) - 24 hours, end of IschemicStrokeEncounter.hospitalization ( ) )

define "Thrombolytic Therapy Medication Or Procedures":
  ( ["MedicationAdministration": "Thrombolytic tPA Therapy"] ThrombolyticMedication
      where ThrombolyticMedication.status in { 'in-progress', 'completed' }
      return {
        id: ThrombolyticMedication.id,
        effective: ThrombolyticMedication.effective
      }
  )
    union ( ["Procedure": "Intravenous or Intraarterial Thrombolytic tPA Therapy"] ThrombolyticProcedure
        where ThrombolyticProcedure.status = 'completed'
        return {
          id: ThrombolyticProcedure.id,
          effective: ThrombolyticProcedure.performed
        }
    )

define "Encounter With Thrombolytic Therapy Prior To Arrival":
  JC."Ischemic Stroke Encounter" IschemicStrokeEncounter
    where exists ( IschemicStrokeEncounter.reasonCode ReasonCode
        where ReasonCode ~ "Status post administration of tPA (rtPA) in a different facility within the last 24 hours prior to admission to current facility"
    )
      or exists ( [USQualityCore.ConditionEncounterDiagnosis: "Status post administration of tPA (rtPA) in a different facility within the last 24 hours prior to admission to current facility"] TPAGiven
          where IschemicStrokeEncounter.reasonReference.references ( TPAGiven )
            or TPAGiven.encounter.references ( IschemicStrokeEncounter )
      )

define "Encounter With Thrombolytic Therapy Documented As Already Given":
  JC."Ischemic Stroke Encounter" IschemicStrokeEncounter
    where exists ( [USQualityCore.ConditionProblemsHealthConcerns: "Status post administration of tPA (rtPA) in a different facility within the last 24 hours prior to admission to current facility"] PriorTPA
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
        where PriorTPA.recordedDate during IschemicStrokeEncounter.hospitalization ( )
          and ( PriorTPA.verificationStatus !~ FHIRCommon."refuted"
              and PriorTPA.verificationStatus !~ FHIRCommon."entered-in-error"
          )
    )

define "Numerator":
  "Encounter With Antithrombotic Therapy"

define "Encounter With Antithrombotic Therapy":
  JC."Ischemic Stroke Encounter" IschemicStrokeEncounter
    with ["USQualityCore.MedicationAdministration": "Antithrombotic Therapy for Ischemic Stroke"] Antithrombotic
      such that Antithrombotic.status in { 'in-progress', 'completed' }
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
        and Antithrombotic.effective.toInterval ( ) starts during day of ( start of IschemicStrokeEncounter.hospitalization ( ) ).calendarDayOfOrDayAfter ( )

define "Denominator Exceptions":
  "Encounter With Documented Reason For No Antithrombotic Ordered Or Administered Day Of Or Day After Hospital Arrival"
    union "Encounter With Pharmacological Contraindications For Antithrombotic Therapy Given Day Of Or Day After Hospital Arrival"
    union "Encounter With An INR Greater Than 3.5"

define "Encounter With Documented Reason For No Antithrombotic Ordered Or Administered Day Of Or Day After Hospital Arrival":
  JC."Ischemic Stroke Encounter" IschemicStrokeEncounter
    with "Documented Reason For No Antithrombotic Ordered Or Administered" NoAntithrombotic
      // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
      such that NoAntithrombotic.authoredOn during day of ( start of IschemicStrokeEncounter.hospitalization ( ) ).calendarDayOfOrDayAfter ( )

define "Documented Reason For No Antithrombotic Ordered Or Administered":
  "Reason For Not Ordering Antithrombotic"
    union "Reason For Not Administering Antithrombotic"

define "Reason For Not Administering Antithrombotic":
  ["USQualityCore.MedicationAdministrationNotDone": "Antithrombotic Therapy for Ischemic Stroke"] MedicationAdm
    where ( MedicationAdm.statusReason in "Medical Reason for Not Providing Treatment"
        or MedicationAdm.statusReason in "Patient Refusal"
    )
    return {
      id: MedicationAdm.id,
      authoredOn: MedicationAdm.effective
    }

define "Reason For Not Ordering Antithrombotic":
  ( ["USQualityCore.MedicationNotRequested": "Antithrombotic Therapy for Ischemic Stroke"] NoAntithromboticOrder
      where ( NoAntithromboticOrder.reasonCode in "Medical Reason for Not Providing Treatment"
          or NoAntithromboticOrder.reasonCode in "Patient Refusal"
      )
        and NoAntithromboticOrder.status in { 'active', 'completed' }
        and NoAntithromboticOrder.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }
      return {
        id: NoAntithromboticOrder.id,
        authoredOn: NoAntithromboticOrder.authoredOn
      }
  )
    union ( ["USQualityCore.MedicationRequest": "Antithrombotic Therapy for Ischemic Stroke"] MedReqAntithrombotic
        with ["USQualityCore.TaskRejected"] TaskReject
          such that TaskReject.focus.references ( MedReqAntithrombotic )
            and ( TaskReject.statusReason in "Medical Reason for Not Providing Treatment"
                or TaskReject.statusReason in "Patient Refusal"
            )
            and ( MedReqAntithrombotic.status in { 'active', 'completed' }
                and TaskReject.code ~ FHIRCommon."Fulfill"
            )
        return {
          id: MedReqAntithrombotic.id,
          authoredOn: MedReqAntithrombotic.authoredOn
        }
    )

define "Encounter With Pharmacological Contraindications For Antithrombotic Therapy Given Day Of Or Day After Hospital Arrival":
  JC."Ischemic Stroke Encounter" IschemicStrokeEncounter
    with ["USQualityCore.MedicationAdministration": "Pharmacological Contraindications For Antithrombotic Therapy"] PharmacologicalContraindications
      such that PharmacologicalContraindications.status in { 'in-progress', 'completed' }
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
        and PharmacologicalContraindications.effective.toInterval ( ) starts during day of ( start of IschemicStrokeEncounter.hospitalization ( ) ).calendarDayOfOrDayAfter ( )

define "Encounter With An INR Greater Than 3.5":
  JC."Ischemic Stroke Encounter" IschemicStrokeEncounter
    with ["USQualityCore.LaboratoryResultObservation": "INR"] INR
      such that INR.value as Quantity > 3.5
        and INR.status in { 'final', 'amended', 'corrected' }
        // Round 2: hospitalization() from CQMElements in place of hospitalizationWithObservation() from the deprecated CQMCommon (#21, #69)
        and INR.issued during day of ( start of IschemicStrokeEncounter.hospitalization ( ) ).calendarDayOfOrDayAfter ( )

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"