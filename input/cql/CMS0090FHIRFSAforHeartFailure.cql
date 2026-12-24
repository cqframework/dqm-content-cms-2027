library CMS0090FHIRFSAforHeartFailure version '1.1.000-proposed'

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
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
include Status version '2.1.000' called Status
include Hospice version '7.0.000' called Hospice

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "Heart Failure": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.376'
valueset "Office Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1001'
valueset "Virtual Encounter": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1089'
valueset "Telephone Visits": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1080'

code "Emotional score [MLHFQ]": '85609-6' from "LOINC" display 'Emotional score [MLHFQ]'
code "Kansas City Cardiomyopathy Questionnaire - 12 item [KCCQ-12]": '86923-0' from "LOINC" display 'Kansas City Cardiomyopathy Questionnaire - 12 item [KCCQ-12]'
code "Overall summary score [KCCQ-12]": '86924-8' from "LOINC" display 'Overall summary score [KCCQ-12]'
code "Overall summary score [KCCQ]": '71940-1' from "LOINC" display 'Overall summary score [KCCQ]'
code "Physical limitation score [KCCQ]": '72195-1' from "LOINC" display 'Physical limitation score [KCCQ]'
code "Physical score [MLHFQ]": '85618-7' from "LOINC" display 'Physical score [MLHFQ]'
code "PROMIS-10 Global Mental Health (GMH) score T-score": '71969-0' from "LOINC" display 'PROMIS-10 Global Mental Health (GMH) score T-score'
code "PROMIS-10 Global Physical Health (GPH) score T-score": '71971-6' from "LOINC" display 'PROMIS-10 Global Physical Health (GPH) score T-score'
code "PROMIS-29 Anxiety score T-score": '71967-4' from "LOINC" display 'PROMIS-29 Anxiety score T-score'
code "PROMIS-29 Depression score T-score": '71965-8' from "LOINC" display 'PROMIS-29 Depression score T-score'
code "PROMIS-29 Fatigue score T-score": '71963-3' from "LOINC" display 'PROMIS-29 Fatigue score T-score'
code "PROMIS-29 Pain interference score T-score": '71961-7' from "LOINC" display 'PROMIS-29 Pain interference score T-score'
code "PROMIS-29 Physical function score T-score": '71959-1' from "LOINC" display 'PROMIS-29 Physical function score T-score'
code "PROMIS-29 Satisfaction with participation in social roles score T-score": '71957-5' from "LOINC" display 'PROMIS-29 Satisfaction with participation in social roles score T-score'
code "PROMIS-29 Sleep disturbance score T-score": '71955-9' from "LOINC" display 'PROMIS-29 Sleep disturbance score T-score'
code "Quality of life score [KCCQ]": '72189-4' from "LOINC" display 'Quality of life score [KCCQ]'
code "Self-efficacy score [KCCQ]": '72190-2' from "LOINC" display 'Self-efficacy score [KCCQ]'
code "Severe cognitive impairment (finding)": '702956004' from "SNOMEDCT" display 'Severe cognitive impairment (finding)'
code "Social limitation score [KCCQ]": '72196-9' from "LOINC" display 'Social limitation score [KCCQ]'
code "Symptom stability score [KCCQ]": '72194-4' from "LOINC" display 'Symptom stability score [KCCQ]'
code "Total symptom score [KCCQ]": '72191-0' from "LOINC" display 'Total symptom score [KCCQ]'
code "VR-12 Mental component summary (MCS) score - oblique method T-score": '72026-8' from "LOINC" display 'VR-12 Mental component summary (MCS) score - oblique method T-score'
code "VR-12 Mental component summary (MCS) score - orthogonal method T-score": '72028-4' from "LOINC" display 'VR-12 Mental component summary (MCS) score - orthogonal method T-score'
code "VR-12 Physical component summary (PCS) score - oblique method T-score": '72025-0' from "LOINC" display 'VR-12 Physical component summary (PCS) score - oblique method T-score'
code "VR-12 Physical component summary (PCS) score - orthogonal method T-score": '72027-6' from "LOINC" display 'VR-12 Physical component summary (PCS) score - orthogonal method T-score'
code "VR-36 Mental component summary (MCS) score - oblique method T-score": '71990-6' from "LOINC" display 'VR-36 Mental component summary (MCS) score - oblique method T-score'
code "VR-36 Mental component summary (MCS) score - orthogonal method T-score": '72008-6' from "LOINC" display 'VR-36 Mental component summary (MCS) score - orthogonal method T-score'
code "VR-36 Physical component summary (PCS) score - oblique method T-score": '71989-8' from "LOINC" display 'VR-36 Physical component summary (PCS) score - oblique method T-score'
code "VR-36 Physical component summary (PCS) score - orthogonal method T-score": '72007-8' from "LOINC" display 'VR-36 Physical component summary (PCS) score - orthogonal method T-score'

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
  AgeInYearsAt(date from start of "Measurement Period") >= 18
    and exists (
      // Original:
      //   ( ( [ConditionProblemsHealthConcerns: "Heart Failure"]
      //       union [ConditionEncounterDiagnosis: "Heart Failure"]
      //   ).verified ( ) )
      
      
      
      ( ( [FHIR.Condition: "Heart Failure"] ).verified ( ) ) HeartFailure
        where HeartFailure.prevalencePeriod ( ) overlaps before "Measurement Period"
    )
    and exists ( "Two Outpatient Encounters During Measurement Period" )

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  Hospice."Has Hospice Services"
    or exists (
      // Original:
      //   ( ( [ConditionProblemsHealthConcerns: "Severe cognitive impairment (finding)"]
      //       union [ConditionEncounterDiagnosis: "Severe cognitive impairment (finding)"]
      //   ).verified ( ) )
      
      
      
      ( ( [FHIR.Condition: "Severe cognitive impairment (finding)"] ).verified ( ) ) SevereCognitiveImpairment
        where SevereCognitiveImpairment.prevalencePeriod ( ) overlaps "Measurement Period"
    )

