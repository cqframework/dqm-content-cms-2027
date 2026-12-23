library CMS0022FHIRPCSBPScreeningFollowUp version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.002'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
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

codesystem "ActCode": 'http://terminology.hl7.org/CodeSystem/v3-ActCode'
codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "Chronic Kidney Disease": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.492'
valueset "Diabetes": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.103.12.1001'
valueset "Diagnosis of Hypertension": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.600.263'
valueset "Dietary Recommendations": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.600.1515'
valueset "Encounter to Screen for Blood Pressure": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.600.1920'
valueset "Finding of Elevated Blood Pressure or Hypertension": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1047.514'
valueset "Follow Up Within 3 to 6 Months": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1248.477'
valueset "Follow Up Within 4 Weeks": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1578'
valueset "Laboratory Tests for Hypertension": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.600.1482'
valueset "Lifestyle Recommendation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1581'
valueset "Medical Reason": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1007'
valueset "Patient Declined": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1582'
valueset "Pharmacologic Therapy for Hypertension": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.1577'
valueset "Recommendation to Increase Physical Activity": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.600.1518'
valueset "Referral or Counseling for Alcohol Consumption": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1583'
valueset "Referral to Primary Care or Alternate Provider": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1580'
valueset "Weight Reduction Recommended": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.600.1510'

code "12 lead EKG panel": '34534-8' from "LOINC" display '12 lead EKG panel'
code "Blood pressure panel with all children optional": '85354-9' from "LOINC" display 'Blood pressure panel with all children optional'
code "Chronic kidney disease, stage 1": 'N18.1' from "ICD10CM" display 'Chronic kidney disease, stage 1'
code "Chronic kidney disease, stage 2 (mild)": 'N18.2' from "ICD10CM" display 'Chronic kidney disease, stage 2 (mild)'
code "Chronic kidney disease, stage 4 (severe)": 'N18.4' from "ICD10CM" display 'Chronic kidney disease, stage 4 (severe)'
code "Chronic kidney disease, stage 5": 'N18.5' from "ICD10CM" display 'Chronic kidney disease, stage 5'
code "Chronic kidney disease, unspecified": 'N18.9' from "ICD10CM" display 'Chronic kidney disease, unspecified'
code "Diastolic blood pressure": '8462-4' from "LOINC" display 'Diastolic blood pressure'
code "EKG study": '11524-6' from "LOINC" display 'EKG study'
code "Systolic blood pressure": '8480-6' from "LOINC" display 'Systolic blood pressure'
code "virtual": 'VR' from "ActCode" display 'virtual'

parameter "Measurement Period" Interval<DateTime>default Interval[@2026-01-01T00:00:00.000Z, @2027-01-01T00:00:00.000Z )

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
  "Qualifying Encounter During Measurement Period" QualifyingEncounter
    where AgeInYearsAt(date from start of "Measurement Period") >= 18

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  // Original:
  //   "Qualifying Encounter during Measurement Period" QualifyingEncounter
  //     with [USQualityCore.ConditionProblemsHealthConcerns: "Diagnosis of Hypertension"] Hypertension
  //       such that Hypertension.prevalenceInterval ( ) starts before or on day of QualifyingEncounter.period
  
  
  
  
  "Qualifying Encounter During Measurement Period" QualifyingEncounter
    with [FHIR.Condition: "Diagnosis of Hypertension"] Hypertension
      such that Hypertension.prevalenceInterval ( ) overlaps before QualifyingEncounter.period
        and Hypertension.isVerified ( )

define "Numerator":
  "Encounter With Normal Blood Pressure Reading"
    union ( "Encounter With Elevated Blood Pressure Reading SBP 120 To 129 AND DBP Less Than 80 And Interventions" )
    union ( "Encounter With First Hypertensive Reading SBP Greater Than Or Equal To 130 OR DBP Greater Than Or Equal To 80 And Interventions" )
    union ( "Encounter With Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 Without Additional Risk Factors And Interventions" )
    union ( "Encounter With Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 With Additional Risk Factors And Interventions" )
    union ( "Encounter With Second Hypertensive Reading SBP Greater Than Or Equal To 140 OR DBP Greater Than Or Equal To 90 And Interventions" )

