library CMS1017FHIRHHFI version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.006'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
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
include CQMElements version '0.6.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.6.000' called CQMInferences // Round 2: was version '0.5.000' (#21)
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include ClaimCommon version '0.6.000' called ClaimCommon // Round 2: was version '0.5.000' (#21)
include ClaimElements version '0.6.000' called ClaimElements // Round 2: was version '0.5.000' (#21)
include MedicationCommon version '0.3.000' called MedicationCommon // Round 2: was version '0.2.000' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

valueset "Abnormal Weight Loss": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1258.2'
valueset "Anticoagulants for All Indications": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.22'
valueset "Antidepressants": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.163'
valueset "Antihypertensives": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.164'
valueset "Central Nervous System Depressants": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.134'
valueset "Coagulation Disorders": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.23'
valueset "Delirium": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.165'
valueset "Dementia": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.166'
valueset "Depression": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.169'
valueset "Diuretics": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.170'
valueset "Epilepsy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.171'
valueset "Inpatient Falls": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.171'
valueset "Leukemia or Lymphoma": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.136'
valueset "Liver Disease Moderate to Severe": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.137'
valueset "Major Injuries": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.120'
valueset "Malignant Bone Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.24'
valueset "Malnutrition": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1272.1'
valueset "Moderate Injuries": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.205'
valueset "Neurologic Disorders, Other": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.173'
valueset "Not Present On Admission or Documentation Insufficient to Determine": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.198'
valueset "Obesity": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.162'
valueset "Opioids": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.120'
valueset "Osteoporosis": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.256'
valueset "Peripheral Neuropathy": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.175'
valueset "Present on Admission or Clinically Undetermined": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1147.197'
valueset "Stroke": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.176'
valueset "Suicide Attempt": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.130'
valueset "Encounter Inpatient": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.666.5.307'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Initial Population":
  "Adult Hospitalization"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Encounter With A Fall Present On Admission"
    union "Encounter With A Fall Diagnosis Active At Start Of Hospitalization"

define "Numerator":
  "Encounter Where A Fall And Major Injury Occurred Not POA"
    union "Encounter Where A Fall And Moderate Injury Occurred Not POA"
    union "Encounter Where A Fall And Major Injury Onset During ED Or Observation"
    union "Encounter Where A Fall And Moderate Injury Onset During ED Or Observation"

define "Numerator Exclusions":
  "Encounter With A Fall Present On Admission"
    union "Encounter With A Fall Diagnosis Active At Start Of Hospitalization"

define "Inpatient Encounter":
  // Round 2: each inpatient encounter with its ED and observation encounters, from CQMElements, so that hospitalization() can be used in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
  (CQMElements."Inpatient Hospitalization Encounters"(["USQualityCore.Encounter": "Encounter Inpatient"], CQMElements."Emergency Department Encounter" union CQMElements."Observation Encounter")) EncounterInpatient
    where EncounterInpatient.status = 'finished'
      and EncounterInpatient.period ends during day of "Measurement Period"
      and EncounterInpatient.period.lengthInDays ( ) <= 120

define "Adult Hospitalization":
  "Inpatient Encounter" QualifyingEncounter
    where Patient.ageInYearsAt ( date from start of QualifyingEncounter.period ) >= 18

define "Encounter With A Fall Event":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.AdverseEvent": "Inpatient Falls"] FallsDocumentation
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that Coalesce(FallsDocumentation.date, FallsDocumentation.recordedDate) during QualifyingEncounter.hospitalization ( )

define "Encounter With A Fall Present On Admission":
  "Initial Population" QualifyingEncounter
    with ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
      such that ClaimDiagnosis.isRelatedTo ( QualifyingEncounter )
        and ClaimDiagnosis.onAdmission in "Present on Admission or Clinically Undetermined"
        and ClaimDiagnosis.diagnosis in "Inpatient Falls"
        and not exists ( ["USQualityCore.ConditionProblemsHealthConcerns": "Inpatient Falls"] HospitalFallDiagnosis
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            where start of HospitalFallDiagnosis.prevalencePeriod ( ) after start of QualifyingEncounter.hospitalization ( )
              and start of HospitalFallDiagnosis.prevalencePeriod ( ) before start of QualifyingEncounter.period
              and HospitalFallDiagnosis.isVerified ( )
              and HospitalFallDiagnosis.code ~ ( ClaimDiagnosis.diagnosis as FHIR.CodeableConcept )
        )

