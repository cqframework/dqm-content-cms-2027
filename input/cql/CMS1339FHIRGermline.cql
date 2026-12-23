library CMS1339FHIRGermline version '0.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '0.0.002'. The version has been incremented to '0.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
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

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'

code "Acinar cell carcinoma (morphologic abnormality)": '45410002' from "SNOMEDCT" display 'Acinar cell carcinoma (morphologic abnormality)'
code "Adenocarcinoma (morphologic abnormality)": '1187332001' from "SNOMEDCT" display 'Adenocarcinoma (morphologic abnormality)'
code "Cancer staging (tumor staging)": '258232002' from "SNOMEDCT" display 'Cancer staging (tumor staging)'
code "Female (finding)": '248152002' from "SNOMEDCT" display 'Female (finding)'
code "Hereditary cancer multigene analysis in Blood or Tissue by Molecular genetics method": '97656-3' from "LOINC" display 'Hereditary cancer multigene analysis in Blood or Tissue by Molecular genetics method'
code "Male (finding)": '248153007' from "SNOMEDCT" display 'Male (finding)'
code "Referral to genetic counselor (procedure)": '306250006' from "SNOMEDCT" display 'Referral to genetic counselor (procedure)'

valueset "Breast Cancer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1116.185'
valueset "Breast Cancer Male": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.1444.5.252'
valueset "Cancer Stage 4": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.1444.5.240'
valueset "Cancer Stage M1": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.1444.5.241'
valueset "Estrogen_receptor_labtest": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1260.356'
valueset "Ethnicity": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.837'
valueset "Family History of Selected Cancers": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.1444.5.272'
valueset "Federal Administrative Sex": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1021.121'
valueset "Genetic Counseling": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.1444.5.254'
valueset "HER2 Presence in Tissue": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.1444.5.207'
valueset "Negative Result": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1116.292'
valueset "Office Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1001'
valueset "Ovarian Cancer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1116.536'
valueset "Pancreatic Cancer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.1444.5.214'
valueset "Patient Declined Or Refused Genetic Testing": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.1444.3.269'
valueset "Payer Type": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.3591'
valueset "Progesterone_receptor_labtest": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1260.354'
valueset "Prostate Cancer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.319'
valueset "Race": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.114222.4.11.836'
valueset "Secondary Cancer": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.1444.5.253'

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

define "Initial Population 1":
  "First Eligible New Primary Cancer Diagnosis" is not null
    and "Has At Least Two Visits During Measurement Period"
    and not exists ( "Pancreatic Cancer Diagnosis Date" PancreaticCaDate
        where PancreaticCaDate before "First Eligible New Primary Cancer Diagnosis Date"
    )

define "Denominator 1":
  "Initial Population 1"

define "Initial Population 2":
  "Aged 18 Or Older Newly Diagnosed Pancreatic Cancer" is not null
    and "Has At Least Two Visits During Measurement Period"
    and exists ( "Pancreatic Cancer Diagnosis Date" PancreaticCaDate
        where PancreaticCaDate before "First Eligible New Primary Cancer Diagnosis Date"
    )

define "Denominator 2":
  "Initial Population 2"

define "Denominator Exclusions 1":
  exists ( "Presence Of Germline Test Result" GermlineTesting
      with "First Eligible New Primary Cancer Diagnosis" FirstCancerDx
        such that GermlineTesting.issued before day of start of FirstCancerDx.onset.toInterval ( )
  )

define "Denominator Exclusions 2":
  exists ( "Presence Of Germline Test Result" GermlineTesting
      with "Aged 18 Or Older Newly Diagnosed Pancreatic Cancer" FirstPancreaticCaDx
        such that GermlineTesting.issued before day of start of FirstPancreaticCaDx.onset.toInterval ( )
  )

define "Numerator 1":
  exists ( "Presence Of Germline Test Result" GermlineTesting
      with "First Eligible New Primary Cancer Diagnosis" FirstCancerDx
        such that GermlineTesting.issued 6 months or less on or after day of start of FirstCancerDx.onset.toInterval ( )
  )

