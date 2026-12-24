library CMS0996AptTxforSTEMIinED version '2.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '2.0.001'. The version has been incremented to '2.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMCumulativeMedicationDuration version '0.2.000' called CMD // Round 2: in place of hl7.fhir.us.cql.CumulativeMedicationDuration version '2.0.0' (#21)
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
include CQMElements version '0.6.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.6.000' called CQMInferences // Round 2: was version '0.5.000' (#21)
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)
include Status version '2.1.000' called Status

codesystem "LOINC": 'http://loinc.org'
codesystem "HSLOC": 'https://www.cdc.gov/nhsn/cdaportal/terminology/codesystem/hsloc.html'
codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "ActCode": 'http://terminology.hl7.org/CodeSystem/v3-ActCode'
codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "RoleCode": 'http://terminology.hl7.org/CodeSystem/v3-RoleCode'

valueset "Active Bleeding or Bleeding Diathesis, Excluding Menses": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4036'
valueset "Active Peptic Ulcer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4031'
valueset "Thrombolytics Adverse Event": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1170.6'
valueset "Allergy to thrombolytics": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1170.5'
valueset "Oral Anticoagulant Medications": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4045'
valueset "Aortic Dissection or Ruptured Aortic Aneurysm": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4028'
valueset "Cardiopulmonary Emergency": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4048'
valueset "Cerebral Vascular Lesion": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4025'
valueset "Closed Head and Facial Trauma": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4026'
valueset "Dementia and Related Intracranial Pathologies": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4043'
valueset "Discharge To Acute Care Facility": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.87'
valueset "Emergency Department Evaluation and Management Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1010'
valueset "Emergency Department Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.292'
valueset "Endotracheal Intubation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.69'
valueset "Thrombolytic Therapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4019'
valueset "Intracranial or Intraspinal surgery": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1170.2'
valueset "Ischemic Stroke": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.247'
valueset "Major Surgical Procedure": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4056'
valueset "Malignant Intracranial Neoplasm Group": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1170.3'
valueset "Mechanical Circulatory Assist Device": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4052'
valueset "Neurologic Impairment": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.114.12.1012'
valueset "Patient Expired": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.309'
valueset "Percutaneous Coronary Intervention": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.2000.5'
valueset "STEMI": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.4017'
valueset "Thrombolytic Therapy Allergen": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1170.4'
valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'
valueset "Hospice Care Ambulatory": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1584'
valueset "Hospice Diagnosis": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.1165'
valueset "Hospice Encounter": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.1003'
valueset "Patient Refusal": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.93'
valueset "Left Against Medical Advice": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.308'
valueset "Drug Intervention Not Indicated/Contraindicated": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1282.1'
valueset "Procedure Not Indicated/Contraindicated": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1282.2'

