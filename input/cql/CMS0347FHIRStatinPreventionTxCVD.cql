library CMS0347FHIRStatinPreventionTxCVD version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.001'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include CQMCumulativeMedicationDuration version '0.2.000' called CMD // Round 2: in place of hl7.fhir.us.cql.CumulativeMedicationDuration version '2.0.0' (#21)
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
include Status version '2.1.000' called Status
include Hospice version '7.0.000' called Hospice
include PalliativeCare version '2.0.000' called PalliativeCare

codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "LOINC": 'http://loinc.org'
codesystem "CPT": 'http://www.ama-assn.org/go/cpt'

valueset "Allergy to Non Statin Lipid Lowering Medication": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.498'
valueset "Annual Wellness Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1240'
valueset "Atherosclerosis and Peripheral Arterial Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1047.21'
valueset "Breastfeeding": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1047.73'
valueset "CABG Surgeries": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.694'
valueset "CABG or PCI Procedure": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1138.566'
valueset "Carotid Intervention": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.204'
valueset "Cerebrovascular Disease Stroke or TIA": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1047.44'
valueset "Chronic Kidney Disease Stage 3 or 4": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.493'
valueset "Diabetes": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.103.12.1001'
valueset "End Stage Renal Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.353'
valueset "Familial Hypercholesterolemia": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1047.100'
valueset "Hepatitis A": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.110.12.1024'
valueset "Hepatitis B": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.67.1.101.1.269'
valueset "High Intensity Statin Therapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1572'
valueset "Ischemic Heart Disease or Related Diagnoses": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1047.46'
valueset "LDL Cholesterol": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1573'
valueset "Liver Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1047.42'
valueset "Low Intensity Statin Therapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1574'
valueset "Medical Reason": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1007'
valueset "Moderate Intensity Statin Therapy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1575'
valueset "Myocardial Infarction": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1108.101'
valueset "Non Statin Lipid Lowering Medications": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.495'
valueset "Office Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1001'
valueset "Outpatient Consultation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1008'
valueset "Outpatient Encounters for Preventive Care": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1576'
valueset "PCI": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.67'
valueset "Pregnancy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.378'
valueset "Preventive Care Services Established Office Visit, 18 and Up": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1025'
valueset "Preventive Care Services Individual Counseling": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1026'
valueset "Preventive Care Services Initial Office Visit, 18 and Up": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1023'
valueset "Rhabdomyolysis": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1047.102'
valueset "Stable and Unstable Angina": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1047.47'
valueset "Statin Allergen": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1110.42'
valueset "Statin Associated Muscle Symptoms": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1108.85'
valueset "Telemedicine Services": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.276'

code "Cardiovascular disease 10Y risk [Likelihood]": '99055-6' from "LOINC" display 'Cardiovascular disease 10Y risk [Likelihood]'
code "Cardiovascular disease 10Y risk [Likelihood] ACC-AHA Pooled Cohort by Goff 2013": '79423-0' from "LOINC" display 'Cardiovascular disease 10Y risk [Likelihood] ACC-AHA Pooled Cohort by Goff 2013'
code "Chronic kidney disease, stage 4 (severe)": 'N18.4' from "ICD10CM" display 'Chronic kidney disease, stage 4 (severe)'
code "Subsequent non-ST elevation (NSTEMI) myocardial infarction": 'I22.2' from "ICD10CM" display 'Subsequent non-ST elevation (NSTEMI) myocardial infarction'
code "Unlisted preventive medicine service": '99429' from "CPT" display 'Unlisted preventive medicine service'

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

define "Initial Population 1":
  "Patients Greater Than Or Equal To 18 Years Of Age And An ASCVD Diagnosis Or Procedure"
    and exists "Qualifying Encounter During Day Of Measurement Period"

define "Initial Population 2":
  "Patients Age 18 To 75 With LDL Cholesterol Result Greater Than Or Equal To 190 Or Hypercholesterolemia Without ASCVD"
    and exists "Qualifying Encounter During Day Of Measurement Period"

define "Initial Population 3":
  ( "Patients Age 40 To 75 Years With Diabetes Without Other Risk Factors"
      or "Patients Age 40 To 75 Years With Chronic Kidney Disease Stage 3 Or 4 And LDL Cholesterol Result 70 To 189 Without Other Risk Factors"
  )
    and exists "Qualifying Encounter During Day Of Measurement Period"