define "Numerator 2":
  exists ( "Presence Of Germline Test Result" GermlineTesting
      with "Aged 18 Or Older Newly Diagnosed Pancreatic Cancer" FirstPancreaticCaDx
        such that GermlineTesting.issued 3 months or less on or after day of start of FirstPancreaticCaDx.onset.toInterval ( )
  )

define "Numerator 3":
  not "Numerator 1"
    and exists ( "Germline Testing Order Or Visit With Genetic Counseling Or Referral To Genetic Counseling Or Decline Testing" GerlimeOrderVisitReferDecline
        with "First Eligible New Primary Cancer Diagnosis" FirstCancerDx
          such that ( GerlimeOrderVisitReferDecline.authoredOn 6 months or less on or after day of start of FirstCancerDx.onset.toInterval ( )
              or GerlimeOrderVisitReferDecline.period starts 6 months or less on or after day of start of FirstCancerDx.onset.toInterval ( )
          )
    )

define "Numerator 4":
  not "Numerator 2"
    and exists ( "Germline Testing Order Or Visit With Genetic Counseling Or Referral To Genetic Counseling Or Decline Testing" GerlimeOrderVisitReferDecline
        with "Aged 18 Or Older Newly Diagnosed Pancreatic Cancer" FirstPancreaticCaDx
          such that ( GerlimeOrderVisitReferDecline.authoredOn 3 months or less on or after day of start of FirstPancreaticCaDx.onset.toInterval ( )
              or GerlimeOrderVisitReferDecline.period starts 3 months or less on or after day of start of FirstPancreaticCaDx.onset.toInterval ( )
          )
    )

define "Germline Testing Order Or Visit With Genetic Counseling Or Referral To Genetic Counseling Or Decline Testing":
  "Order Of Germline Testing"
    union "Visit With Genetic Counseling"
    union "Referral To Genetic Counseling"
    union "Documentation Of Patient Decline Or Refusal Of Germline Testing"

define "Female With Newly Diagnosed Breast Cancer":
  ( [USQualityCore.ConditionProblemsHealthConcerns: "Breast Cancer"]
    union [USQualityCore.ConditionEncounterDiagnosis: "Breast Cancer"] ) BreastCancerDx
    where Count(([USQualityCore.ConditionProblemsHealthConcerns: "Breast Cancer"]
        union [USQualityCore.ConditionEncounterDiagnosis: "Breast Cancer"]) PriorBreastCaDx
        where start of PriorBreastCaDx.onset.toInterval() before(start of "Measurement Period" - 6 months)
    ) = 0
      and start of BreastCancerDx.onset.toInterval ( ) during Interval[start of "Measurement Period" - 6 months, start of "Measurement Period" + 6 months )
      and Patient.gender = 'female'

define "Female Aged 18 Through 65 Newly Diagnosed With Breast Cancer":
  "Female With Newly Diagnosed Breast Cancer" FemaleNewBreastCaDx
    where AgeInYearsAt(date from start of FemaleNewBreastCaDx.onset.toInterval()) in Interval[18, 65]

define "Female Aged 66 And Older Newly Diagnosed With Breast Cancer":
  "Female With Newly Diagnosed Breast Cancer" FemaleNewBreastCaDx
    where AgeInYearsAt(date from start of FemaleNewBreastCaDx.onset.toInterval()) >= 66

