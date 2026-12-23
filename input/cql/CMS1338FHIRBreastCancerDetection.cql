library CMS1338FHIRBreastCancerDetection version '0.3.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '0.2.001'. The version has been incremented to '0.3.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0-ballot' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0-ballot' called USCoreElements
include CQMUSQualityCoreCommon version '0.1.000' called CQMUSQualityCoreCommon // Round 2: in place of fhir.onc."us-quality-core".USQualityCoreCommon version '0.5.0' (#21)
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)

codesystem "SNOMEDCT": 'http://snomed.info/sct'

valueset "BI_RADS Categories 0, 4, and 5": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1206.67'
valueset "BI_RADS Categories 1, 2, and 3": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1206.68'
valueset "Biological Sex": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.2074.1.1.14'
valueset "Breast Cancer Biopsy and Surgical Excision": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1206.66'
valueset "Diagnostic Mammography": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1206.65'
valueset "Federal Administrative Sex": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1021.121'
valueset "MRI of the Breast": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.13883.3.3157.4068'
valueset "Screening Mammogram (Grouping)": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1206.61'
valueset "Ultrasound of the Breast": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.3157.1902'

code "Female (finding)": '248152002' from "SNOMEDCT" display 'Female (finding)'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define "Mammogram Screening Inconclusive Or Abnormal Result":
  [ObservationClinicalResult] MammogramResult
    where MammogramResult.code in "Screening Mammogram (Grouping)"
      and MammogramResult.value is not null
      and MammogramResult.value as CodeableConcept in "BI_RADS Categories 0, 4, and 5"
      and MammogramResult.status in { 'final', 'amended', 'corrected' }
      and MammogramResult.effective.toInterval ( ) during day of Interval[start of "Measurement Period", Date(year from start of "Measurement Period", 10, 31)]

define "Index Abnormal Screening Mammogram":
  First("Mammogram Screening Inconclusive Or Abnormal Result" IndexMammogram
      sort by start of effective.toInterval()
  )

define "Index Mammogram Date":
  date from start of "Index Abnormal Screening Mammogram".effective.toInterval ( )

define "40th Birthday":
  Patient.birthDate + 40 years

define "75th Birthday":
  Patient.birthDate + 75 years

define "Initial Population":
  "Index Mammogram Date" >= "40th Birthday"
    and "Index Mammogram Date" <= "75th Birthday"
    and Patient.gender = 'female'
    and exists "Mammogram Screening Inconclusive Or Abnormal Result"

define "Denominator":
  "Initial Population"

define "Follow-Up Diagnostic Mammogram":
  [ObservationClinicalResult] FollowupMammography
    where FollowupMammography.code in "Screening Mammogram (Grouping)"
      and FollowupMammography.value is not null
      and FollowupMammography.value as CodeableConcept in "BI_RADS Categories 1, 2, and 3"
      and FollowupMammography.status in { 'final', 'amended', 'corrected' }
      and FollowupMammography.effective.toInterval ( ) ends during day of "Measurement Period"

define "Follow-Up MRI Of The Breast":
  [ObservationClinicalResult] Mri
    where Mri.code in "MRI of the Breast"
      and Mri.value is not null
      and Mri.value as CodeableConcept in "BI_RADS Categories 1, 2, and 3"
      and Mri.status in { 'final', 'amended', 'corrected' }
      and Mri.effective.toInterval ( ) ends during day of "Measurement Period"

define "Follow-Up Ultrasound Of The Breast":
  [ObservationClinicalResult] Ultrasound
    where Ultrasound.code in "Ultrasound of the Breast"
      and Ultrasound.value is not null
      and Ultrasound.value as CodeableConcept in "BI_RADS Categories 1, 2, and 3"
      and Ultrasound.status in { 'final', 'amended', 'corrected' }
      and Ultrasound.effective.toInterval ( ) ends during day of "Measurement Period"

define "Has Follow-Up Supplementary Imaging Within 60 Days Of Index Abnormal Screening Mammogram":
  exists ( ( "Follow-Up Diagnostic Mammogram"
      union "Follow-Up MRI Of The Breast"
      union "Follow-Up Ultrasound Of The Breast" ) FollowupImaging
      where FollowupImaging.effective.toInterval ( ) ends during day of Interval[( "Index Abnormal Screening Mammogram".effective ) + 1 day, ( "Index Abnormal Screening Mammogram".effective ) + 60 days]
  )

define "Follow-Up Breast Biopsy Procedure":
  [Procedure: "Breast Cancer Biopsy and Surgical Excision"] BreastBiopsy
    where BreastBiopsy.performed.toInterval ( ) ends during day of "Measurement Period"

define "Has Follow-Up Breast Biopsy Procedure Within 60 Days Of The Index Abnormal Screening Mammogram":
  exists ( "Follow-Up Breast Biopsy Procedure" BreastBiopsyPerformed
      where BreastBiopsyPerformed.performed.toInterval ( ) ends during day of Interval["Index Abnormal Screening Mammogram".effective + 1 day, "Index Abnormal Screening Mammogram".effective + 60 days]
  )

define "Numerator":
  "Has Follow-Up Supplementary Imaging Within 60 Days Of Index Abnormal Screening Mammogram"
    or "Has Follow-Up Breast Biopsy Procedure Within 60 Days Of The Index Abnormal Screening Mammogram"