define "Numerator":
  ( "Has Encounter With Initial And Follow Up PROMIS10 Assessments" )
    or ( "Has Encounter With Initial And Follow Up PROMIS29 Assessments" )
    or ( "Has Encounter With Initial And Follow Up VR12 Oblique Assessments" )
    or ( "Has Encounter With Initial And Follow Up VR12 Orthogonal Assessments" )
    or ( "Has Encounter With Initial And Follow Up VR36 Oblique Assessments" )
    or ( "Has Encounter With Initial And Follow Up VR36 Orthogonal Assessments" )
    or ( "Has Encounter With Initial And Follow Up MLHFQ Assessments" )
    or ( "Has Encounter With Initial And Follow Up KCCQ12 Assessments" )
    or ( "Has Encounter With Initial And Follow Up KCCQ Domain Score Assessments" )
    or ( "Has Encounter With Initial And Follow Up KCCQ Total Score Assessments" )

define "Two Outpatient Encounters During Measurement Period":
  "Qualifying Encounters" OfficeVisit1
    with "Qualifying Encounters" OfficeVisit2
      such that OfficeVisit2.period starts 1 day or more after day of end of OfficeVisit1.period

define "Qualifying Encounters":
  ( ( [USQualityCore.Encounter: "Office Visit"]
      union [USQualityCore.Encounter: "Telephone Visits"]
      union [USQualityCore.Encounter: "Virtual Encounter"]
  ).isEncounterPerformed ( ) ) ValidEncounters
    where ValidEncounters.period during day of "Measurement Period"

