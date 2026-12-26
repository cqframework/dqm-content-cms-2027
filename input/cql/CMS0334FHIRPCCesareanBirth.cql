library CMS0334FHIRPCCesareanBirth version '1.1.000-proposed'

/*
NOTE: This library was submitted for round 1 review with version '1.0.003'. The version has been incremented to '1.1.000' with a -proposed suffix to indicate that the changes here are proposed updates based only on the round 2 updated common libraries. Measure developers can use these proposed changes as part of applying round 1 feedback.
*/

using USQualityCore version '0.5.0'
using USCore version '6.1.0-derived'
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.1' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '2.0.0' called FHIRCommon
include hl7.fhir.us.cql.USCoreCommon version '2.0.0' called USCoreCommon
include hl7.fhir.us.cql.USCoreElements version '2.0.0' called USCoreElements
include SupplementalDataElements version '6.2.000' called SDE // Round 2: was version '6.1.000' (#21)
include PCMaternal version '5.34.000-proposed' called PCMaternal // Round 2: proposed version, was '5.33.000'
include CQMConcepts version '0.6.000' called CQMConcepts // Round 2: was version '0.5.000' (#21)
include CQMElements version '0.6.000' called CQMElements // Round 2: was version '0.5.000' (#21)
include CQMInferences version '0.6.000' called CQMInferences // Round 2: was version '0.5.000' (#21)
// Round 2: removed include CQMCommon version '5.2.000', which is deprecated (#21)

codesystem "LOINC": 'http://loinc.org'

valueset "Abnormal Presentation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.105'
valueset "Cesarean Birth": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.282'
valueset "Delivery of Singleton": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1045.99'
valueset "Genital Herpes": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.464.1003.110.12.1049'
valueset "Placenta Accreta Spectrum Previa or Vasa Previa": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1110.37'
valueset "37 to 42 Plus Weeks Gestation": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113762.1.4.1110.68'

code "[#] Births.preterm": '11637-6' from "LOINC" display '[#] Births.preterm'
code "[#] Births.term": '11639-2' from "LOINC" display '[#] Births.term'
code "[#] Parity": '11977-6' from "LOINC" display '[#] Parity'
code "[#] Pregnancies": '11996-6' from "LOINC" display '[#] Pregnancies'

parameter "Measurement Period" Interval<DateTime>

context Patient

define "Delivery Encounter With Abnormal Presentation, Genital Herpes, Placenta Previa, Vasa Previa Or Placenta Accreta Spectrum":
  "Encounter With Abnormal Presentation"
    union "Encounter With Genital Herpes, Placenta Previa, Vasa Previa Or Placenta Accreta Spectrum"

define "Delivery Encounter With Calculated Gestational Age Greater Than Or Equal To 37 Weeks":
  PCMaternal."Delivery Encounter With Age Range" DeliveryEncounter
    where DeliveryEncounter.calculatedGestationalAge ( ) >= 37

define "Delivery Encounter With Estimated Gestational Age Greater Than Or Equal To 37 Weeks":
  PCMaternal."Delivery Encounter With Age Range" DeliveryEncounter
    where DeliveryEncounter.calculatedGestationalAge ( ) is null
      and DeliveryEncounter.lastEstimatedGestationalAge ( ) >= 37 weeks

define "Delivery Encounter With Gestational Age Greater Than Or Equal To 37 Weeks":
  "Delivery Encounter With Calculated Gestational Age Greater Than Or Equal To 37 Weeks"
    union "Delivery Encounter With Estimated Gestational Age Greater Than Or Equal To 37 Weeks"
    union "Delivery Encounter With Gestational Age Greater Than Or Equal To 37 Weeks Based On Coding"

define fluent function isReasonForVisit(condition FHIR.Condition, encounter USQualityCore.Encounter):
  encounter.reasonReference.references ( condition )