define "Encounter With A Fall Diagnosis Active At Start Of Hospitalization":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.ConditionProblemsHealthConcerns": "Inpatient Falls"] FallDiagnosis
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that start of FallDiagnosis.prevalencePeriod ( ) before start of QualifyingEncounter.hospitalization ( )
        // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
        and start of QualifyingEncounter.hospitalization ( ) during FallDiagnosis.prevalencePeriod ( )
        and FallDiagnosis.isVerified ( )

define "Encounter Where A Fall And Major Injury Occurred Not POA":
  "Encounter Where A Fall Occurred" FallOccurred
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( FallOccurred )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Major Injuries"
          and ( CD.onAdmission in "Not Present On Admission or Documentation Insufficient to Determine"
              or CD.onAdmission is null
          )
    ) 
      else exists ( FallOccurred.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Major Injuries"] MajorInjuryFall
          such that D.condition.references ( MajorInjuryFall )
        where ( D.presentOnAdmission ( ) in "Not Present On Admission or Documentation Insufficient to Determine"
            or D.presentOnAdmission ( ) is null
        )
    )

define "Encounter Where A Fall And Moderate Injury Occurred Not POA":
  "Encounter Where A Fall Occurred" FallOccurred
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( FallOccurred )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Moderate Injuries"
          and ( CD.onAdmission in "Not Present On Admission or Documentation Insufficient to Determine"
              or CD.onAdmission is null
          )
    ) 
      else exists ( FallOccurred.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Moderate Injuries"] ModerateInjuryFall
          such that D.condition.references ( ModerateInjuryFall )
        where ( D.presentOnAdmission ( ) in "Not Present On Admission or Documentation Insufficient to Determine"
            or D.presentOnAdmission ( ) is null
        )
    )

define "Encounter Where A Fall And Major Injury Onset During ED Or Observation":
  "Encounter Where A Fall Occurred" FallOccurred
    with ["USQualityCore.ConditionProblemsHealthConcerns": "Major Injuries"] MajorInjury
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that start of MajorInjury.prevalencePeriod ( ) after start of FallOccurred.hospitalization ( )
        and start of MajorInjury.prevalencePeriod ( ) before start of FallOccurred.period
        and MajorInjury.isVerified ( )

define "Encounter Where A Fall And Moderate Injury Onset During ED Or Observation":
  "Encounter Where A Fall Occurred" FallOccurred
    with ["USQualityCore.ConditionProblemsHealthConcerns": "Moderate Injuries"] ModerateInjury
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that start of ModerateInjury.prevalencePeriod ( ) after start of FallOccurred.hospitalization ( )
        and start of ModerateInjury.prevalencePeriod ( ) before start of FallOccurred.period
        and ModerateInjury.isVerified ( )

define "Encounter Where A Fall Occurred":
  "Encounter With A Fall Event"
    union "Encounter With A Fall Diagnosis"

define "Encounter With A Fall Diagnosis":
  "Initial Population" QualifyingEncounter
    where QualifyingEncounter.reasonCode in "Inpatient Falls"
      or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Inpatient Falls"] FallsCondition
          where FallsCondition.isReasonForVisit ( QualifyingEncounter )
            or FallsCondition.encounter.references ( QualifyingEncounter )
      )
      or exists ( ["USQualityCore.ConditionProblemsHealthConcerns": "Inpatient Falls"] FallsCondition
          // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
          where start of FallsCondition.prevalencePeriod ( ) during QualifyingEncounter.hospitalization ( )
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and start of FallsCondition.prevalencePeriod ( ) after start of QualifyingEncounter.hospitalization ( )
      )
      or exists ( ClaimElements."Claim Item Diagnosis" CID
          where CID.isRelatedTo ( QualifyingEncounter )
            and CID.diagnosis in "Inpatient Falls"
      )

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define "Risk Variable All Encounter Diagnoses With Rank And POA Indication":
  "Initial Population" QualifyingEncounter
    let ClaimDiagnoses: ( ClaimElements."Claim Item Diagnosis" ClaimDiagnosis
        where ClaimDiagnosis.isRelatedTo ( QualifyingEncounter )
    )
    return Tuple {
      encounterId: QualifyingEncounter.id,
      diagnosis: ClaimDiagnoses.diagnosis,
      rank: ClaimDiagnoses.diagnosisSequence,
      POA: ClaimDiagnoses.onAdmission
    }

define "Risk Variable Body Mass Index (BMI)":
  ["USCore.BMIProfile"] BMI
    with "Initial Population" QualifyingEncounter
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that BMI.effective.toInterval ( ) starts during QualifyingEncounter.hospitalization ( )
    where ( BMI.value as Quantity ) is not null
      and BMI.status in { 'final', 'amended', 'corrected' }
    return BMI.value as Quantity