code "EMER": 'EMER' from "ActCode" display 'emergency'
code "Status post administration of tPA (rtPA) in a different facility within the last 24 hours prior to admission to current facility": 'Z92.82' from "ICD10CM" display 'Status post administration of tPA (rtPA) in a different facility within the last 24 hours prior to admission to current facility'
code "Angina pectoris with documented spasm": 'I20.1' from "ICD10CM" display 'Angina pectoris with documented spasm'
code "Long term (current) use of anticoagulants": 'Z79.01' from "ICD10CM" display 'Long term (current) use of anticoagulants'
code "Takotsubo cardiomyopathy (disorder)": '441541008' from "SNOMEDCT" display 'Takotsubo cardiomyopathy (disorder)'
code "Takotsubo syndrome": 'I51.81' from "ICD10CM" display 'Takotsubo syndrome'
code "Ventricular aneurysm due to and following acute myocardial infarction (disorder)": '723858002' from "SNOMEDCT" display 'Ventricular aneurysm due to and following acute myocardial infarction (disorder)'
code "Aneurysm of heart": 'I25.3' from "ICD10CM" display 'Aneurysm of heart'
code "Discharge to healthcare facility for hospice care (procedure)": '428371000124100' from "SNOMEDCT" display 'Discharge to healthcare facility for hospice care (procedure)'
code "Discharge to home for hospice care (procedure)": '428361000124107' from "SNOMEDCT" display 'Discharge to home for hospice care (procedure)'
code "Hospice care [Minimum Data Set]": '45755-6' from "LOINC" display 'Hospice care [Minimum Data Set]'
code "Yes (qualifier value)": '373066001' from "SNOMEDCT" display 'Yes (qualifier value)'
code "Emergency room": 'ER' from "RoleCode" display 'Emergency room'
code "Emergency trauma unit": 'ETU' from "RoleCode" display 'Emergency trauma unit'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "ED Encounter with STEMI Diagnosis"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "ED Encounters With Active Conditions Starting Or Recorded Before End Of ED Encounter"
    union "ED Encounters With Known Adverse Effect To Thrombolytic Medications"
    union "ED Encounters With Active Exclusion Diagnosis At Start"
    union "ED Encounters With Active Use Of Anticoagulants"
    union "ED Encounters With Exclusion Diagnosis Starting 24 Hours Or Less Before Start Of Or During ED Encounter"
    union "ED Encounters With Major Surgical Procedure Starting 21 Days Or Less Before Start Of Or During ED Encounter"
    union "ED Encounters With Intubation Or Mechanical Circulatory Assist Device Placement Or Removal Procedure Starting 24 Hours Or Less Before Start Of Or During ED Encounter"
    union "ED Encounters With Active Exclusion Diagnosis Starting 90 Days Or Less Before Start Of Or At Start Of ED Encounter"
    union "ED Encounters With Intracranial Or Intraspinal Procedure Starting 90 Days Or Less Before Start Of Or At Start Of ED Encounter"
    union "ED Encounters With Discharge Disposition As Patient Expired Or LAMA"
    union "ED Encounters With Hospice Services In The 6 Months Before Start Of ED Encounter Or Active Hospice Status At Start Of ED Encounter"

define "Denominator Exceptions":
  "ED Encounters With Thrombolytic Therapy Received In Another Facility 24 Hours Or Less Prior To Start Of ED Encounter"
    union "ED Encounters Where Patient Received Thrombolytic Therapy 24 Hours Or Less Prior To Start Of ED Encounter"
    union "ED Encounters With A Documented Reason For No PCI Performed"
    union "ED Encounters With A Documented Reason For Not Administering Thrombolytic Therapy"

define "Numerator":
  "ED Encounters With Thrombolytic Therapy Administration Within 30 Minutes Of Arrival"
    union "ED Encounters With PCI Within 90 Minutes Of Arrival"
    union "ED Encounters With Discharge To Acute Care Facility Occurring Within 45 Minutes Of Arrival"

define "ED Encounters With Active Exclusion Diagnosis At Start":
  "ED Encounter with STEMI Diagnosis" EDwithSTEMI
    with ( ( ["USQualityCore.ConditionProblemsHealthConcerns": "Active Bleeding or Bleeding Diathesis, Excluding Menses"]
        union ["USQualityCore.ConditionProblemsHealthConcerns": "Malignant Intracranial Neoplasm Group"]
        union ["USQualityCore.ConditionProblemsHealthConcerns": "Cerebral Vascular Lesion"]
    ).verified ( ) ) ActiveExclusionDxAtStart
      such that ActiveExclusionDxAtStart.prevalenceInterval ( ) overlaps before ( EDwithSTEMI.period )

define "ED Encounters With Active Exclusion Diagnosis Starting 90 Days Or Less Before Start Of Or At Start Of ED Encounter":
  "ED Encounter with STEMI Diagnosis" EDwSTEMI
    with ( ( ["USQualityCore.ConditionProblemsHealthConcerns": "Ischemic Stroke"]
        union ["USQualityCore.ConditionProblemsHealthConcerns": "Closed Head and Facial Trauma"]
        union ["USQualityCore.ConditionProblemsHealthConcerns": "Active Peptic Ulcer"]
    ).verified ( ) ) ExclusionDx90DaysOrLess
      such that ExclusionDx90DaysOrLess.prevalenceInterval ( ) starts during Interval[start of ( EDwSTEMI.period ) - 90 days, start of ( EDwSTEMI.period )]