define "Has Encounter With Initial And Follow Up PROMIS10 Assessments":
  exists ( "Qualifying Encounters" ValidEncounters
      with "Date PROMIS10 Total Assessment Completed" InitialPROMIS10Date
        such that InitialPROMIS10Date 14 days or less on or before day of end of ValidEncounters.period
          and exists ( "Date PROMIS10 Total Assessment Completed" FollowUpPROMIS10Date
              where date from FollowUpPROMIS10Date during day of Interval[date from InitialPROMIS10Date + 30 days, date from InitialPROMIS10Date + 180 days]
          )
      where ValidEncounters.period ends 180 days or more before day of end of "Measurement Period"
  )

define "Date PROMIS10 Total Assessment Completed":
  ( ( [USQualityCore.ObservationScreeningAssessment: "PROMIS-10 Global Mental Health (GMH) score T-score"] ).isAssessmentPerformed ( ) ) PROMIS10MentalScore
    let PROMIS10MentalScoreDate: date from start of PROMIS10MentalScore.effective.toInterval ( )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "PROMIS-10 Global Physical Health (GPH) score T-score"] ).isAssessmentPerformed ( ) ) PROMIS10PhysicalScore
      such that PROMIS10PhysicalScore.isAssessedSameDayAs ( PROMIS10MentalScoreDate )
    where PROMIS10MentalScore.value is not null
    return PROMIS10MentalScoreDate

define "Has Encounter With Initial And Follow Up PROMIS29 Assessments":
  exists ( "Qualifying Encounters" ValidEncounters
      with "Date PROMIS29 Total Assessment Completed" InitialPROMIS29Date
        such that InitialPROMIS29Date 14 days or less on or before day of end of ValidEncounters.period
          and exists ( "Date PROMIS29 Total Assessment Completed" FollowUpPROMIS29Date
              where date from FollowUpPROMIS29Date during day of Interval[date from InitialPROMIS29Date + 30 days, date from InitialPROMIS29Date + 180 days]
          )
      where ValidEncounters.period ends 180 days or more before day of end of "Measurement Period"
  )

define "Date PROMIS29 Total Assessment Completed":
  ( ( [USQualityCore.ObservationScreeningAssessment: "PROMIS-29 Sleep disturbance score T-score"] ).isAssessmentPerformed ( ) ) Promis29Sleep
    let Promis29SleepDate: date from start of Promis29Sleep.effective.toInterval ( )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "PROMIS-29 Satisfaction with participation in social roles score T-score"] ).isAssessmentPerformed ( ) ) Promis29SocialRoles
      such that Promis29SocialRoles.isAssessedSameDayAs ( Promis29SleepDate )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "PROMIS-29 Physical function score T-score"] ).isAssessmentPerformed ( ) ) Promis29Physical
      such that Promis29Physical.isAssessedSameDayAs ( Promis29SleepDate )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "PROMIS-29 Pain interference score T-score"] ).isAssessmentPerformed ( ) ) Promis29Pain
      such that Promis29Pain.isAssessedSameDayAs ( Promis29SleepDate )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "PROMIS-29 Fatigue score T-score"] ).isAssessmentPerformed ( ) ) Promis29Fatigue
      such that Promis29Fatigue.isAssessedSameDayAs ( Promis29SleepDate )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "PROMIS-29 Depression score T-score"] ).isAssessmentPerformed ( ) ) Promis29Depression
      such that Promis29Depression.isAssessedSameDayAs ( Promis29SleepDate )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "PROMIS-29 Anxiety score T-score"] ).isAssessmentPerformed ( ) ) Promis29Anxiety
      such that Promis29Anxiety.isAssessedSameDayAs ( Promis29SleepDate )
    where Promis29Sleep.value is not null
    return Promis29SleepDate