define "Risk Variable Encounter With Anticoagulant Administration During Encounter":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.MedicationAdministration": "Anticoagulants for All Indications"] AnticoagulantAdministered
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that AnticoagulantAdministered.effective.toInterval ( ) starts during QualifyingEncounter.hospitalization ( )
        and AnticoagulantAdministered.isCompleted ( )
        and AnticoagulantAdministered.isInpatient ( )

define "Risk Variable Encounter With Antidepressant Administration During Encounter":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.MedicationAdministration": "Antidepressants"] AntidepressantAdministered
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that AntidepressantAdministered.effective.toInterval ( ) starts during QualifyingEncounter.hospitalization ( )
        and AntidepressantAdministered.isCompleted ( )
        and AntidepressantAdministered.isInpatient ( )

define "Risk Variable Encounter With Antihypertensive Administration During Encounter":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.MedicationAdministration": "Antihypertensives"] AntihypertensiveAdministered
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that AntihypertensiveAdministered.effective.toInterval ( ) starts during QualifyingEncounter.hospitalization ( )
        and AntihypertensiveAdministered.isCompleted ( )
        and AntihypertensiveAdministered.isInpatient ( )

define "Risk Variable Encounter With CNS Depressant Administration During Encounter":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.MedicationAdministration": "Central Nervous System Depressants"] CNSMedicationAdministered
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that CNSMedicationAdministered.effective.toInterval ( ) starts during QualifyingEncounter.hospitalization ( )
        and CNSMedicationAdministered.isCompleted ( )
        and CNSMedicationAdministered.isInpatient ( )

define "Risk Variable Encounter With Diuretic Administration During Encounter":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.MedicationAdministration": "Diuretics"] DiureticAdministered
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that DiureticAdministered.effective.toInterval ( ) starts during QualifyingEncounter.hospitalization ( )
        and DiureticAdministered.isCompleted ( )
        and DiureticAdministered.isInpatient ( )

define "Risk Variable Encounter With Opioid Administration During Encounter":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.MedicationAdministration": "Opioids"] OpioidAdministered
      // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
      such that OpioidAdministered.effective.toInterval ( ) starts during QualifyingEncounter.hospitalization ( )
        and OpioidAdministered.isCompleted ( )
        and OpioidAdministered.isInpatient ( )

define "Risk Variable Age":
  "Initial Population" QualifyingEncounter
    return Tuple {
      encounterId: QualifyingEncounter.id,
      age: Patient.ageInYearsAt ( date from start of QualifyingEncounter.period )
    }

define "Risk Variable Encounter With Anticoagulant Active At Admission":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.MedicationRequest": "Anticoagulants for All Indications"] AnticoagulantActive
      such that AnticoagulantActive.isActiveAtAdmission ( QualifyingEncounter )

define "Risk Variable Encounter With Antidepressant Active At Admission":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.MedicationRequest": "Antidepressants"] AntidepressantMed
      such that AntidepressantMed.isActiveAtAdmission ( QualifyingEncounter )

define "Risk Variable Encounter With Antihypertensive Active At Admission":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.MedicationRequest": "Antihypertensives"] BPMed
      such that BPMed.isActiveAtAdmission ( QualifyingEncounter )

define "Risk Variable Encounter With CNS Depressant Active At Admission":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.MedicationRequest": "Central Nervous System Depressants"] CNSMed
      such that CNSMed.isActiveAtAdmission ( QualifyingEncounter )

define "Risk Variable Encounter With Diuretic Active At Admission":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.MedicationRequest": "Diuretics"] DiureticMed
      such that DiureticMed.isActiveAtAdmission ( QualifyingEncounter )

define "Risk Variable Encounter With Opioid Medication Active At Admission":
  "Initial Population" QualifyingEncounter
    with ["USQualityCore.MedicationRequest": "Opioids"] OpioidMed
      such that OpioidMed.isActiveAtAdmission ( QualifyingEncounter )