define "ED Encounters With Active Oral Anticoagulant Medication At The Start Or Within 90 Days Or Less Before ED Encounter":
  "ED Encounter with STEMI Diagnosis" EDwithSTEMI
    where exists ( [USQualityCore.MedicationRequest: "Oral Anticoagulant Medications"] OralAnticoagulant
        where OralAnticoagulant.status in { 'active', 'completed' }
          and OralAnticoagulant.intent = 'order'
          and ( OralAnticoagulant.authoredOn 90 days or less on or before start of EDwithSTEMI.period
              // Round 2: CQMCumulativeMedicationDuration has only the fluent medicationRequestPeriod() (#21)
              or ( OralAnticoagulant.medicationRequestPeriod ( ) is not null
                  and start of EDwithSTEMI.period during OralAnticoagulant.medicationRequestPeriod ( )
              )
          )
    )
      or exists ( [USQualityCore.MedicationStatement: "Oral Anticoagulant Medications"] OralAnticoagulantStatement
          where OralAnticoagulantStatement.status in { 'active', 'completed' }
            and ( OralAnticoagulantStatement.dateAsserted 90 days or less on or before start of EDwithSTEMI.period
                or ( OralAnticoagulantStatement.effective.toInterval ( ) is not null
                    and start of EDwithSTEMI.period during OralAnticoagulantStatement.effective.toInterval ( )
                )
            )
      )

define "ED Encounters With Active Long Term Use Of Anticoagulants":
  "ED Encounter with STEMI Diagnosis" EDwithSTEMI
    with ( ( ( [USQualityCore.ConditionProblemsHealthConcerns: "Long term (current) use of anticoagulants"] ProblemDx
          return ProblemDx as Condition
      )
        union ( [USQualityCore.ConditionEncounterDiagnosis: "Long term (current) use of anticoagulants"] EncounterDx
            return EncounterDx as Condition
        )
    ).verified ( ) ) LongTermAnticoagulantDx
      such that start of LongTermAnticoagulantDx.prevalenceInterval ( ) is not null
        and start of EDwithSTEMI.period during LongTermAnticoagulantDx.prevalenceInterval ( )

define "ED Encounters With Active Use Of Anticoagulants":
  "ED Encounters With Active Oral Anticoagulant Medication At The Start Or Within 90 Days Or Less Before ED Encounter"
    union "ED Encounters With Active Long Term Use Of Anticoagulants"

define "ED Encounters With Known Adverse Effect To Thrombolytic Medications":
  "ED Encounter with STEMI Diagnosis" EDwSTEMI
    with [USQualityCore.AdverseEvent: "Thrombolytics Adverse Event"] ThrombolyticAdverseEvent
      such that Coalesce(ThrombolyticAdverseEvent.date, ThrombolyticAdverseEvent.detected, ThrombolyticAdverseEvent.recordedDate) before end of ( EDwSTEMI.period )
        and ThrombolyticAdverseEvent.actuality = 'actual'

define "ED Encounters With Active Conditions Starting Or Recorded Before End Of ED Encounter":
  "ED Encounter with STEMI Diagnosis" EDwSTEMI
    where exists ( [USQualityCore.AllergyIntolerance: "Thrombolytic Therapy Allergen"] ThrombolyticAllergy
        where ThrombolyticAllergy.clinicalStatus ~ FHIRCommon."allergy-active"
          and ( ThrombolyticAllergy.verificationStatus is not null implies ( ThrombolyticAllergy.verificationStatus ~ FHIRCommon."allergy-confirmed"
                or ThrombolyticAllergy.verificationStatus ~ FHIRCommon."allergy-unconfirmed"
            )
          )
          and ThrombolyticAllergy.relevantPeriod ( ) overlaps EDwSTEMI.period
    )
      or exists ( ( ( ( [USQualityCore.ConditionProblemsHealthConcerns: "Dementia and Related Intracranial Pathologies"] )
            union ( [FHIR.Condition: "Allergy to thrombolytics"] )
        ).verified ( ) ) ActiveExclusionDx
          where ActiveExclusionDx.relevantPeriod ( ) overlaps EDwSTEMI.period
      )

define "ED Encounters With Discharge To Acute Care Facility Occurring Within 45 Minutes Of Arrival":
  "ED Encounter with STEMI Diagnosis" EDwithSTEMI
    where EDwithSTEMI.LatestEDDepartTime ( ) 45 minutes or less after EDwithSTEMI.EarliestEDArrivalTime ( )
      and EDwithSTEMI.hospitalization.dischargeDisposition in "Discharge To Acute Care Facility"