define "Female Aged 66 And Older With Triple-Negative Or Stage IV Or Family History Of Breast Cancer":
  "Female Aged 66 And Older Newly Diagnosed With Breast Cancer" FirstEverBreastCancer
    where exists ( [USQualityCore.LaboratoryResultObservation: "Estrogen_receptor_labtest"] ERTest
        where FHIRHelpers.ToConcept ( ERTest.value ) in "Negative Result"
          and ERTest.issued 6 months or less on or after day of start of FirstEverBreastCancer.onset.toInterval ( )
          and ERTest.status in { 'final', 'amended', 'corrected' }
    )
      and exists ( [USQualityCore.LaboratoryResultObservation: "Progesterone_receptor_labtest"] PRTest
          where FHIRHelpers.ToConcept ( PRTest.value ) in "Negative Result"
            and PRTest.issued 6 months or less on or after day of start of FirstEverBreastCancer.onset.toInterval ( )
            and PRTest.status in { 'final', 'amended', 'corrected' }
      )
      and exists ( [USQualityCore.LaboratoryResultObservation: "HER2 Presence in Tissue"] HER2Test
          where FHIRHelpers.ToConcept ( HER2Test.value ) in "Negative Result"
            and HER2Test.issued 6 months or less on or after day of start of FirstEverBreastCancer.onset.toInterval ( )
            and HER2Test.status in { 'final', 'amended', 'corrected' }
      )
      or exists ( [USQualityCore.Procedure: "Cancer staging (tumor staging)"] CancerStaging
          where ( CancerStaging.outcome in "Cancer Stage 4"
              or CancerStaging.outcome in "Cancer Stage M1"
          )
            and CancerStaging.performed.toInterval ( ) starts on or after day of start of FirstEverBreastCancer.onset.toInterval ( )
            and CancerStaging.status = 'completed'
      )
      or exists ( ( [USQualityCore.ConditionEncounterDiagnosis: "Secondary Cancer"]
          union [USQualityCore.ConditionProblemsHealthConcerns: "Secondary Cancer"] ) SecondaryCa
          where SecondaryCa.onset.toInterval ( ) starts same day as start of FirstEverBreastCancer.onset.toInterval ( )
      )
      or exists ( ( [USQualityCore.ConditionEncounterDiagnosis: "Family History of Selected Cancers"]
          union [USQualityCore.ConditionProblemsHealthConcerns: "Family History of Selected Cancers"] ) FamilyHxCancer
          where FamilyHxCancer.recordedDate on or before end of FirstEverBreastCancer.onset.toInterval ( )
      )

define "Male Aged 18 Or Older Newly Diagnosed With Breast Cancer":
  ( [USQualityCore.ConditionProblemsHealthConcerns: "Breast Cancer Male"]
    union [USQualityCore.ConditionEncounterDiagnosis: "Breast Cancer Male"] ) MaleBreastCa
    where Count(([USQualityCore.ConditionProblemsHealthConcerns: "Breast Cancer Male"]
        union [USQualityCore.ConditionEncounterDiagnosis: "Breast Cancer Male"]) PriorMaleBreastCa
        where start of PriorMaleBreastCa.onset.toInterval() before(start of "Measurement Period" - 6 months)
    ) = 0
      and AgeInYearsAt(date from start of MaleBreastCa.onset.toInterval()) >= 18
      and MaleBreastCa.onset.toInterval ( ) starts during Interval[start of "Measurement Period" - 6 months, start of "Measurement Period" + 6 months )
      and Patient.gender = 'male'

define "Aged 18 Or Older Newly Diagnosed Prostate Cancer":
  ( [USQualityCore.ConditionProblemsHealthConcerns: "Prostate Cancer"]
    union [USQualityCore.ConditionProblemsHealthConcerns: "Prostate Cancer"] ) ProstateCa
    where Count(([USQualityCore.ConditionProblemsHealthConcerns: "Prostate Cancer"]
        union [USQualityCore.ConditionProblemsHealthConcerns: "Prostate Cancer"]) PriorProstateCa
        where start of PriorProstateCa.onset.toInterval() before(start of "Measurement Period" - 6 months)
    ) = 0
      and AgeInYearsAt(date from start of ProstateCa.onset.toInterval()) >= 18
      and ProstateCa.onset.toInterval ( ) starts during Interval[start of "Measurement Period" - 6 months, start of "Measurement Period" + 6 months )