define "Initial Population 4":
  "Patients Age 30 To 75 Years And Have A 10 Year CVD Risk Of Intermediate Or High Without Other Risk Factors"
    and exists "Qualifying Encounter During Day Of Measurement Period"

define "Denominator 1":
  "Initial Population 1"

define "Denominator 2":
  "Initial Population 2"

define "Denominator 3":
  "Initial Population 3"

define "Denominator 4":
  "Initial Population 4"

define "Denominator Exclusions":
  "Is Breastfeeding During Day Of Measurement Period"
    or "Is Pregnant During Day Of Measurement Period"
    or "Has Rhabdomyolysis Diagnosis Before End Of Measurement Period"

define "Numerator":
  exists "Statin Or Non Statin Lipid Lowering Medication Ordered During Measurement Period"
    or exists "Statin Or Non Statin Lipid Lowering Medication Active During The Measurement Period"
    or exists "Non Statin Lipid Lowering Medication Administered During Measurement Period"

define "Denominator Exceptions":
  "Has Allergy To Statin Or Non Statin Lipid Lowering Medication"
    or Hospice."Has Hospice Services"
    or PalliativeCare."Has Palliative Care In The Measurement Period"
    or "Has Hepatitis Or Liver Disease Diagnosis"
    or "Has Statin Associated Muscle Symptoms"
    or "Has ESRD Diagnosis"
    or "Has Adverse Reaction To Statin Or Non Statin Lipid Lowering Medication"
    or "Has Medical Reason For Not Ordering Statin or Non Statin Lipid Lowering Therapy"

define "Has Adverse Reaction To Statin Or Non Statin Lipid Lowering Medication":
  exists ( ( [USQualityCore.AdverseEvent: "Statin Allergen"]
      union [USQualityCore.AdverseEvent: "Allergy to Non Statin Lipid Lowering Medication"] ) MedicationReaction
      where Coalesce(MedicationReaction.date, MedicationReaction.recordedDate) on or before day of end of "Measurement Period"
  )

define "Has Allergy To Statin Or Non Statin Lipid Lowering Medication":
  exists ( ( [USQualityCore.AllergyIntolerance: "Statin Allergen"]
      union [USQualityCore.AllergyIntolerance: "Allergy to Non Statin Lipid Lowering Medication"] ) MedicationAllergy
      where MedicationAllergy.prevalencePeriod ( ) overlaps day of "Measurement Period"
        and MedicationAllergy.clinicalStatus ~ FHIRCommon."allergy-active"
  )

define "Has Chronic Kidney Disease Stage 3 Or 4":
  exists ( ( [FHIR.Condition: "Chronic Kidney Disease Stage 3 or 4"]
      union [FHIR.Condition: "Chronic kidney disease, stage 4 (severe)"] ) ChronicKidneyDisease
      where ChronicKidneyDisease.prevalencePeriod ( ) overlaps day of "Measurement Period"
        and ChronicKidneyDisease.isVerified ( )
  )

define "Has Diabetes Diagnosis":
  // Original:
  //   exists ( [USQualityCore.ConditionProblemsHealthConcerns: "Diabetes"] DiabetesDiagnosis
  
  
  exists ( [FHIR.Condition: "Diabetes"] DiabetesDiagnosis
      where DiabetesDiagnosis.prevalencePeriod ( ) overlaps day of "Measurement Period"
        and DiabetesDiagnosis.isVerified ( )
  )

define "Has ESRD Diagnosis":
  // Original:
  //   exists ( [USQualityCore.ConditionProblemsHealthConcerns: "End Stage Renal Disease"] ESRD
  
  
  exists ( [FHIR.Condition: "End Stage Renal Disease"] ESRD
      where ESRD.prevalencePeriod ( ) overlaps day of "Measurement Period"
        and ESRD.isVerified ( )
  )

define "Has Hepatitis Or Liver Disease Diagnosis":
  // Original:
  //   exists ( ( [USQualityCore.ConditionProblemsHealthConcerns: "Hepatitis A"]
  //       union [USQualityCore.ConditionProblemsHealthConcerns: "Hepatitis B"]
  //       union [USQualityCore.ConditionProblemsHealthConcerns: "Liver Disease"] ) HepatitisLiverDisease
  
  
  
  
  exists ( ( [FHIR.Condition: "Hepatitis A"]
      union [FHIR.Condition: "Hepatitis B"]
      union [FHIR.Condition: "Liver Disease"] ) HepatitisLiverDisease
      where HepatitisLiverDisease.prevalencePeriod ( ) overlaps day of "Measurement Period"
        and HepatitisLiverDisease.isVerified ( )
  )