define "ED Encounter During MP":
  ["USQualityCore.Encounter": class ~ "EMER"] EDEncounter
    where EDEncounter.type in "Emergency Department Evaluation and Management Visit"
      and EDEncounter.period ends during day of "Measurement Period"
      and EDEncounter.status = 'finished'
      and AgeInYearsAt(date from start of(EDEncounter.period)) >= 18

define "ED Encounter with STEMI Diagnosis":
  "ED Encounter During MP" EDEncounterinMP
    where exists ( EDEncounterinMP.reasonCode RsnSTEMI
        where RsnSTEMI in "STEMI"
    )
      or exists ( ( ( [USQualityCore.ConditionProblemsHealthConcerns: "STEMI"] ).verified ( ) ) DxSTEMIProblem
          where DxSTEMIProblem.prevalenceInterval ( ) starts during EDEncounterinMP.period
      )
      or exists ( ( ( [USQualityCore.ConditionEncounterDiagnosis: "STEMI"] ).verified ( ) ) DxSTEMIEncounter
          where DxSTEMIEncounter.isReasonForVisit ( EDEncounterinMP )
            or DxSTEMIEncounter.encounter.references ( EDEncounterinMP )
            or DxSTEMIEncounter.prevalenceInterval ( ) starts during EDEncounterinMP.period
      )

define "ED Encounters With Discharge Disposition As Patient Expired Or LAMA":
  "ED Encounter with STEMI Diagnosis" EDwithSTEMI
    where EDwithSTEMI.hospitalization.dischargeDisposition in "Patient Expired"
      or EDwithSTEMI.hospitalization.dischargeDisposition in "Left Against Medical Advice"

define "ED Encounters With Hospice Services In The 6 Months Before Start Of ED Encounter Or Active Hospice Status At Start Of ED Encounter":
  from
    "ED Encounter with STEMI Diagnosis" EDwSTEMI
    let SixMonthsBeforeToStartOfSTEMI: Interval[start of ( EDwSTEMI.period ) - 6 months, start of ( EDwSTEMI.period )]
    where ( exists ( ( ( [USQualityCore.Encounter: "Encounter Inpatient"] ).isEncounterPerformed ( ) ) InpatientEncounter
          where ( InpatientEncounter.hospitalization.dischargeDisposition ~ "Discharge to home for hospice care (procedure)"
              or InpatientEncounter.hospitalization.dischargeDisposition ~ "Discharge to healthcare facility for hospice care (procedure)"
          )
            and InpatientEncounter.period starts before or on start of ( EDwSTEMI.period )
            and InpatientEncounter.period overlaps SixMonthsBeforeToStartOfSTEMI
      )
        or exists ( ( ( [USQualityCore.Encounter: "Hospice Encounter"] ).isEncounterPerformed ( ) ) HospiceEncounter
            where HospiceEncounter.period starts before or on start of ( EDwSTEMI.period )
              and ( HospiceEncounter.period overlaps SixMonthsBeforeToStartOfSTEMI )
        )
        or exists ( ( ( [USQualityCore.ObservationScreeningAssessment: "Hospice care [Minimum Data Set]"] ).isAssessmentPerformed ( ) ) HospiceAssessment
            where ( HospiceAssessment as ObservationScreeningAssessment ).value ~ "Yes (qualifier value)"
              and HospiceAssessment.effective.toInterval ( ) starts before or on start of ( EDwSTEMI.period )
              and ( HospiceAssessment.effective.toInterval ( ) overlaps SixMonthsBeforeToStartOfSTEMI )
        )
        or exists ( ( ( [USQualityCore.ServiceRequest: "Hospice Care Ambulatory"] ).isInterventionOrder ( ) ) HospiceOrder
            where HospiceOrder.authoredOn during SixMonthsBeforeToStartOfSTEMI
        )
        or exists ( ( ( [USQualityCore.Procedure: "Hospice Care Ambulatory"] ).isInterventionPerformed ( ) ) HospicePerformed
            where HospicePerformed.performed.toInterval ( ) starts before or on start of ( EDwSTEMI.period )
              and ( HospicePerformed.performed.toInterval ( ) overlaps SixMonthsBeforeToStartOfSTEMI )
        )
        or exists ( ( ( [USQualityCore.ConditionProblemsHealthConcerns: "Hospice Diagnosis"] ).verified ( ) ) HospiceCareDiagnosis
            where HospiceCareDiagnosis.prevalenceInterval ( ) overlaps ( EDwSTEMI.period )
        )
    )