define "Stage IV Prostate Cancer":
  [USQualityCore.Procedure: "Cancer staging (tumor staging)"] CancerStaging
    where ( CancerStaging.outcome in "Cancer Stage 4"
        or CancerStaging.outcome in "Cancer Stage M1"
    )
      and CancerStaging.status = 'completed'

define "Aged 18 Or Older Newly Diagnosed Metastatic Or Stage 4 Prostate Cancer":
  "Aged 18 Or Older Newly Diagnosed Prostate Cancer" FirstEverProstateCancer
    where exists ( ( [USQualityCore.ConditionProblemsHealthConcerns: "Secondary Cancer"]
        union [USQualityCore.ConditionEncounterDiagnosis: "Secondary Cancer"] ) MetastaticCancer
        where MetastaticCancer.onset.toInterval ( ) starts same day as start of FirstEverProstateCancer.onset.toInterval ( )
    )
      or exists ( "Stage IV Prostate Cancer" Stage4ProstateCancer
          where Stage4ProstateCancer.performed.toInterval ( ) starts on or after day of start of FirstEverProstateCancer.onset.toInterval ( )
      )

define "Aged 18 Or Older Newly Diagnosed Non Metastatic Prostate Cancer With Family History Of Prostate Cancer":
  "Aged 18 Or Older Newly Diagnosed Prostate Cancer" FirstEverProstateCancer
    where exists ( ( [USQualityCore.ConditionEncounterDiagnosis: "Family History of Selected Cancers"]
        union [USQualityCore.ConditionProblemsHealthConcerns: "Family History of Selected Cancers"] ) FamilyHxCancer
        where FamilyHxCancer.recordedDate on or before end of FirstEverProstateCancer.onset.toInterval ( )
    )
      and not exists ( ( ( [USQualityCore.ConditionProblemsHealthConcerns: "Secondary Cancer"]
            union [USQualityCore.ConditionEncounterDiagnosis: "Secondary Cancer"] ) MetastaticCancer
            where MetastaticCancer.onset.toInterval ( ) starts same day as start of FirstEverProstateCancer.onset.toInterval ( )
        )
          union ( "Stage IV Prostate Cancer" Stage4ProstateCancer
              where Stage4ProstateCancer.performed.toInterval ( ) starts on or after day of start of FirstEverProstateCancer.onset.toInterval ( )
          )
      )

define "Aged 18 Or Older Newly Diagnosed Ovarian Cancer":
  ( [USQualityCore.ConditionProblemsHealthConcerns: "Ovarian Cancer"]
    union [USQualityCore.ConditionEncounterDiagnosis: "Ovarian Cancer"] ) OvarianCa
    where Count(([USQualityCore.ConditionProblemsHealthConcerns: "Ovarian Cancer"]
        union [USQualityCore.ConditionEncounterDiagnosis: "Ovarian Cancer"]) PriorOvarianCa
        where start of PriorOvarianCa.onset.toInterval() before(start of "Measurement Period" - 6 months)
    ) = 0
      and AgeInYearsAt(date from start of OvarianCa.onset.toInterval()) >= 18
      and OvarianCa.onset.toInterval ( ) starts during Interval[start of "Measurement Period" - 6 months, start of "Measurement Period" + 6 months]