define "Has Rhabdomyolysis Diagnosis Before End Of Measurement Period":
  // Original:
  //   exists ( ( [ConditionProblemsHealthConcerns: "Rhabdomyolysis"]
  //       union [ConditionEncounterDiagnosis: "Rhabdomyolysis"] ) ExclusionDiagnosis
  
  
  
  exists ( [FHIR.Condition: "Rhabdomyolysis"] RhabdomyolysisDiagnosis
      where RhabdomyolysisDiagnosis.prevalencePeriod ( ) starts on or before day of end of "Measurement Period"
        and RhabdomyolysisDiagnosis.isVerified ( )
  )

define "Has Statin Associated Muscle Symptoms":
  // Original:
  //   exists ( [USQualityCore.ConditionProblemsHealthConcerns: "Statin Associated Muscle Symptoms"] StatinMuscleSymptom
  
  
  exists ( [FHIR.Condition: "Statin Associated Muscle Symptoms"] StatinMuscleSymptom
      where StatinMuscleSymptom.prevalencePeriod ( ) starts on or before day of end of "Measurement Period"
        and StatinMuscleSymptom.isVerified ( )
  )

define "Is Breastfeeding During Day Of Measurement Period":
  // Original:
  //   exists ( ( [ConditionProblemsHealthConcerns: "Breastfeeding"]
  //       union [ConditionEncounterDiagnosis: "Breastfeeding"] ) ExclusionDiagnosis
  
  
  
  exists ( [FHIR.Condition: "Breastfeeding"] BreastfeedingDiagnosis
      where BreastfeedingDiagnosis.prevalencePeriod ( ) overlaps day of "Measurement Period"
        and BreastfeedingDiagnosis.isVerified ( )
  )

define "Is Pregnant During Day Of Measurement Period":
  exists ( [FHIR.Condition: "Pregnancy"] PregnancyDiagnosis
      where PregnancyDiagnosis.prevalencePeriod ( ) overlaps day of "Measurement Period"
        and PregnancyDiagnosis.isVerified ( )
  )

define "Patients Age 18 To 75 With LDL Cholesterol Result Greater Than Or Equal To 190 Or Hypercholesterolemia Without ASCVD":
  "Patients Aged 18 To 75 At Start Of Measurement Period"
    and exists ( "LDL Result Greater Than Or Equal To 190"
        union "Hypercholesterolemia Diagnosis"
    )
    and not exists "ASCVD Diagnosis Or Procedure Before End Of Measurement Period"

define "Patients Age 40 To 75 Years With Diabetes Without Other Risk Factors":
  AgeInYearsAt(date from start of "Measurement Period") in Interval[40, 75]
    and "Has Diabetes Diagnosis"
    and not ( exists "ASCVD Diagnosis Or Procedure Before End Of Measurement Period"
        or exists "LDL Result Greater Than Or Equal To 190"
        or exists "Hypercholesterolemia Diagnosis"
    )

define "Patients Age 40 To 75 Years With Chronic Kidney Disease Stage 3 Or 4 And LDL Cholesterol Result 70 To 189 Without Other Risk Factors":
  AgeInYearsAt(date from start of "Measurement Period") in Interval[40, 75]
    and "Has Chronic Kidney Disease Stage 3 Or 4"
    and exists "LDL Result 70 To 189"
    and not ( exists "ASCVD Diagnosis Or Procedure Before End Of Measurement Period"
        or exists "Hypercholesterolemia Diagnosis"
        or exists "LDL Result Greater Than Or Equal To 190"
        or "Has Diabetes Diagnosis"
    )

define "Patients Aged 18 To 75 At Start Of Measurement Period":
  AgeInYearsAt(date from start of "Measurement Period") in Interval[18, 75]