define "ED Encounters With Exclusion Diagnosis Starting 24 Hours Or Less Before Start Of Or During ED Encounter":
  "ED Encounter with STEMI Diagnosis" EDwithSTEMI
    with ( ( ["USQualityCore.ConditionProblemsHealthConcerns": "Aortic Dissection or Ruptured Aortic Aneurysm"]
        union ["USQualityCore.ConditionProblemsHealthConcerns": "Angina pectoris with documented spasm"]
        union ["USQualityCore.ConditionProblemsHealthConcerns": "Aneurysm of heart"]
        union ["USQualityCore.ConditionProblemsHealthConcerns": "Cardiopulmonary Emergency"]
        union ["USQualityCore.ConditionProblemsHealthConcerns": "Neurologic Impairment"]
        union ["USQualityCore.ConditionProblemsHealthConcerns": "Takotsubo cardiomyopathy (disorder)"]
        union ["USQualityCore.ConditionProblemsHealthConcerns": "Takotsubo syndrome"]
        union ["USQualityCore.ConditionProblemsHealthConcerns": "Ventricular aneurysm due to and following acute myocardial infarction (disorder)"]
    ).verified ( ) ) ExclusionDiagnosis
      such that ( ( ExclusionDiagnosis.prevalenceInterval ( ) starts during EDwithSTEMI.period )
          or ( ExclusionDiagnosis.prevalenceInterval ( ) starts 24 hours or less before start of EDwithSTEMI.period )
      )

define "ED Encounters With Thrombolytic Therapy Received In Another Facility 24 Hours Or Less Prior To Start Of ED Encounter":
  "ED Encounter with STEMI Diagnosis" EDwithSTEMI
    with ( ( ( [USQualityCore.ConditionProblemsHealthConcerns: "Status post administration of tPA (rtPA) in a different facility within the last 24 hours prior to admission to current facility"] ProblemDx
          return ProblemDx as Condition
      )
        union ( [USQualityCore.ConditionEncounterDiagnosis: "Status post administration of tPA (rtPA) in a different facility within the last 24 hours prior to admission to current facility"] EncounterDx
            return EncounterDx as Condition
        )
    ).verified ( ) ) TPA
      such that TPA.prevalenceInterval ( ) starts during EDwithSTEMI.period

define "ED Encounters Where Patient Received Thrombolytic Therapy 24 Hours Or Less Prior To Start Of ED Encounter":
  from
    "ED Encounter with STEMI Diagnosis" EDwSTEMI,
    [USQualityCore.MedicationAdministration: "Thrombolytic Therapy"] ThrombolyticBefore
    let ThrombolyticBeforeTime: ThrombolyticBefore.effective.toInterval ( )
    where ThrombolyticBeforeTime starts 24 hours or less before start of EDwSTEMI.period
    return EDwSTEMI

define "ED Encounters With A Documented Reason For No PCI Performed":
  "ED Encounter with STEMI Diagnosis" EDwSTEMI
    with [USQualityCore.ProcedureNotDone: "Percutaneous Coronary Intervention"] PCINotDone
      such that ( PCINotDone.statusReason in "Patient Refusal"
          or PCINotDone.statusReason in "Procedure Not Indicated/Contraindicated"
      )
        and PCINotDone.recorded ( ) during EDwSTEMI.period

define "ED Encounters With A Documented Reason For Not Administering Thrombolytic Therapy":
  "ED Encounter with STEMI Diagnosis" EDwSTEMI
    with [USQualityCore.MedicationAdministrationNotDone: "Thrombolytic Therapy"] NoThrombolytic
      such that ( NoThrombolytic.statusReason in "Patient Refusal"
          or NoThrombolytic.statusReason in "Drug Intervention Not Indicated/Contraindicated"
      )
        and NoThrombolytic.recorded ( ) during EDwSTEMI.period