define "Aged 18 Or Older Newly Diagnosed Pancreatic Cancer":
  ( [USQualityCore.ConditionProblemsHealthConcerns: "Pancreatic Cancer"]
    union [USQualityCore.ConditionEncounterDiagnosis: "Pancreatic Cancer"] ) PancreasCa
    where Count(([USQualityCore.ConditionProblemsHealthConcerns: "Pancreatic Cancer"]
        union [USQualityCore.ConditionEncounterDiagnosis: "Pancreatic Cancer"]) PriorPancreasCa
        where start of PriorPancreasCa.onset.toInterval() before(start of "Measurement Period" - 6 months)
    ) = 0
      and AgeInYearsAt(date from start of PancreasCa.onset.toInterval()) >= 18
      and PancreasCa.onset.toInterval ( ) starts during Interval[start of "Measurement Period" - 6 months, start of "Measurement Period" + 6 months]
      and exists ( ( [USQualityCore.ConditionProblemsHealthConcerns: "Adenocarcinoma (morphologic abnormality)"]
          union [USQualityCore.ConditionEncounterDiagnosis: "Adenocarcinoma (morphologic abnormality)"]
          union [USQualityCore.ConditionProblemsHealthConcerns: "Acinar cell carcinoma (morphologic abnormality)"]
          union [USQualityCore.ConditionEncounterDiagnosis: "Acinar cell carcinoma (morphologic abnormality)"] ) PancreasCaHistology
          where PancreasCaHistology.onset.toInterval ( ) starts on or after day of start of PancreasCa.onset.toInterval ( )
      )

define "First Eligible New Primary Cancer Diagnosis":
  First(("Female Aged 18 Through 65 Newly Diagnosed With Breast Cancer"
      union "Female Aged 66 And Older With Triple-Negative Or Stage IV Or Family History Of Breast Cancer"
      union "Male Aged 18 Or Older Newly Diagnosed With Breast Cancer"
      union "Aged 18 Or Older Newly Diagnosed Non Metastatic Prostate Cancer With Family History Of Prostate Cancer"
      union "Aged 18 Or Older Newly Diagnosed Metastatic Or Stage 4 Prostate Cancer"
      union "Aged 18 Or Older Newly Diagnosed Ovarian Cancer") AllCancers
      sort by start of onset.toInterval()
  )

define "Has At Least Two Visits During Measurement Period":
  Count(([USQualityCore.Encounter: "Office Visit"]) ValidEncounter
      where ValidEncounter.period during "Measurement Period"
        and ValidEncounter.status = 'finished'
  ) >= 2

define "Pancreatic Cancer Diagnosis Date":
  "Aged 18 Or Older Newly Diagnosed Pancreatic Cancer" PancreasCancer
    return start of PancreasCancer.onset.toInterval ( )

define "First Eligible New Primary Cancer Diagnosis Date":
  "First Eligible New Primary Cancer Diagnosis" FirstEligibleCancer
    return start of FirstEligibleCancer.onset.toInterval ( )

define "Order Of Germline Testing":
  [USQualityCore.ServiceRequest: "Hereditary cancer multigene analysis in Blood or Tissue by Molecular genetics method"] GermlineTestOrdered
    where GermlineTestOrdered.intent = 'order'
      and GermlineTestOrdered.status in { 'active', 'completed' }

define "Presence Of Germline Test Result":
  [USQualityCore.LaboratoryResultObservation: "Hereditary cancer multigene analysis in Blood or Tissue by Molecular genetics method"] GermlineTesting
    where GermlineTesting.value is not null
      and GermlineTesting.status in { 'final', 'amended', 'corrected' }

define "Visit With Genetic Counseling":
  [USQualityCore.Encounter: "Genetic Counseling"] GeneticCounselingVisit
    where GeneticCounselingVisit.status = 'finished'

define "Referral To Genetic Counseling":
  [USQualityCore.ServiceRequest: "Referral to genetic counselor (procedure)"] ReferGeneticCounseling
    where ReferGeneticCounseling.intent = 'order'
      and ReferGeneticCounseling.status in { 'active', 'completed' }

define "Documentation Of Patient Decline Or Refusal Of Germline Testing":
  ( [USQualityCore.ServiceNotRequested: "Hereditary cancer multigene analysis in Blood or Tissue by Molecular genetics method"]
    union [USQualityCore.ServiceNotRequested: "Genetic Counseling"]
    union [USQualityCore.ServiceNotRequested: "Referral to genetic counselor (procedure)"] ) GermlineOrderNotDone
    where GermlineOrderNotDone.reasonRefused ( ) in "Patient Declined Or Refused Genetic Testing"
      and GermlineOrderNotDone.status = 'completed'