define "Qualifying Encounter During Day Of Measurement Period":
  ( [USQualityCore.Encounter: "Annual Wellness Visit"]
    union [USQualityCore.Encounter: "Office Visit"]
    union [USQualityCore.Encounter: "Outpatient Consultation"]
    union [USQualityCore.Encounter: "Outpatient Encounters for Preventive Care"]
    union [USQualityCore.Encounter: "Preventive Care Services Established Office Visit, 18 and Up"]
    union ( [USQualityCore.Encounter] E
        where exists ( ( E.type ) T
            where T ~ "Unlisted preventive medicine service"
        )
    )
    union [USQualityCore.Encounter: "Preventive Care Services Individual Counseling"]
    union [USQualityCore.Encounter: "Preventive Care Services Initial Office Visit, 18 and Up"]
    union [USQualityCore.Encounter: "Telemedicine Services"] ) ValidEncounter
    where ValidEncounter.period during day of "Measurement Period"
      and ValidEncounter.status = 'finished'

define "Non Statin Lipid Lowering Medication Administered During Measurement Period":
  [USQualityCore.MedicationAdministration: "Non Statin Lipid Lowering Medications"] MedicationAdministered
    where MedicationAdministered.effective.toInterval ( ) during day of "Measurement Period"
      and MedicationAdministered.status = 'completed'

define "Statin Or Non Statin Lipid Lowering Medication Ordered During Measurement Period":
  ( [USQualityCore.MedicationRequest: "Low Intensity Statin Therapy"]
    union [USQualityCore.MedicationRequest: "Moderate Intensity Statin Therapy"]
    union [USQualityCore.MedicationRequest: "High Intensity Statin Therapy"]
    union [USQualityCore.MedicationRequest: "Non Statin Lipid Lowering Medications"] ) MedicationOrdered
    where MedicationOrdered.authoredOn during day of "Measurement Period"
      and MedicationOrdered.status in { 'active', 'completed' }
      and MedicationOrdered.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }

define "Patients Age 30 To 75 Years And Have A 10 Year CVD Risk Of Intermediate Or High Without Other Risk Factors":
  AgeInYearsAt(date from start of "Measurement Period") in Interval[30, 75]
    and "Ten Year CVD Risk Is Intermediate Or High"
    and not ( exists "ASCVD Diagnosis Or Procedure Before End Of Measurement Period"
        or exists "Hypercholesterolemia Diagnosis"
        or exists "LDL Result Greater Than Or Equal To 190"
        or "Has Diabetes Diagnosis"
        or ( "Has Chronic Kidney Disease Stage 3 Or 4"
            and exists "LDL Result 70 To 189"
        )
    )

define "Has Medical Reason For Not Ordering Statin or Non Statin Lipid Lowering Therapy":
  exists ( ( [USQualityCore.MedicationNotRequested: "Low Intensity Statin Therapy"]
      union [USQualityCore.MedicationNotRequested: "Moderate Intensity Statin Therapy"]
      union [USQualityCore.MedicationNotRequested: "High Intensity Statin Therapy"]
      union [USQualityCore.MedicationNotRequested: "Non Statin Lipid Lowering Medications"] ) NoMedicationOrdered
      with "Qualifying Encounter During Day Of Measurement Period" QualifyingEncounter
        such that NoMedicationOrdered.authoredOn during day of QualifyingEncounter.period
          and NoMedicationOrdered.status in { 'active', 'completed' }
          and NoMedicationOrdered.reasonCode in "Medical Reason"
  )

define "Hypercholesterolemia Diagnosis":
  // Original:
  //   ( [USQualityCore.ConditionProblemsHealthConcerns: "Familial Hypercholesterolemia"] Hypercholesterolemia
  
  
  ( [FHIR.Condition: "Familial Hypercholesterolemia"] Hypercholesterolemia
      where Hypercholesterolemia.prevalencePeriod ( ) starts on or before day of end of "Measurement Period"
        and Hypercholesterolemia.isVerified ( )
  )

define "Statin Or Non Statin Lipid Lowering Medication Active During The Measurement Period":
  ( [USQualityCore.MedicationRequest: "Low Intensity Statin Therapy"]
    union [USQualityCore.MedicationRequest: "Moderate Intensity Statin Therapy"]
    union [USQualityCore.MedicationRequest: "High Intensity Statin Therapy"]
    union [USQualityCore.MedicationRequest: "Non Statin Lipid Lowering Medications"] ) MedicationActive
    where MedicationActive.medicationRequestPeriod ( ) overlaps day of "Measurement Period"
      and MedicationActive.status in { 'active', 'completed' }