define "Denominator Exceptions":
  "Encounter With Medical Reason For Not Obtaining Or Patient Declined Blood Pressure Measurement"
    union "Encounter With Order For Hypertension Follow Up Declined By Patient"

define "Qualifying Encounter During Measurement Period":
  [USQualityCore.Encounter: "Encounter to Screen for Blood Pressure"] ValidEncounter
    where ValidEncounter.period during day of "Measurement Period"
      and ValidEncounter.status ~ 'finished'
      and ValidEncounter.class !~ "virtual"

define "Qualifying Encounter With Additional Risk Factors":
  "Qualifying Encounter During Measurement Period" QualifyingEncounter
    with ( [FHIR.Condition: "Chronic Kidney Disease"]
      union [FHIR.Condition: "Chronic kidney disease, stage 1"]
      union [FHIR.Condition: "Chronic kidney disease, stage 2 (mild)"]
      union [FHIR.Condition: "Chronic kidney disease, stage 4 (severe)"]
      union [FHIR.Condition: "Chronic kidney disease, stage 5"]
      union [FHIR.Condition: "Chronic kidney disease, unspecified"]
      union [FHIR.Condition: "Diabetes"] ) RiskFactors
      such that RiskFactors.prevalencePeriod ( ) overlaps before QualifyingEncounter.period
        and RiskFactors.isVerified ( )

define "Qualifying Encounter Without Additional Risk Factors":
  "Qualifying Encounter During Measurement Period" QualifyingEncounter
    where not exists ( ( [FHIR.Condition: "Chronic Kidney Disease"]
        union [FHIR.Condition: "Chronic kidney disease, stage 1"]
        union [FHIR.Condition: "Chronic kidney disease, stage 2 (mild)"]
        union [FHIR.Condition: "Chronic kidney disease, stage 4 (severe)"]
        union [FHIR.Condition: "Chronic kidney disease, stage 5"]
        union [FHIR.Condition: "Chronic kidney disease, unspecified"]
        union [FHIR.Condition: "Diabetes"] ) RiskFactors
        where RiskFactors.prevalencePeriod ( ) overlaps before QualifyingEncounter.period
          and RiskFactors.isVerified ( )
    )

define "Follow Up With Rescreen Within 3 To 6 Months":
  [USQualityCore.ServiceRequest: "Follow Up Within 3 to 6 Months"] FollowUp
    where FollowUp.intent ~ 'order'

define "Laboratory Tests Or ECG For Hypertension":
  ( [USQualityCore.ServiceRequest: "12 lead EKG panel"]
    union [USQualityCore.ServiceRequest: "EKG study"]
    union [USQualityCore.ServiceRequest: "Laboratory Tests for Hypertension"] ) EKGLab
    where EKGLab.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }

define "Laboratory Tests Or ECG For Hypertension Not Ordered":
  ( [USQualityCore.ServiceNotRequested: "12 lead EKG panel"]
    union [USQualityCore.ServiceNotRequested: "EKG study"]
    union [USQualityCore.ServiceNotRequested: "Laboratory Tests for Hypertension"] ) LabECGNotDone
    where LabECGNotDone.status in { 'active', 'completed', 'on-hold' }
      and LabECGNotDone.reasonRefused ( ) in "Patient Declined"

define "NonPharmacological Interventions":
  ( [USQualityCore.ServiceRequest: "Lifestyle Recommendation"]
    union [USQualityCore.ServiceRequest: "Weight Reduction Recommended"]
    union [USQualityCore.ServiceRequest: "Dietary Recommendations"]
    union [USQualityCore.ServiceRequest: "Recommendation to Increase Physical Activity"]
    union [USQualityCore.ServiceRequest: "Referral or Counseling for Alcohol Consumption"] ) NonPharmaInterventions
    where NonPharmaInterventions.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }

define "NonPharmacological Interventions Not Ordered":
  ( [USQualityCore.ServiceNotRequested: "Lifestyle Recommendation"]
    union [USQualityCore.ServiceNotRequested: "Weight Reduction Recommended"]
    union [USQualityCore.ServiceNotRequested: "Dietary Recommendations"]
    union [USQualityCore.ServiceNotRequested: "Recommendation to Increase Physical Activity"]
    union [USQualityCore.ServiceNotRequested: "Referral or Counseling for Alcohol Consumption"] ) NonPharmIntervention
    where NonPharmIntervention.status in { 'active', 'completed', 'on-hold' }
      and NonPharmIntervention.reasonRefused ( ) in "Patient Declined"

define "Referral To Alternate Or Primary Healthcare Professional For Hypertensive Reading":
  [USQualityCore.ServiceRequest: "Referral to Primary Care or Alternate Provider"] Referral
    where Referral.reasonCode in "Finding of Elevated Blood Pressure or Hypertension"
      and Referral.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }

define "Encounter With Normal Blood Pressure Reading":
  "Qualifying Encounter During Measurement Period" QualifyingEncounter
    let EncounterLastBP: Last([USCore.BloodPressureProfile] BloodPressure
        where BloodPressure.effective.toInterval() during day of QualifyingEncounter.period
          and BloodPressure.status in { 'final', 'amended', 'corrected' }
        sort by start of effective.toInterval()
    )
    where ( singleton from ( EncounterLastBP.component C
          where C.code ~ "Systolic blood pressure"
      )
    ).value in Interval[1 'mm[Hg]', 120 'mm[Hg]' )
      and ( singleton from ( EncounterLastBP.component C
            where C.code ~ "Diastolic blood pressure"
        )
      ).value in Interval[1 'mm[Hg]', 80 'mm[Hg]' )

define "Encounter With Elevated Blood Pressure Reading SBP 120 To 129 AND DBP Less Than 80":
  "Qualifying Encounter During Measurement Period" QualifyingEncounter
    let EncounterLastBP: Last([USCore.BloodPressureProfile] BloodPressure
        where BloodPressure.effective.toInterval() during day of QualifyingEncounter.period
          and BloodPressure.status in { 'final', 'amended', 'corrected' }
        sort by start of effective.toInterval()
    )
    where ( ( singleton from ( EncounterLastBP.component C
            where C.code ~ "Systolic blood pressure"
        )
      ).value in Interval[120 'mm[Hg]', 129 'mm[Hg]']
        and ( singleton from ( EncounterLastBP.component C
              where C.code ~ "Diastolic blood pressure"
          )
        ).value in Interval[1 'mm[Hg]', 80 'mm[Hg]' )
    )

define "Encounter With First Hypertensive Reading SBP Greater Than Or Equal To 130 OR DBP Greater Than Or Equal To 80":
  ( "Qualifying Encounter During Measurement Period" QualifyingEncounter
      let EncounterLastBP: Last([USCore.BloodPressureProfile] BloodPressure
          where BloodPressure.effective.toInterval() during day of QualifyingEncounter.period
            and BloodPressure.status in { 'final', 'amended', 'corrected' }
          sort by start of effective.toInterval()
      )
      where ( ( singleton from ( EncounterLastBP.component C
              where C.code ~ "Systolic blood pressure"
          )
        ).value > 0 'mm[Hg]'
          and ( singleton from ( EncounterLastBP.component C
                where C.code ~ "Diastolic blood pressure"
            )
          ).value > 0 'mm[Hg]'
          and ( ( singleton from ( EncounterLastBP.component C
                  where C.code ~ "Systolic blood pressure"
              )
            ).value >= 130 'mm[Hg]'
              or ( singleton from ( EncounterLastBP.component C
                    where C.code ~ "Diastolic blood pressure"
                )
              ).value >= 80 'mm[Hg]'
          )
      )
  )
    except "Encounter With Hypertensive Reading Within Year Prior"