define "Has Encounter With Initial And Follow Up VR12 Oblique Assessments":
  exists ( "Qualifying Encounters" ValidEncounters
      with "Date VR12 Oblique Total Assessment Completed" InitialVR12ObliqueDate
        such that InitialVR12ObliqueDate 14 days or less on or before day of end of ValidEncounters.period
          and exists ( "Date VR12 Oblique Total Assessment Completed" FollowUpVR12ObliqueDate
              where date from FollowUpVR12ObliqueDate during day of Interval[date from InitialVR12ObliqueDate + 30 days, date from InitialVR12ObliqueDate + 180 days]
          )
      where ValidEncounters.period ends 180 days or more before day of end of "Measurement Period"
  )

define "Date VR12 Oblique Total Assessment Completed":
  ( ( [USQualityCore.ObservationScreeningAssessment: "VR-12 Mental component summary (MCS) score - oblique method T-score"] ).isAssessmentPerformed ( ) ) VR12MentalAssessment
    let VR12MentalAssessmentDate: date from start of VR12MentalAssessment.effective.toInterval ( )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "VR-12 Physical component summary (PCS) score - oblique method T-score"] ).isAssessmentPerformed ( ) ) VR12PhysicalAssessment
      such that VR12PhysicalAssessment.isAssessedSameDayAs ( VR12MentalAssessmentDate )
    where VR12MentalAssessment.value is not null
    return VR12MentalAssessmentDate

define "Has Encounter With Initial And Follow Up VR12 Orthogonal Assessments":
  exists ( "Qualifying Encounters" ValidEncounters
      with "Date VR12 Orthogonal Total Assessment Completed" InitialVR12OrthogonalDate
        such that InitialVR12OrthogonalDate 14 days or less on or before day of end of ValidEncounters.period
          and exists ( "Date VR12 Orthogonal Total Assessment Completed" FollowUpVR12OrthogonalDate
              where date from FollowUpVR12OrthogonalDate during day of Interval[date from InitialVR12OrthogonalDate + 30 days, date from InitialVR12OrthogonalDate + 180 days]
          )
      where ValidEncounters.period ends 180 days or more before day of end of "Measurement Period"
  )

define "Date VR12 Orthogonal Total Assessment Completed":
  ( ( [USQualityCore.ObservationScreeningAssessment: "VR-12 Mental component summary (MCS) score - orthogonal method T-score"] ).isAssessmentPerformed ( ) ) VR12MentalAssessment
    let VR12MentalAssessmentDate: date from start of VR12MentalAssessment.effective.toInterval ( )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "VR-12 Physical component summary (PCS) score - orthogonal method T-score"] ).isAssessmentPerformed ( ) ) VR12PhysicalAssessment
      such that VR12PhysicalAssessment.isAssessedSameDayAs ( VR12MentalAssessmentDate )
    where VR12MentalAssessment.value is not null
    return VR12MentalAssessmentDate

define "Has Encounter With Initial And Follow Up VR36 Oblique Assessments":
  exists ( "Qualifying Encounters" ValidEncounters
      with "Date VR36 Oblique Total Assessment Completed" InitialVR36ObliqueDate
        such that InitialVR36ObliqueDate 14 days or less on or before day of end of ValidEncounters.period
          and exists ( "Date VR36 Oblique Total Assessment Completed" FollowUpVR36ObliqueDate
              where date from FollowUpVR36ObliqueDate during day of Interval[date from InitialVR36ObliqueDate + 30 days, date from InitialVR36ObliqueDate + 180 days]
          )
      where ValidEncounters.period ends 180 days or more before day of end of "Measurement Period"
  )

define "Date VR36 Oblique Total Assessment Completed":
  ( ( [USQualityCore.ObservationScreeningAssessment: "VR-36 Mental component summary (MCS) score - oblique method T-score"] ).isAssessmentPerformed ( ) ) VR36MentalAssessment
    let VR36MentalAssessmentDate: date from start of VR36MentalAssessment.effective.toInterval ( )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "VR-36 Physical component summary (PCS) score - oblique method T-score"] ).isAssessmentPerformed ( ) ) VR36PhysicalAssessment
      such that VR36PhysicalAssessment.isAssessedSameDayAs ( VR36MentalAssessmentDate )
    where VR36MentalAssessment.value is not null
    return VR36MentalAssessmentDate