define "Ten Year CVD Risk Is Intermediate Or High":
  exists ( ( [USQualityCore.ObservationScreeningAssessment: "Cardiovascular disease 10Y risk [Likelihood]"]
      union [USQualityCore.ObservationScreeningAssessment: "Cardiovascular disease 10Y risk [Likelihood] ACC-AHA Pooled Cohort by Goff 2013"] ) AtRiskCVD
      where AtRiskCVD.value as Quantity >= 7.5 '%'
        and AtRiskCVD.effective.toInterval ( ) during day of "Measurement Period"
        and AtRiskCVD.status in { 'final', 'amended', 'corrected' }
  )

define "ASCVD Diagnosis Or Procedure Before End Of Measurement Period":
  // Original:
  //   ( ( [USQualityCore.ConditionProblemsHealthConcerns: "Myocardial Infarction"]
  //       union [USQualityCore.ConditionProblemsHealthConcerns: "Subsequent non-ST elevation (NSTEMI) myocardial infarction"]
  //       union [USQualityCore.ConditionProblemsHealthConcerns: "Cerebrovascular Disease Stroke or TIA"]
  //       union [USQualityCore.ConditionProblemsHealthConcerns: "Atherosclerosis and Peripheral Arterial Disease"]
  //       union [USQualityCore.ConditionProblemsHealthConcerns: "Ischemic Heart Disease or Other Related Diagnoses"]
  //       union [USQualityCore.ConditionProblemsHealthConcerns: "Stable and Unstable Angina"] ) ASCVDDiagnosis
  
  
  
  
  
  
  
  ( ( [FHIR.Condition: "Myocardial Infarction"]
      union [FHIR.Condition: "Subsequent non-ST elevation (NSTEMI) myocardial infarction"]
      union [FHIR.Condition: "Cerebrovascular Disease Stroke or TIA"]
      union [FHIR.Condition: "Atherosclerosis and Peripheral Arterial Disease"]
      union [FHIR.Condition: "Ischemic Heart Disease or Related Diagnoses"]
      union [FHIR.Condition: "Stable and Unstable Angina"] ) ASCVDDiagnosis
      where ASCVDDiagnosis.prevalencePeriod ( ) starts on or before day of end of "Measurement Period"
        and ASCVDDiagnosis.isVerified ( )
  )
    union ( ( [USQualityCore.Procedure: "PCI"]
        union [USQualityCore.Procedure: "CABG Surgeries"]
        union [USQualityCore.Procedure: "Carotid Intervention"]
        union [USQualityCore.Procedure: "CABG or PCI Procedure"] ) ASCVDProcedure
        where ASCVDProcedure.performed.toInterval ( ) starts on or before day of end of "Measurement Period"
          and ASCVDProcedure.status = 'completed'
    )

define "Patients Greater Than Or Equal To 18 Years Of Age And An ASCVD Diagnosis Or Procedure":
  AgeInYearsAt(date from start of "Measurement Period") >= 18
    and exists "ASCVD Diagnosis Or Procedure Before End Of Measurement Period"

define "LDL Result 70 To 189":
  [USQualityCore.LaboratoryResultObservation: "LDL Cholesterol"] LDL70to189
    where LDL70to189.value as Quantity in Interval[70 'mg/dL', 189 'mg/dL']
      and LDL70to189.effective.toInterval ( ) starts on or before day of end of "Measurement Period"
      and LDL70to189.status in { 'final', 'amended', 'corrected', 'appended' }

define "LDL Result Greater Than Or Equal To 190":
  [USQualityCore.LaboratoryResultObservation: "LDL Cholesterol"] LDL190
    where LDL190.value as Quantity >= 190 'mg/dL'
      and LDL190.effective.toInterval ( ) starts on or before day of end of "Measurement Period"
      and LDL190.status in { 'final', 'amended', 'corrected', 'appended' }

// Original:
//   define fluent function isVerified(condition Choice<ConditionEncounterDiagnosis, ConditionProblemsHealthConcerns>):



define fluent function isVerified(condition FHIR.Condition):
  condition.verificationStatus is not null implies ( condition.verificationStatus ~ Status."confirmed"
      or condition.verificationStatus ~ Status."unconfirmed"
      or condition.verificationStatus ~ Status."provisional"
      or condition.verificationStatus ~ Status."differential"
  )