define "Risk Variable Encounter With Coagulation Disorder Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Coagulation Disorders"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Coagulation Disorders"] Coagulation
          such that D.condition.references ( Coagulation )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Delirium Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Delirium"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Delirium"] DeliriumDiagnosis
          such that D.condition.references ( DeliriumDiagnosis )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Dementia Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Dementia"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Dementia"] DementiaDiagnosis
          such that D.condition.references ( DementiaDiagnosis )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Depression Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Depression"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Depression"] DepressionDiagnosis
          such that D.condition.references ( DepressionDiagnosis )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Epilepsy Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Epilepsy"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Epilepsy"] Epileptic
          such that D.condition.references ( Epileptic )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Leukemia Or Lymphoma Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Leukemia or Lymphoma"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Leukemia or Lymphoma"] Cancer
          such that D.condition.references ( Cancer )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Liver Disease Moderate To Severe Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Liver Disease Moderate to Severe"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Liver Disease Moderate to Severe"] LiverDisease
          such that D.condition.references ( LiverDisease )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Malignant Bone Disease Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Malignant Bone Disease"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Malignant Bone Disease"] BoneCancer
          such that D.condition.references ( BoneCancer )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Neurologic Disorder Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Neurologic Disorders, Other"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Neurologic Disorders, Other"] NeurologicDisorder
          such that D.condition.references ( NeurologicDisorder )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Obesity Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Obesity"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Obesity"] ObesityDiagnosis
          such that D.condition.references ( ObesityDiagnosis )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Osteoporosis Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Osteoporosis"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Osteoporosis"] PorousBones
          such that D.condition.references ( PorousBones )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Peripheral Neuropathy Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Peripheral Neuropathy"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Peripheral Neuropathy"] PeripheralNerveDamage
          such that D.condition.references ( PeripheralNerveDamage )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Stroke Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where CD.diagnosis in "Stroke"
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ["USQualityCore.ConditionEncounterDiagnosis": "Stroke"] BrainStroke
          such that D.condition.references ( BrainStroke )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define "Risk Variable Encounter With Suicide Attempt":
  "Initial Population" QualifyingEncounter
    where QualifyingEncounter.reasonCode in "Suicide Attempt"
      or exists ( ["USQualityCore.ConditionEncounterDiagnosis": "Suicide Attempt"] SuicideIntent
          where SuicideIntent.isReasonForVisit ( QualifyingEncounter )
            or SuicideIntent.encounter.references ( QualifyingEncounter )
      )
      or exists ( ["USQualityCore.ConditionProblemsHealthConcerns": "Suicide Attempt"] SuicideIntent
          // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
          where start of SuicideIntent.prevalencePeriod ( ) during QualifyingEncounter.hospitalization ( )
            // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
            and start of SuicideIntent.prevalencePeriod ( ) after start of QualifyingEncounter.hospitalization ( )
      )
      or exists ( ClaimElements."Claim Item Diagnosis" CID
          where CID.isRelatedTo ( QualifyingEncounter )
            and CID.diagnosis in "Suicide Attempt"
      )

define "Risk Variable Encounter With Abnormal Weight Loss Or Malnutrition Present On Admission":
  "Initial Population" QualifyingEncounter
    let claimDiagnosis: ( ClaimElements."Claim Item Diagnosis" CID
        where CID.isRelatedTo ( QualifyingEncounter )
    )
    where if exists ( claimDiagnosis ) then exists ( claimDiagnosis CD
        where ( CD.diagnosis in "Abnormal Weight Loss"
            or CD.diagnosis in "Malnutrition"
        )
          and CD.onAdmission in "Present on Admission or Clinically Undetermined"
    ) 
      else exists ( QualifyingEncounter.diagnosis D
        with ( ["USQualityCore.ConditionEncounterDiagnosis": "Malnutrition"]
          union ["USQualityCore.ConditionEncounterDiagnosis": "Abnormal Weight Loss"] ) WeightLossOrMalnutrition
          such that D.condition.references ( WeightLossOrMalnutrition )
        where D.presentOnAdmission ( ) in "Present on Admission or Clinically Undetermined"
    )

define function "DenominatorObservation"(QualifyingEncounter USQualityCore.Encounter):
  // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
  duration in days of QualifyingEncounter.hospitalization ( )

define function "NumeratorObservation"(QualifyingEncounter USQualityCore.Encounter):
  1

define fluent function isActiveAtAdmission(medication FHIR.MedicationRequest, encounter USQualityCore.Encounter):
  ( medication.isActive ( )
      or medication.isCompleted ( )
  )
    and ( medication.isOrder ( )
        or ( medication.isPlan ( )
            // Round 2: the subject reference is matched with FHIRCommon references() in place of comparing ids with getId(), which isn't in CQMUSQualityCoreCommon (#21)
            and medication.subject.references ( Patient )
        )
    )
    and medication.isCommunity ( )
    // Round 2: hospitalization() from CQMElements in place of the local hospitalizationWithPriorEDAndObservation() (#21, #69)
    and medication.medicationRequestPeriod ( ) contains date from start of encounter.hospitalization ( )

// Round 2: removed the local hospitalizationWithPriorEDAndObservation(), which grouped each inpatient encounter with prior ED and observation encounters on every call; its calls are hospitalization() from CQMElements, on the inpatient encounters grouped once by CQMElements."Inpatient Hospitalization Encounters" (#21, #69)