define "Has Encounter With Initial And Follow Up VR36 Orthogonal Assessments":
  exists ( "Qualifying Encounters" ValidEncounters
      with "Date VR36 Orthogonal Total Assessment Completed" InitialVR36OrthogonalDate
        such that InitialVR36OrthogonalDate 14 days or less on or before day of end of ValidEncounters.period
          and exists ( "Date VR36 Orthogonal Total Assessment Completed" FollowUpVR36OrthogonalDate
              where date from FollowUpVR36OrthogonalDate during day of Interval[date from InitialVR36OrthogonalDate + 30 days, date from InitialVR36OrthogonalDate + 180 days]
          )
      where ValidEncounters.period ends 180 days or more before day of end of "Measurement Period"
  )

define "Date VR36 Orthogonal Total Assessment Completed":
  ( ( [USQualityCore.ObservationScreeningAssessment: "VR-36 Mental component summary (MCS) score - orthogonal method T-score"] ).isAssessmentPerformed ( ) ) VR36MentalAssessment
    let VR36MentalAssessmentDate: date from start of VR36MentalAssessment.effective.toInterval ( )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "VR-36 Physical component summary (PCS) score - orthogonal method T-score"] ).isAssessmentPerformed ( ) ) VR36PhysicalAssessment
      such that VR36PhysicalAssessment.isAssessedSameDayAs ( VR36MentalAssessmentDate )
    where VR36MentalAssessment.value is not null
    return VR36MentalAssessmentDate

define "Has Encounter With Initial And Follow Up MLHFQ Assessments":
  exists ( "Qualifying Encounters" ValidEncounters
      with "Date MLHFQ Total Assessment Completed" InitialMLHFQDate
        such that InitialMLHFQDate 14 days or less on or before day of end of ValidEncounters.period
          and exists ( "Date MLHFQ Total Assessment Completed" FollowUpMLHFQDate
              where date from FollowUpMLHFQDate during day of Interval[date from InitialMLHFQDate + 30 days, date from InitialMLHFQDate + 180 days]
          )
      where ValidEncounters.period ends 180 days or more before day of end of "Measurement Period"
  )

define "Date MLHFQ Total Assessment Completed":
  ( ( [USQualityCore.ObservationScreeningAssessment: "Physical score [MLHFQ]"] ).isAssessmentPerformed ( ) ) MLHFQPhysical
    let MLHFQPhysicalDate: date from start of MLHFQPhysical.effective.toInterval ( )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "Emotional score [MLHFQ]"] ).isAssessmentPerformed ( ) ) MLHFQEmotional
      such that MLHFQEmotional.isAssessedSameDayAs ( MLHFQPhysicalDate )
    where MLHFQPhysical.value is not null
    return MLHFQPhysicalDate

define "Has Encounter With Initial And Follow Up KCCQ12 Assessments":
  exists ( "Qualifying Encounters" ValidEncounters
      with "Date KCCQ12 Total Assessment Completed" InitialKCCQ12Date
        such that InitialKCCQ12Date 14 days or less on or before day of end of ValidEncounters.period
          and exists ( "Date KCCQ12 Total Assessment Completed" FollowUpKCCQ12Date
              where date from FollowUpKCCQ12Date during day of Interval[date from InitialKCCQ12Date + 30 days, date from InitialKCCQ12Date + 180 days]
          )
      where ValidEncounters.period ends 180 days or more before day of end of "Measurement Period"
  )

define "Date KCCQ12 Total Assessment Completed":
  ( ( [USQualityCore.ObservationScreeningAssessment: "Kansas City Cardiomyopathy Questionnaire - 12 item [KCCQ-12]"] ).isAssessmentPerformed ( ) ) KCCQ12Item
    let KCCQ12ItemDate: date from start of KCCQ12Item.effective.toInterval ( )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "Overall summary score [KCCQ-12]"] ).isAssessmentPerformed ( ) ) KCCQ12Summary
      such that KCCQ12Summary.isAssessedSameDayAs ( KCCQ12ItemDate )
    where KCCQ12Item.value is not null
    return KCCQ12ItemDate