define "Delivery Encounter With Gestational Age Greater Than Or Equal To 37 Weeks Based On Coding":
  from
    PCMaternal."Delivery Encounter With Age Range" DeliveryEncounter
    let CGA: DeliveryEncounter.calculatedGestationalAge ( ),
    EGA: DeliveryEncounter.lastEstimatedGestationalAge ( )
    where CGA is null
      and EGA is null
      and ( DeliveryEncounter.reasonCode in "37 to 42 Plus Weeks Gestation"
          or exists ( [USQualityCore.ConditionEncounterDiagnosis: "37 to 42 Plus Weeks Gestation"] ConditionEncDiagnosis
              where ConditionEncDiagnosis.isReasonForVisit ( DeliveryEncounter )
                or ConditionEncDiagnosis.encounter.references ( DeliveryEncounter )
          )
      )
    return DeliveryEncounter

define "Denominator":
  "Singleton Delivery Encounters At 37 Plus Weeks Gravida 1 Parity 0, No Previous Births"

define "Denominator Exclusions":
  "Delivery Encounter With Abnormal Presentation, Genital Herpes, Placenta Previa, Vasa Previa Or Placenta Accreta Spectrum"

define "Initial Population":
  PCMaternal."Delivery Encounter With Age Range"

define "Numerator":
  "Delivery Encounter With Cesarean Birth"

define "SDE Ethnicity":
  SDE."SDE Ethnicity"

define "SDE Payer":
  SDE."SDE Payer"

define "SDE Race":
  SDE."SDE Race"

define "SDE Sex":
  SDE."SDE Sex"

define "SDE Variable Calculated Gestational Age":
  PCMaternal."Variable Calculated Gestational Age"

define "Delivery Encounter With Cesarean Birth":
  "Singleton Delivery Encounters At 37 Plus Weeks Gravida 1 Parity 0, No Previous Births" ThirtySevenWeeksPlusEncounter
    with [USQualityCore.Procedure: "Cesarean Birth"] CSection
      such that CSection.performed.toInterval ( ) during ThirtySevenWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation ( )
        and CSection.status = 'completed'

define "Encounter With Genital Herpes, Placenta Previa, Vasa Previa Or Placenta Accreta Spectrum":
  from
    "Singleton Delivery Encounters At 37 Plus Weeks Gravida 1 Parity 0, No Previous Births" ThirtySevenWeeksPlusEncounter
    where ThirtySevenWeeksPlusEncounter.reasonCode in "Genital Herpes"
      or exists ( [USQualityCore.ConditionEncounterDiagnosis: "Genital Herpes"] ConditionEncDiagnosis
          where ConditionEncDiagnosis.isReasonForVisit ( ThirtySevenWeeksPlusEncounter )
            or ConditionEncDiagnosis.encounter.references ( ThirtySevenWeeksPlusEncounter )
      )
      or ThirtySevenWeeksPlusEncounter.reasonCode in "Placenta Accreta Spectrum Previa or Vasa Previa"
      or exists ( [USQualityCore.ConditionEncounterDiagnosis: "Placenta Accreta Spectrum Previa or Vasa Previa"] ConditionEncDiagnosis
          where ConditionEncDiagnosis.isReasonForVisit ( ThirtySevenWeeksPlusEncounter )
            or ConditionEncDiagnosis.encounter.references ( ThirtySevenWeeksPlusEncounter )
      )
    return ThirtySevenWeeksPlusEncounter

define "Singleton Delivery Encounters At 37 Plus Weeks Gravida 1 Parity 0, No Previous Births":
  ( "Delivery Encounter With Gestational Age Greater Than Or Equal To 37 Weeks"
    intersect "Encounter With Singleton Delivery" ) SingletonEncounterGE37Weeks
    where ( ( SingletonEncounterGE37Weeks.lastGravida ( ) = 1 )
        or ( SingletonEncounterGE37Weeks.lastParity ( ) = 0 )
        or ( ( SingletonEncounterGE37Weeks.lastHistoryPretermBirth ( ) = 0 )
            and ( SingletonEncounterGE37Weeks.lastHistoryTermBirth ( ) = 0 )
        )
    )

