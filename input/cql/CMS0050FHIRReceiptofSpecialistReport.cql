library CMS0050FHIRReceiptofSpecialistReport version '1.1.000-proposed'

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
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)
//include StatusUSQualityCorePrototype version '0.1.000' called Status


codesystem "CPT": 'http://www.ama-assn.org/go/cpt'

valueset "Audiology Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1066'
valueset "Behavioral/Neuropsych Assessment": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1023'
valueset "Consultant Report": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.121.12.1006'
valueset "Office Visit": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1001'
valueset "Ophthalmological Services": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1285'
valueset "Preventive Care Services Established Office Visit, 18 and Up": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1025'
valueset "Preventive Care Services, Initial Office Visit, 0 to 17": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1022'
valueset "Preventive Care Services Initial Office Visit, 18 and Up": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1023'
valueset "Preventive Care, Established Office Visit, 0 to 17": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1024'
valueset "Psych Visit Diagnostic Evaluation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.526.3.1492'
valueset "Referral": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.101.12.1046'

code "Developmental test administration (including assessment of fine and/or gross motor, language, cognitive level, social, memory and/or executive functions by standardized developmental instruments when performed), by physician or other qualified health care professional, with interpretation and report; first hour": '96112' from "CPT" display 'Developmental test administration (including assessment of fine and/or gross motor, language, cognitive level, social, memory and/or executive functions by standardized developmental instruments when performed), by physician or other qualified health care professional, with interpretation and report; first hour'
code "Health behavior assessment, or re-assessment (ie, health-focused clinical interview, behavioral observations, clinical decision making)": '96156' from "CPT" display 'Health behavior assessment, or re-assessment (ie, health-focused clinical interview, behavioral observations, clinical decision making)'
code "Psychological or neuropsychological test administration and scoring by physician or other qualified health care professional, two or more tests, any method; first 30 minutes": '96136' from "CPT" display 'Psychological or neuropsychological test administration and scoring by physician or other qualified health care professional, two or more tests, any method; first 30 minutes'
code "Psychological or neuropsychological test administration and scoring by technician, two or more tests, any method; first 30 minutes": '96138' from "CPT" display 'Psychological or neuropsychological test administration and scoring by technician, two or more tests, any method; first 30 minutes'
code "Psychotherapy for crisis; first 60 minutes": '90839' from "CPT" display 'Psychotherapy for crisis; first 60 minutes'

parameter "Measurement Period" Interval<DateTime>default Interval[@2028-01-01T00:00:00.000Z, @2029-01-01T00:00:00.000Z )

context Patient

define "Denominator":
  "Initial Population"

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define "Numerator":
  "Referring Clinician Receives Consultant Report To Close Referral Loop"

define "Referring Clinician Receives Consultant Report To Close Referral Loop":
  exists ( "Consultant Report Communicated" ConsultantReportCommunicated
      where ConsultantReportCommunicated.received during day of "Measurement Period"
        and exists ( from
            "First Referrals During First 10 Months Of Measurement Period" FirstReferrals
            where exists ( ConsultantReportCommunicated.basedOn BasedOn
                where EndsWith(BasedOn.reference, FirstReferrals.identification)
            )
              and ConsultantReportCommunicated.received after FirstReferrals.dateIntervention
            return FirstReferrals
        )
  )

define "Consultant Report Communicated":
  [USQualityCore.Communication] ReportCommunication
    where exists ( ReportCommunication.category Category
        where Category in "Consultant Report"
    )
      or ReportCommunication.topic in "Consultant Report"

define "All Referrals During First 10 Months Of Measurement Period":
  ( ( [USQualityCore.Procedure: "Referral"] ReferralPerform
        where ReferralPerform.performed.toInterval ( ) ends during day of Interval[start of "Measurement Period", Date(year from start of "Measurement Period", 10, 31)]
        return {
          identification: 'Procedure/' + ReferralPerform.id,
          dateIntervention: end of ReferralPerform.performed.toInterval ( )
        }
    )
      union ( [USQualityCore.ServiceRequest: "Referral"] ReferralOrder
          where ReferralOrder.status in { 'active', 'completed' }
            and ReferralOrder.intent = 'order'
            and ReferralOrder.authoredOn during day of Interval[start of "Measurement Period", Date(year from start of "Measurement Period", 10, 31)]
          return {
            identification: 'ServiceRequest/' + ReferralOrder.id,
            dateIntervention: start of ReferralOrder.authoredOn.toInterval ( )
        // dateIntervention: ReferralOrder.authoredOn
          
          }
      )
  )

define "Earliest Referral Date During First 10 Months Of Measurement Period":
  Min("All Referrals During First 10 Months Of Measurement Period" AllReferrals
      return AllReferrals.dateIntervention
  )

define "First Referrals During First 10 Months Of Measurement Period":
  from
    "All Referrals During First 10 Months Of Measurement Period" AllReferrals
    where AllReferrals.dateIntervention same day as "Earliest Referral Date During First 10 Months Of Measurement Period"
    return AllReferrals

define "Initial Population":
  ( "Has Encounter During Measurement Period"
      or "Has Intervention During Measurement Period"
  )
    and exists ( "First Referrals During First 10 Months Of Measurement Period" )

define "Has Encounter During Measurement Period":
  exists ( ( [USQualityCore.Encounter: "Office Visit"]
      union [USQualityCore.Encounter: "Audiology Visit"]
      union [USQualityCore.Encounter: "Ophthalmological Services"]
      union [USQualityCore.Encounter: "Preventive Care Services Established Office Visit, 18 and Up"]
      union [USQualityCore.Encounter: "Preventive Care Services, Initial Office Visit, 0 to 17"]
      union [USQualityCore.Encounter: "Preventive Care Services Initial Office Visit, 18 and Up"]
      union [USQualityCore.Encounter: "Preventive Care, Established Office Visit, 0 to 17"] ) ValidEncounter
      where ValidEncounter.status = 'finished'
        and ValidEncounter.period during day of "Measurement Period"
  )

define "Has Intervention During Measurement Period":
  exists ( ( [USQualityCore.Procedure: "Behavioral/Neuropsych Assessment"]
      union [USQualityCore.Procedure: "Health behavior assessment, or re-assessment (ie, health-focused clinical interview, behavioral observations, clinical decision making)"]
      union [USQualityCore.Procedure: "Psychological or neuropsychological test administration and scoring by physician or other qualified health care professional, two or more tests, any method; first 30 minutes"]
      union [USQualityCore.Procedure: "Psychological or neuropsychological test administration and scoring by technician, two or more tests, any method; first 30 minutes"]
      union [USQualityCore.Procedure: "Psychotherapy for crisis; first 60 minutes"]
      union [USQualityCore.Procedure: "Psych Visit Diagnostic Evaluation"]
      union [USQualityCore.Procedure: "Developmental test administration (including assessment of fine and/or gross motor, language, cognitive level, social, memory and/or executive functions by standardized developmental instruments when performed), by physician or other qualified health care professional, with interpretation and report; first hour"] ) Intervention
      where Intervention.performed.toInterval ( ) ends during day of "Measurement Period"
  )