define "ED Encounters With Thrombolytic Therapy Administration Within 30 Minutes Of Arrival":
  "ED Encounter with STEMI Diagnosis" EDwithSTEMI
    with ["USQualityCore.MedicationAdministration": "Thrombolytic Therapy"] Thrombolytic
      such that Thrombolytic.status = 'completed'
        and start of ( Thrombolytic.effective.toInterval ( ) ) 30 minutes or less after EDwithSTEMI.EarliestEDArrivalTime ( )

define "ED Encounters With Intracranial Or Intraspinal Procedure Starting 90 Days Or Less Before Start Of Or At Start Of ED Encounter":
  "ED Encounter with STEMI Diagnosis" EDwithSTEMI
    with ["USQualityCore.Procedure": "Intracranial or Intraspinal surgery"] CranialorSpinalSurgery
      such that CranialorSpinalSurgery.performed.toInterval ( ) starts 90 days or less before start of ( EDwithSTEMI.period )
        and CranialorSpinalSurgery.status = 'completed'

define "ED Encounters With Intubation Or Mechanical Circulatory Assist Device Placement Or Removal Procedure Starting 24 Hours Or Less Before Start Of Or During ED Encounter":
  "ED Encounter with STEMI Diagnosis" EDwithSTEMI
    with ( ["USQualityCore.Procedure": "Endotracheal Intubation"]
      union ["USQualityCore.Procedure": "Mechanical Circulatory Assist Device"] ) AirwayProcedure
      such that ( ( AirwayProcedure.performed.toInterval ( ) starts during ( EDwithSTEMI.period ) )
          or ( AirwayProcedure.performed.toInterval ( ) starts 24 hours or less before start of ( EDwithSTEMI.period ) )
      )
        and AirwayProcedure.status = 'completed'

define "ED Encounters With Major Surgical Procedure Starting 21 Days Or Less Before Start Of Or During ED Encounter":
  "ED Encounter with STEMI Diagnosis" EDwithSTEMI
    with ["USQualityCore.Procedure": "Major Surgical Procedure"] MajorSurgery
      such that ( MajorSurgery.performed.toInterval ( ) starts 21 days or less before start of EDwithSTEMI.period
          or MajorSurgery.performed.toInterval ( ) starts during EDwithSTEMI.period
      )
        and MajorSurgery.status = 'completed'

define "ED Encounters With PCI Within 90 Minutes Of Arrival":
  "ED Encounter with STEMI Diagnosis" EDwithSTEMI
    with ["USQualityCore.Procedure": "Percutaneous Coronary Intervention"] PCI
      such that PCI.performed.toInterval ( ) starts 90 minutes or less after EDwithSTEMI.EarliestEDArrivalTime ( )
        and PCI.status = 'completed'

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define fluent function FirstEmergencyDepartmentArrivalTime(EDEncounter Encounter):
  First(EDEncounter.location EDLocation
      with [Location] Location
        such that EDLocation.location.references(Location)
          and exists(Location.type LocationType
              where LocationType in "Emergency Department Visit"
                or LocationType ~ "Emergency room"
                or LocationType ~ "Emergency trauma unit"
          )
      where start of EDLocation.period is not null
      return start of EDLocation.period
      sort ascending
  )

define fluent function LastEmergencyDepartmentDepartureTime(EDEncounter Encounter):
  Last(EDEncounter.location EDLocation
      with [Location] Location
        such that EDLocation.location.references(Location)
          and exists(Location.type LocationType
              where LocationType in "Emergency Department Visit"
                or LocationType ~ "Emergency room"
                or LocationType ~ "Emergency trauma unit"
          )
      where 
      end of EDLocation.period is not null
      return 
      end of EDLocation.period
      sort ascending
  )

define fluent function EarliestEDArrivalTime(EncounterED Encounter):
  EncounterED E
    let ArriveTime: E.FirstEmergencyDepartmentArrivalTime ( )
    return if ArriveTime is not null
      and ArriveTime <= start of E.period then ArriveTime 
      else start of E.period

define fluent function LatestEDDepartTime(EncounterED Encounter):
  EncounterED E
    let DepartTime: E.LastEmergencyDepartmentDepartureTime ( )
    return if DepartTime is not null
      and DepartTime >= end of E.period then DepartTime 
      else end of E.period