define "Encounter With Second Hypertensive Reading SBP Greater Than Or Equal To 140 OR DBP Greater Than Or Equal To 90":
  ( ( "Qualifying Encounter During Measurement Period" QualifyingEncounter
        let EncounterLastBP: Last([USCore.BloodPressureProfile] BloodPressure
            where BloodPressure.effective.toInterval() during day of QualifyingEncounter.period
              and BloodPressure.status in { 'final', 'amended', 'corrected' }
            sort by start of effective.toInterval()
        )
        where ( singleton from ( EncounterLastBP.component C
              where C.code ~ "Systolic blood pressure"
          )
        ).value > 0 'mm[Hg]'
          and ( singleton from ( EncounterLastBP.component C
                where C.code ~ "Diastolic blood pressure"
            )
          ).value > 0 'mm[Hg]'
          and ( ( singleton from ( EncounterLastBP.component C
                  where C.code ~ "Systolic blood pressure"
              )
            ).value >= 140 'mm[Hg]'
              or ( singleton from ( EncounterLastBP.component C
                    where C.code ~ "Diastolic blood pressure"
                )
              ).value >= 90 'mm[Hg]'
          )
    )
      intersect "Encounter With Hypertensive Reading Within Year Prior"
  )

define "Encounter With Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 Without Additional Risk Factors":
  ( ( "Qualifying Encounter Without Additional Risk Factors" QualifyingEncounterNoRisk
        let EncounterLastBP: Last([USCore.BloodPressureProfile] BloodPressure
            where BloodPressure.effective.toInterval() during day of QualifyingEncounterNoRisk.period
              and BloodPressure.status in { 'final', 'amended', 'corrected' }
            sort by start of effective.toInterval()
        )
        where ( ( singleton from ( EncounterLastBP.component C
                where C.code ~ "Systolic blood pressure"
            )
          ).value in Interval[130 'mm[Hg]', 139 'mm[Hg]']
            or ( singleton from ( EncounterLastBP.component C
                  where C.code ~ "Diastolic blood pressure"
              )
            ).value in Interval[80 'mm[Hg]', 89 'mm[Hg]']
        )
          and not ( ( singleton from ( EncounterLastBP.component C
                  where C.code ~ "Systolic blood pressure"
              )
            ).value >= 140 'mm[Hg]'
              or ( singleton from ( EncounterLastBP.component C
                    where C.code ~ "Diastolic blood pressure"
                )
              ).value >= 90 'mm[Hg]'
          )
    )
      intersect "Encounter With Hypertensive Reading Within Year Prior"
  )

define "Encounter With Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 With Additional Risk Factors":
  ( ( "Qualifying Encounter With Additional Risk Factors" RiskFactorEncounter
        let EncounterLastBP: Last([USCore.BloodPressureProfile] BloodPressure
            where BloodPressure.effective.toInterval() during day of RiskFactorEncounter.period
              and BloodPressure.status in { 'final', 'amended', 'corrected' }
            sort by start of effective.toInterval()
        )
        where ( ( singleton from ( EncounterLastBP.component C
                where C.code ~ "Systolic blood pressure"
            )
          ).value in Interval[130 'mm[Hg]', 139 'mm[Hg]']
            or ( singleton from ( EncounterLastBP.component C
                  where C.code ~ "Diastolic blood pressure"
              )
            ).value in Interval[80 'mm[Hg]', 89 'mm[Hg]']
        )
          and not ( ( singleton from ( EncounterLastBP.component C
                  where C.code ~ "Systolic blood pressure"
              )
            ).value >= 140 'mm[Hg]'
              or ( singleton from ( EncounterLastBP.component C
                    where C.code ~ "Diastolic blood pressure"
                )
              ).value >= 90 'mm[Hg]'
          )
    )
      intersect "Encounter With Hypertensive Reading Within Year Prior"
  )