define "Encounter With Abnormal Presentation":
  "Singleton Delivery Encounters At 37 Plus Weeks Gravida 1 Parity 0, No Previous Births" ThirtySevenWeeksPlusEncounter
    let LastAbnormalPresentation: Last([USQualityCore.SimpleObservation: "Abnormal Presentation"] AbnormalPresentation
        where AbnormalPresentation.effective.earliest() before or on ThirtySevenWeeksPlusEncounter.lastTimeOfDelivery()
          and AbnormalPresentation.status in { 'final', 'amended', 'corrected' }
        sort by effective.earliest()
    )
    where LastAbnormalPresentation.effective.earliest ( ) during ThirtySevenWeeksPlusEncounter.hospitalizationWithEDOBTriageObservation ( )
      or ThirtySevenWeeksPlusEncounter.reasonCode in "Abnormal Presentation"
      or exists ( [USQualityCore.ConditionEncounterDiagnosis: "Abnormal Presentation"] ConditionEncDiagnosis
          where ConditionEncDiagnosis.isReasonForVisit ( ThirtySevenWeeksPlusEncounter )
            or ConditionEncDiagnosis.encounter.references ( ThirtySevenWeeksPlusEncounter )
      )

define "Encounter With Singleton Delivery":
  PCMaternal."Delivery Encounter With Age Range" DeliveryEncounter
    where DeliveryEncounter.reasonCode in "Delivery of Singleton"
      or exists ( [USQualityCore.ConditionEncounterDiagnosis: "Delivery of Singleton"] ConditionEncDiagnosis
          where ConditionEncDiagnosis.isReasonForVisit ( DeliveryEncounter )
            or ConditionEncDiagnosis.encounter.references ( DeliveryEncounter )
      )

// Round 2: parameter typed USQualityCore.Encounter, since lastTimeOfDelivery() from PCMaternal takes one (an unqualified Encounter is the FHIR Encounter); CMS0334 didn't compile before (#21)
define fluent function lastGravida(TheEncounter USQualityCore.Encounter):
  Last([USQualityCore.SimpleObservation: "[#] Pregnancies"] Gravida
      where Gravida.value is not null
        and Gravida.status in { 'final', 'amended', 'corrected' }
        and Gravida.effective.earliest() 42 weeks or less before TheEncounter.lastTimeOfDelivery()
      sort by effective.earliest()
  ).value as FHIR.integer

// Round 2: parameter typed USQualityCore.Encounter, since lastTimeOfDelivery() from PCMaternal takes one (an unqualified Encounter is the FHIR Encounter); CMS0334 didn't compile before (#21)
define fluent function lastHistoryPretermBirth(TheEncounter USQualityCore.Encounter):
  Last([USQualityCore.SimpleObservation: "[#] Births.preterm"] PretermBirth
      where PretermBirth.effective.earliest() 42 weeks or less before TheEncounter.lastTimeOfDelivery()
        and PretermBirth.status in { 'final', 'amended', 'corrected' }
        and PretermBirth.value is not null
      sort by effective.earliest()
  ).value as FHIR.integer

// Round 2: parameter typed USQualityCore.Encounter, since lastTimeOfDelivery() from PCMaternal takes one (an unqualified Encounter is the FHIR Encounter); CMS0334 didn't compile before (#21)
define fluent function lastHistoryTermBirth(TheEncounter USQualityCore.Encounter):
  Last([USQualityCore.SimpleObservation: "[#] Births.term"] TermBirth
      where TermBirth.effective.earliest() 42 weeks or less before TheEncounter.lastTimeOfDelivery()
        and TermBirth.status in { 'final', 'amended', 'corrected' }
        and TermBirth.value is not null
      sort by effective.earliest()
  ).value as FHIR.integer

// Round 2: parameter typed USQualityCore.Encounter, since lastTimeOfDelivery() from PCMaternal takes one (an unqualified Encounter is the FHIR Encounter); CMS0334 didn't compile before (#21)
define fluent function lastParity(TheEncounter USQualityCore.Encounter):
  Last([USQualityCore.SimpleObservation: "[#] Parity"] Parity
      where Parity.effective.earliest() 42 weeks or less before TheEncounter.lastTimeOfDelivery()
        and Parity.status in { 'final', 'amended', 'corrected' }
        and Parity.value is not null
      sort by effective.earliest()
  ).value as FHIR.integer