define "Has Encounter With Initial And Follow Up KCCQ Domain Score Assessments":
  exists ( "Qualifying Encounters" ValidEncounters
      with "Date KCCQ Domain Assessment Completed" InitialKCCQAssessmentDate
        such that InitialKCCQAssessmentDate 14 days or less on or before day of end of ValidEncounters.period
          and exists ( "Date KCCQ Domain Assessment Completed" FollowUpKCCQAssessmentDate
              where date from FollowUpKCCQAssessmentDate during day of Interval[date from InitialKCCQAssessmentDate + 30 days, date from InitialKCCQAssessmentDate + 180 days]
          )
      where ValidEncounters.period ends 180 days or more before day of end of "Measurement Period"
  )

define "Date KCCQ Domain Assessment Completed":
  ( ( [USQualityCore.ObservationScreeningAssessment: "Quality of life score [KCCQ]"] ).isAssessmentPerformed ( ) ) KCCQLifeQuality
    let KCCQLifeQualityDate: date from start of KCCQLifeQuality.effective.toInterval ( )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "Symptom stability score [KCCQ]"] ).isAssessmentPerformed ( ) ) KCCQSymptomStability
      such that KCCQSymptomStability.isAssessedSameDayAs ( KCCQLifeQualityDate )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "Self-efficacy score [KCCQ]"] ).isAssessmentPerformed ( ) ) KCCQSelfEfficacy
      such that KCCQSelfEfficacy.isAssessedSameDayAs ( KCCQLifeQualityDate )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "Total symptom score [KCCQ]"] ).isAssessmentPerformed ( ) ) KCCQSymptoms
      such that KCCQSymptoms.isAssessedSameDayAs ( KCCQLifeQualityDate )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "Physical limitation score [KCCQ]"] ).isAssessmentPerformed ( ) ) KCCQPhysicalLimits
      such that KCCQPhysicalLimits.isAssessedSameDayAs ( KCCQLifeQualityDate )
    with ( ( [USQualityCore.ObservationScreeningAssessment: "Social limitation score [KCCQ]"] ).isAssessmentPerformed ( ) ) KCCQSocialLimits
      such that KCCQSocialLimits.isAssessedSameDayAs ( KCCQLifeQualityDate )
    where KCCQLifeQuality.value is not null
    return KCCQLifeQualityDate

define "Has Encounter With Initial And Follow Up KCCQ Total Score Assessments":
  exists ( "Qualifying Encounters" ValidEncounters
      with "Date KCCQ Total Assessment Completed" InitialKCCQTotalScore
        such that InitialKCCQTotalScore 14 days or less on or before day of end of ValidEncounters.period
          and exists ( "Date KCCQ Total Assessment Completed" FollowUpKCCQTotalScore
              where date from FollowUpKCCQTotalScore during day of Interval[date from InitialKCCQTotalScore + 30 days, date from InitialKCCQTotalScore + 180 days]
          )
      where ValidEncounters.period ends 180 days or more before day of end of "Measurement Period"
  )

define "Date KCCQ Total Assessment Completed":
  ( ( [USQualityCore.ObservationScreeningAssessment: "Overall summary score [KCCQ]"] ).isAssessmentPerformed ( ) ) KCCQSummaryScore
    where KCCQSummaryScore.value is not null
    return date from start of KCCQSummaryScore.effective.toInterval ( )

define fluent function isAssessedSameDayAs(assessment USQualityCore.ObservationScreeningAssessment, theDay Date):
  theDay same day as date from start of assessment.effective.toInterval ( )
    and assessment.value is not null