define "Encounter With Hypertensive Reading Within Year Prior":
  "Qualifying Encounter During Measurement Period" QualifyingEncounter
    let EncounterLastBP: Last([USCore.BloodPressureProfile] BloodPressure
        where BloodPressure.effective.toInterval() ends 1 year or less before day of QualifyingEncounter.period.toInterval()
          and BloodPressure.status in { 'final', 'amended', 'corrected' }
        sort by start of effective.toInterval()
    )
    where ( singleton from ( EncounterLastBP.component C
          where C.code ~ "Systolic blood pressure"
      )
    ).value > 0 'mm[Hg]'
      and ( singleton from ( EncounterLastBP.component C
            where C.code ~ "Diastolic blood pressure"
        )
      ).value > 0 'mm[Hg]'
      and ( ( singleton from ( EncounterLastBP.component C
              where C.code ~ "Systolic blood pressure"
          )
        ).value >= 130 'mm[Hg]'
          or ( singleton from ( EncounterLastBP.component C
                where C.code ~ "Diastolic blood pressure"
            )
          ).value >= 80 'mm[Hg]'
      )

define "Encounter With Elevated Blood Pressure Reading SBP 120 To 129 AND DBP Less Than 80 And Interventions":
  ( "Encounter With Elevated Blood Pressure Reading SBP 120 To 129 AND DBP Less Than 80" ElevatedEncounter
      with "Follow Up With Rescreen Within 3 To 6 Months" RescreenWithin6Mo
        such that RescreenWithin6Mo.authoredOn during day of ElevatedEncounter.period
      with "NonPharmacological Interventions" NonPharmInterventions
        such that NonPharmInterventions.authoredOn during day of ElevatedEncounter.period
  )
    union ( "Encounter With Elevated Blood Pressure Reading SBP 120 To 129 AND DBP Less Than 80" ElevatedEncounter
        with "Referral To Alternate Or Primary Healthcare Professional For Hypertensive Reading" Referral
          such that Referral.authoredOn during day of ElevatedEncounter.period
    )

define "Encounter With First Hypertensive Reading SBP Greater Than Or Equal To 130 OR DBP Greater Than Or Equal To 80 And Interventions":
  ( "Encounter With First Hypertensive Reading SBP Greater Than Or Equal To 130 OR DBP Greater Than Or Equal To 80" FirstHTNEncounter
      with "First Hypertensive Reading Interventions Or Referral To Alternate Professional" FirstHTNIntervention
        such that FirstHTNIntervention.authoredOn during day of FirstHTNEncounter.period
  )
    union ( "Encounter With First Hypertensive Reading SBP Greater Than Or Equal To 130 OR DBP Greater Than Or Equal To 80" FirstHTNEncounter
        with "Referral To Alternate Or Primary Healthcare Professional For Hypertensive Reading" Referral
          such that Referral.authoredOn during day of FirstHTNEncounter.period
    )

define "First Hypertensive Reading Interventions Or Referral To Alternate Professional":
  ( "Follow Up With Rescreen Within 3 To 6 Months" SixMonthRescreen
      with "NonPharmacological Interventions" NonPharmInterventionsHTN
        such that SixMonthRescreen.authoredOn during day of "Measurement Period"
          and NonPharmInterventionsHTN.authoredOn during day of "Measurement Period"
  )
    union ( "Referral To Alternate Or Primary Healthcare Professional For Hypertensive Reading" )

define "Encounter With Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 Without Additional Risk Factors And Interventions":
  ( "Encounter With Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 Without Additional Risk Factors" SecondHTNEncounterNoRiskReading
      with "Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 Without Additional Risk Factors Interventions" EncounterInterventions
        such that EncounterInterventions.authoredOn during day of SecondHTNEncounterNoRiskReading.period
  )
    union ( "Encounter With Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 Without Additional Risk Factors" SecondHTNEncounterNoRiskReading
        with "Referral To Alternate Or Primary Healthcare Professional For Hypertensive Reading" ReferralForHTN
          such that ReferralForHTN.authoredOn during day of SecondHTNEncounterNoRiskReading.period
    )

define "Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 Without Additional Risk Factors Interventions":
  "Follow Up With Rescreen Within 3 To 6 Months" RescreenWithin6Mo
    with "Laboratory Tests Or ECG For Hypertension" LabECGIntervention
      such that RescreenWithin6Mo.authoredOn during day of "Measurement Period"
        and LabECGIntervention.authoredOn during day of "Measurement Period"
    with "NonPharmacological Interventions" NonPharmSecondIntervention
      such that NonPharmSecondIntervention.authoredOn during day of "Measurement Period"

define "Encounter With Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 With Additional Risk Factors And Interventions":
  ( "Encounter With Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 With Additional Risk Factors" SecondHTNEncounterRiskReading
      with "Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 With Additional Risk Factors Interventions" EncounterInterventions
        such that EncounterInterventions.authoredOn during day of SecondHTNEncounterRiskReading.period
  )
    union ( "Encounter With Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 With Additional Risk Factors" SecondHTNEncounterRiskReading
        with "Referral To Alternate Or Primary Healthcare Professional For Hypertensive Reading" ReferralForHTN
          such that ReferralForHTN.authoredOn during day of SecondHTNEncounterRiskReading.period
    )

define "Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 With Additional Risk Factors Interventions":
  ( [USQualityCore.ServiceRequest: "Follow Up Within 4 Weeks"] WeeksRescreen
      with "Laboratory Tests Or ECG For Hypertension" ECGLabTest
        such that WeeksRescreen.authoredOn during day of "Measurement Period"
          and ECGLabTest.authoredOn during "Measurement Period"
          and WeeksRescreen.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }
      with "NonPharmacological Interventions" HTNInterventions
        such that HTNInterventions.authoredOn during day of "Measurement Period"
      with [USQualityCore.MedicationRequest: "Pharmacologic Therapy for Hypertension"] Medications
        such that Medications.authoredOn during day of "Measurement Period"
          and Medications.status in { 'active', 'completed' }
  )

define "Encounter With Second Hypertensive Reading SBP Greater Than Or Equal To 140 OR DBP Greater Than Or Equal To 90 And Interventions":
  ( "Encounter With Second Hypertensive Reading SBP Greater Than Or Equal To 140 OR DBP Greater Than Or Equal To 90" SecondHTNEncounterReading140Over90
      with "Second Hypertensive Reading SBP Greater Than Or Equal To 140 OR DBP Greater Than Or Equal To 90 Interventions" SecondHTN140Over90Interventions
        such that SecondHTN140Over90Interventions.authoredOn during day of SecondHTNEncounterReading140Over90.period
  )
    union "Encounter With Second Hypertensive Reading SBP Greater Than Or Equal To 140 OR DBP Greater Than Or Equal To 90" SecondHTNEncounterReading140Over90
      with "Referral To Alternate Or Primary Healthcare Professional For Hypertensive Reading" ReferralToProfessional
        such that ReferralToProfessional.authoredOn during day of SecondHTNEncounterReading140Over90.period

define "Second Hypertensive Reading SBP Greater Than Or Equal To 140 OR DBP Greater Than Or Equal To 90 Interventions":
  ( [USQualityCore.ServiceRequest: "Follow Up Within 4 Weeks"] WeeksRescreen
      with "Laboratory Tests Or ECG For Hypertension" ECGLabTest
        such that WeeksRescreen.authoredOn during day of "Measurement Period"
          and ECGLabTest.authoredOn during "Measurement Period"
          and WeeksRescreen.intent in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }
      with "NonPharmacological Interventions" HTNInterventions
        such that HTNInterventions.authoredOn during day of "Measurement Period"
      with [USQualityCore.MedicationRequest: "Pharmacologic Therapy for Hypertension"] Medications
        such that Medications.authoredOn during day of "Measurement Period"
          and Medications.status in { 'active', 'completed' }
  )

define "Blood Pressure Measurement Rejected":
  ( [USQualityCore.ServiceRequest: code ~ "Blood pressure panel with all children optional"]
    union [USQualityCore.ServiceRequest: code ~ "Systolic blood pressure"]
    union [USQualityCore.ServiceRequest: code ~ "Diastolic blood pressure"] ) BPScreen
    with [USQualityCore.TaskRejected] BPScreenRejected
      such that BPScreenRejected.focus.references ( BPScreen )
        and BPScreenRejected.code ~ FHIRCommon."Fulfill"
        and ( BPScreenRejected.statusReason in "Patient Declined"
            or BPScreenRejected.statusReason in "Medical Reason"
        )

define "Encounter With Medical Reason For Not Obtaining Or Patient Declined Blood Pressure Measurement":
  "Qualifying Encounter During Measurement Period" QualifyingEncounter
    with "Blood Pressure Measurement Rejected" NoBPScreen
      such that NoBPScreen.authoredOn during day of QualifyingEncounter.period

define "Encounter With Order For Hypertension Follow Up Declined By Patient":
  ( "Encounter With Elevated Blood Pressure Reading SBP 120 To 129 AND DBP Less Than 80" ElevatedBPEncounter
      with ( "NonPharmacological Interventions Not Ordered"
        union ( ( [USQualityCore.ServiceNotRequested: "Referral to Primary Care or Alternate Provider"]
            union [USQualityCore.ServiceNotRequested: "Follow Up Within 3 to 6 Months"] ) ElevatedBPReferralFollowUpNotOrdered
            where ElevatedBPReferralFollowUpNotOrdered.status in { 'active', 'completed', 'on-hold' }
              and ElevatedBPReferralFollowUpNotOrdered.reasonRefused ( ) in "Patient Declined"
        ) ) ElevatedBPDeclinedInterventions
        such that ElevatedBPDeclinedInterventions.authoredOn during day of ElevatedBPEncounter.period
  )
    union ( "Encounter With First Hypertensive Reading SBP Greater Than Or Equal To 130 OR DBP Greater Than Or Equal To 80" FirstHTNEncounter
        with ( "NonPharmacological Interventions Not Ordered"
          union ( ( [USQualityCore.ServiceNotRequested: "Follow Up Within 3 to 6 Months"]
              union [USQualityCore.ServiceNotRequested: "Referral to Primary Care or Alternate Provider"] ) FirstHTNReferralFollowUpNotOrdered
              where FirstHTNReferralFollowUpNotOrdered.status in { 'active', 'completed', 'on-hold' }
                and FirstHTNReferralFollowUpNotOrdered.reasonRefused ( ) in "Patient Declined"
          ) ) FirstHTNDeclinedInterventions
          such that FirstHTNDeclinedInterventions.authoredOn during day of FirstHTNEncounter.period
    )
    union ( "Encounter With Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 Without Additional Risk Factors" SecondHTNEncounterNoRisk
        with "Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 Without Additional Risk Factors Interventions Declined" SecondHTNDeclinedInterventions
          such that SecondHTNDeclinedInterventions.authoredOn during day of SecondHTNEncounterNoRisk.period
    )
    union ( "Encounter With Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 With Additional Risk Factors" SecondHTNEncounterRisk
        with "Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 With Additional Risk Factors Interventions Declined" SecondHTNDeclinedInterventions
          such that SecondHTNDeclinedInterventions.authoredOn during day of SecondHTNEncounterRisk.period
    )
    union ( "Encounter With Second Hypertensive Reading SBP Greater Than Or Equal To 140 OR DBP Greater Than Or Equal To 90" SecondHTN140Over90Encounter
        with "Second Hypertensive Reading SBP Greater Than Or Equal To 140 OR DBP Greater Than Or Equal To 90 Interventions Declined" SecondHTN140Over90DeclinedInterventions
          such that SecondHTN140Over90DeclinedInterventions.authoredOn during day of SecondHTN140Over90Encounter.period
    )

define "Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 Without Additional Risk Factors Interventions Declined":
  ( ( [USQualityCore.ServiceNotRequested: "Referral to Primary Care or Alternate Provider"]
      union [USQualityCore.ServiceNotRequested: "Follow Up Within 3 to 6 Months"] ) SecondHTNDeclinedReferralAndFollowUpNoRisk
      where SecondHTNDeclinedReferralAndFollowUpNoRisk.status in { 'active', 'completed', 'on-hold' }
        and SecondHTNDeclinedReferralAndFollowUpNoRisk.reasonRefused ( ) in "Patient Declined"
  )
    union "Laboratory Tests Or ECG For Hypertension Not Ordered"
    union "NonPharmacological Interventions Not Ordered"

define "Second Hypertensive Reading SBP 130 To 139 OR DBP 80 To 89 With Additional Risk Factors Interventions Declined":
  ( ( [USQualityCore.ServiceNotRequested: "Referral to Primary Care or Alternate Provider"]
      union [USQualityCore.ServiceNotRequested: "Follow Up Within 4 Weeks"] ) SecondHTNDeclinedReferralAndFollowUpRisk
      where SecondHTNDeclinedReferralAndFollowUpRisk.status in { 'active', 'completed', 'on-hold' }
        and SecondHTNDeclinedReferralAndFollowUpRisk.reasonRefused ( ) in "Patient Declined"
  )
    union ( [USQualityCore.MedicationNotRequested: "Pharmacologic Therapy for Hypertension"] MedicationNotOrderedRisk
        where MedicationNotOrderedRisk.status in { 'active', 'completed' }
          and MedicationNotOrderedRisk.reasonCode in "Patient Declined"
    )
    union "Laboratory Tests Or ECG For Hypertension Not Ordered"
    union "NonPharmacological Interventions Not Ordered"

define "Second Hypertensive Reading SBP Greater Than Or Equal To 140 OR DBP Greater Than Or Equal To 90 Interventions Declined":
  ( ( [USQualityCore.ServiceNotRequested: "Referral to Primary Care or Alternate Provider"]
      union [USQualityCore.ServiceNotRequested: "Follow Up Within 4 Weeks"] ) SecondHTN140Over90ReferralFollowUpNotDone
      where SecondHTN140Over90ReferralFollowUpNotDone.status in { 'active', 'completed', 'on-hold' }
        and SecondHTN140Over90ReferralFollowUpNotDone.reasonRefused ( ) in "Patient Declined"
  )
    union ( [USQualityCore.MedicationNotRequested: "Pharmacologic Therapy for Hypertension"] MedicationRequestNotOrdered
        where MedicationRequestNotOrdered.status in { 'active', 'completed' }
          and MedicationRequestNotOrdered.reasonCode in "Patient Declined"
    )
    union "Laboratory Tests Or ECG For Hypertension Not Ordered"
    union "NonPharmacological Interventions Not Ordered"

/*
@description: Returns true if the given condition either has no verification status or has a verification status of confirmed, unconfirmed, provisional, or differential
*/
// Original:
//   define fluent function isVerified(condition Choice<ConditionProblemsHealthConcerns, ConditionEncounterDiagnosis>):




define fluent function isVerified(condition FHIR.Condition):
  condition.verificationStatus is not null implies ( condition.verificationStatus ~ Status."confirmed"
      or condition.verificationStatus ~ Status."unconfirmed"
      or condition.verificationStatus ~ Status."provisional"
      or condition.verificationStatus ~ Status."differential"
  )