{: toc}

### Summary

Building this guide from the MADiE exports turned up problems in the content and in the tools that produce and publish it. Each one is logged as an issue in the [dqm-content-cms-2027 repository](https://github.com/cqframework/dqm-content-cms-2027/issues). This page explains each open issue, says who can address it, and shows which measures it affects.

Most of the issues are with how MADiE exports content, and the MADiE team can fix them once for every measure. The rest are in particular measures or shared libraries, and the developers of those measures and libraries fix them in MADiE. A few are in US Quality Core, VSAC or the IG Publisher.

With the workarounds below, nothing here stops this guide from building. Each QA message an issue causes is annotated or suppressed in `input/ignoreWarnings.txt`, with a link to the issue. Where the content can't be used as exported, the extraction script works around the problem and records what it changed on the issue. Some content would fail the build as exported, such as HTML in a description ([#61](https://github.com/cqframework/dqm-content-cms-2027/issues/61)), so it must be fixed in MADiE, not just should be. The exported content itself is unchanged until it is fixed in MADiE and exported again.

#### Issues that change what a measure computes

Most of the issues affect validation, rendering or metadata. These affect what a measure computes or whether it runs, so they come first:

* **CMS0074's three stratifiers all select the whole initial population** ([#32](https://github.com/cqframework/dqm-content-cms-2027/issues/32)).
* **CMS0125 identifies right mastectomies by the SNOMED code for "Right"** ([#38](https://github.com/cqframework/dqm-content-cms-2027/issues/38)), so it misses those recorded with the right breast as their body site.
* **CMS0646 and CMS1339 use inactive SNOMED CT codes** ([#48](https://github.com/cqframework/dqm-content-cms-2027/issues/48)), which current data won't contain.

#### All issues

{% include index-issues.xhtml %}

A count such as "1 (+15 through a library)" means the problem is in one measure's own content and in a library that 15 more measures include.

### Issues for the MADiE team

These come from how MADiE exports a measure or library, not from what its developer entered. Fixing them in MADiE fixes them for every measure at the next export.

* **[#4](https://github.com/cqframework/dqm-content-cms-2027/issues/4) Malformed depends-on canonicals.** MADiE puts its own base in front of canonicals that are already absolute, such as `https://madie.cms.gov/http://hl7.org/fhir/uv/cql/Library/FHIRHelpers|4.0.1`. It also gives the US Quality Core model info a canonical that doesn't resolve. The IG Publisher replaces these entries when it compiles a library, so the published Libraries are correct unless the CQL doesn't compile.
* **[#6](https://github.com/cqframework/dqm-content-cms-2027/issues/6) Libraries without a contact.** Libraries declare the cqm 2.0.0 `cqm-publishablelibrary` profile, which requires a `contact`, but have none.
* **[#7](https://github.com/cqframework/dqm-content-cms-2027/issues/7) Measures without linkId extensions.** cqm 2.0.0 requires a linkId extension on each group and population. MADiE exports ids but no linkIds. The newer exports (CMS0156, CMS1028 1.0.005 and CMS819 1.0.004) have them.
* **[#8](https://github.com/cqframework/dqm-content-cms-2027/issues/8) Made-up identifier systems.** Identifiers use the systems `https://madie.cms.gov/login`, `https://madie.cms.gov/measure/shortName` and `https://madie.cms.gov/measure/cmsId`, which aren't defined anywhere. The first is a login page. MADiE should define them as NamingSystems or use established systems.
* **[#9](https://github.com/cqframework/dqm-content-cms-2027/issues/9) Leading or trailing whitespace.** MADiE accepts and exports text with leading or trailing spaces, such as definition terms and steward URLs, which the FHIR validator warns about. MADiE should warn authors or trim the text. The developers of the affected measures should correct the text.
* **[#13](https://github.com/cqframework/dqm-content-cms-2027/issues/13) CQL code name exported as the display.** For each direct-reference code, MADiE exports the code's CQL name as its display rather than the display declared in the CQL, for example `claim-active` for `fm-status#active`. This affects shared libraries (ClaimCommon, CQMConcepts and MedicationCommon) as well as the measures marked in the table.
* **[#20](https://github.com/cqframework/dqm-content-cms-2027/issues/20) CQFMeasures profiles and extensions.** Measure packages use US CQFMeasures profiles and extensions, but MADiE's shared library test packages use the cqm 2.0.0 ones. This guide depends on cqm 2.0.0, so the validator can't find the CQFMeasures definitions. MADiE should export every measure with cqm 2.0.0. NHSNHOB and the newer exports (CMS0156, CMS1028 1.0.005 and CMS819 1.0.004) already do.
* **[#31](https://github.com/cqframework/dqm-content-cms-2027/issues/31) and [#40](https://github.com/cqframework/dqm-content-cms-2027/issues/40) Stratifiers and groups without a code.** The validator expects a code on each stratifier when a group has more than one population, and on each group when a measure has more than one group. MADiE exports neither.
* **[#46](https://github.com/cqframework/dqm-content-cms-2027/issues/46) Organization URLs without a scheme.** Steward and developer URLs such as `www.aao.org` are exported as entered, so the page links to them don't resolve. MADiE should require `https://` or add it.
* **[#50](https://github.com/cqframework/dqm-content-cms-2027/issues/50) Venue useContext.** The venue `useContext` has the wrong display (`Venue` rather than `Clinical Venue`) and a value from a CQFMeasures code system. The extraction script replaces it with the CQM IG's `intendedVenue` use context, which every measure in this guide now has.
* **[#51](https://github.com/cqframework/dqm-content-cms-2027/issues/51) Duplicate supplemental data ids.** CMS0529 uses the same 18 definitions as both supplemental data and risk adjustment factors, and MADiE gives both entries the same id.
* **[#52](https://github.com/cqframework/dqm-content-cms-2027/issues/52) improvementNotation display.** CMS0529 and CMS0844 export `decrease` with the display `decrease`, not "Decreased score indicates improvement".
* **[#56](https://github.com/cqframework/dqm-content-cms-2027/issues/56) UCUM system with a trailing slash.** NHSNHOB's scoring unit uses `http://unitsofmeasure.org/`, so the validator can't find the code system.
* **[#60](https://github.com/cqframework/dqm-content-cms-2027/issues/60) Markup and escaping problems in text.** These include:
  * MADiE's editor writes underlined text as `++text++`, which isn't markdown, so the `++` shows on the page.
  * Plain-text fields carry markdown escapes such as `\&`.
  * Most titles end in `FHIR` with no space before it.
  * 31 measures have the publisher stored HTML-escaped (`Centers for Medicare &amp; Medicaid Services (CMS)`).
  * A few measures have list and emphasis markup that doesn't render as intended.

  The MADiE team can fix the editor and export problems. The developers of the affected measures should correct the text.
* **[#61](https://github.com/cqframework/dqm-content-cms-2027/issues/61) HTML in markdown fields.** MADiE's editor adds `<br />` spacers between paragraphs, and supplemental data guidance is exported as HTML (`<p>...</p>`). The publisher escapes the HTML, so the tags show as text on the pages.
  * **The spacers must be fixed.** Since version 3.0.11, the IG Publisher stops the build on the HL7 CI server when a `description` contains HTML. As exported, 34 descriptions in this guide have spacers. The extraction script drops every `<br />` spacer, so this guide builds. MADiE's editor must stop adding them, and the measures must be exported again without them.
  * The supplemental data guidance isn't a description, so it doesn't stop the build. It still shows as HTML text on the pages, so MADiE should export it as markdown.

MADiE also exports a measure without copyright text as a `copyright` with only a data-absent-reason, which stops the IG Publisher ([#2](https://github.com/cqframework/dqm-content-cms-2027/issues/2)). Only the shared library test measures have this, so it isn't in the table. The extraction script removes the element.

### Issues for measure developers

These are in the content of particular measures, and their developers fix them in MADiE.

* **[#21](https://github.com/cqframework/dqm-content-cms-2027/issues/21) Older shared library versions.** This guide keeps one version of each library, and 54 measures include an older version of one or more. The extraction script updates the includes so the measures compile.

  Two measures still didn't compile after the update, and both compile now (Round 2); see the [CQMCommon Migration Assessment](cqmcommon-migration.html). CMS0136 used functions that CQMCommon 5.2.000 removed, and compiles now that this guide has moved it off CQMCommon, along with the other measures that used CQMCommon. CMS0334 called PCMaternal 5.33.000's fluent functions from its own functions on FHIR Encounters, but PCMaternal's functions now take US Quality Core Encounters. Its functions now take US Quality Core Encounters too, as part of moving PCMaternal to CQMElements' hospitalization logic.

  Each measure should be updated in MADiE to the current library versions, and moved off CQMCommon in the same way.
* **[#24](https://github.com/cqframework/dqm-content-cms-2027/issues/24) Value sets the terminology server lacks.** Nine value sets used by six measures aren't on tx.fhir.org, so the build doesn't expand or validate them. Eight of them exist in VSAC only as drafts. The testing manifests, which include drafts, pin them at `draft`, and they're expanded for testing. The ninth (`2.16.840.1.113762.1.4.1190.63`) isn't in VSAC at all. One of them, NHSNHOB's "Bacterial and Fungal Blood Culture Tests", has an old expansion in this guide, so the build doesn't report it. The developers should confirm that the value sets will be published, and VSAC should publish them.
* **[#27](https://github.com/cqframework/dqm-content-cms-2027/issues/27) Citation URL with unencoded `<` and `>`.** A CMS0056 citation links to a DOI containing `<` and `>`, which should be percent-encoded.
* **[#32](https://github.com/cqframework/dqm-content-cms-2027/issues/32) Stratifier criteria.** CMS0074's three age stratifiers all use `Initial Population` as their criteria, rather than the `Stratification 1`–`3` definitions in its library.
* **[#38](https://github.com/cqframework/dqm-content-cms-2027/issues/38) Wrong SNOMED code.** CMS0125 declares SNOMED 24028007 ("Right", a qualifier value) as "Entire right breast". It should use the SNOMED concept for the entire right breast.
* **[#42](https://github.com/cqframework/dqm-content-cms-2027/issues/42) 'lte' in a LOINC display.** CMS0129 declares LOINC LA30794-4 with `lte` in place of `<=` in its display. The code is right, but the display should be LOINC's. The MADiE team may know what stopped the developer from using `<=`.
* **[#48](https://github.com/cqframework/dqm-content-cms-2027/issues/48) Inactive SNOMED CT codes.** CMS0646 (169331000) and CMS1339 (258232002) use codes that are inactive in the current SNOMED CT release. They should be replaced with their active successors. The Round 2 test library CQMUSQualityCoreCommonTests uses 183944003 'Procedure refused', which is also inactive. The guide's expansion parameters set `activeOnly`, so the build reports them as errors.
* **[#49](https://github.com/cqframework/dqm-content-cms-2027/issues/49) Operands that hide other identifiers.** A function operand or query alias has the same name as another identifier in scope, which the translator warns about. The logic works, but renaming the operand makes it clearer. This affects the measures marked in the table, and two shared libraries: AlaraCommonFunctions (CMS1056, CMS1074 and CMS1206) and PCMaternal (CMS0334 and CMS1028).
* **[#53](https://github.com/cqframework/dqm-content-cms-2027/issues/53) Code displays that differ from the code system.** Some declarations have a display that isn't the code system's, for example `'8480-6'` with `display 'Systolic BP'`. In CMS0877 and CMS1061 the code itself is wrong: `473010000` is declared as "Not applicable (qualifier value)", but 473010000 is "Hypersensitivity condition". Neither measure uses that code.
* **[#57](https://github.com/cqframework/dqm-content-cms-2027/issues/57) Draft version.** NHSNHOB was exported from a draft, with the version `Draft based on 0.0.000`. It should be versioned in MADiE and exported again. In this guide's Round 2 updates, its library and measure have the proposed version `0.1.000-proposed` (see [Libraries](libraries.html)).
* **[#58](https://github.com/cqframework/dqm-content-cms-2027/issues/58) Names that don't follow CMS####FHIR.** Measure and library names should start with the zero-padded CMS number followed by `FHIR`, for example `CMS0071FHIRSTKAnticoagAFFlutter`, not `CMS71FHIRSTKAnticoagAFFlutter`. 19 measures don't follow this convention. CMS1317's name also disagrees with its CMS ID (1340FHIR), and this guide lists it as CMS1340FHIR.
* **[#63](https://github.com/cqframework/dqm-content-cms-2027/issues/63) Inconsistent measurement periods in the test data.** Each measure's test cases use its effective period, but 68 measures use calendar 2028 and six don't: CMS0951 (2027), CMS1173 and NHSNHOB (2026), NHSNACH (January 2025), and the hybrid measures CMS0529 and CMS0844 (July 2027 to June 2028, which may be intended). The CQL defaults of CMS0022 and CMS0156 (2026) and NHSNHOB (January 2026) don't match their own test cases. `input/tests/config.jsonc` sets each measure's test period, so the test cases can be run as exported.
* **[#67](https://github.com/cqframework/dqm-content-cms-2027/issues/67) Days supplied computed without the dose casts.** CMS0156 computes days supplied with its own copy of CumulativeMedicationDuration's `medicationRequestPeriod`, but without CMD's `as FHIR.Range` and `as FHIR.SimpleQuantity` casts on `doseAndRate.dose`. So `end of doseRange` and `dose.value` operate on the uncast Range-or-Quantity choice. Days supplied computed from quantity and dose may then be null, or the expression may fail. This affects the anti-infective duration and average daily dose criteria of Numerator 1. The library compiles cleanly, so this was found by reading the logic; phase II testing will confirm the effect. Restoring CMD's casts should fix it.
* **[#68](https://github.com/cqframework/dqm-content-cms-2027/issues/68) Supplemental data definitions not listed.** Two resubmissions restore an SDE definition that was commented out to work around a MADiE bug, but their Measures don't list it in the supplemental data, so it isn't reported. CMS1028 1.0.005 restores `"SDE SOC Diagnoses Detail"` (MADiE-2467), though it lists its counterpart `"SDE SOC Procedure Detail"`, and keeps the comments saying it is commented out. CMS819 1.0.004 restores `"SDE Pruritus With Neuraxial Anesthesia"` and its value set (MADIE-2454). Add each definition to the supplemental data, or remove it.

### Issues for shared library developers

These are in the shared libraries' CQL, and the libraries' developers fix them in MADiE. Each measure that includes the library is affected.

* **[#14](https://github.com/cqframework/dqm-content-cms-2027/issues/14) Made-up displays for the POA codes.** ClaimCommon declares the Present on Admission indicator codes with displays such as `'POA-Y'`, which the code system doesn't define. The displays should be dropped, or replaced with CMS's published descriptions. CMS1028 declares the same codes itself.
* **[#15](https://github.com/cqframework/dqm-content-cms-2027/issues/15) ClaimCommon typo and hidden operand.** ClaimCommon declares `display 'Retrospetive Diagnosis'`, which should be "Retrospective Diagnosis". Several of its fluent functions also name their operand `claims`, which hides its own `claims()` function.
* **[#49](https://github.com/cqframework/dqm-content-cms-2027/issues/49) Operands that hide other identifiers** in AlaraCommonFunctions and PCMaternal (see [measure developers](#issues-for-measure-developers)). CQMElements 0.6.000 and 0.8.000 (Round 2) also had one, the `let includedEncounters` in `"Hospitalization Encounters"`, which hid the `includedEncounters()` function; CQMElements 0.9.000 renames it `included`.

### Issues for US Quality Core, VSAC and the IG Publisher

* **[#22](https://github.com/cqframework/dqm-content-cms-2027/issues/22) US Quality Core: wrong display for task-code fulfill.** USQualityCoreCommon 0.5.0 declares `fulfill` with the display 'Fulfill', but the code system's display is 'Fulfill the focal request'. Every measure that uses the code carries the wrong display in its data requirements. This should be fixed in US Quality Core.
* **[#24](https://github.com/cqframework/dqm-content-cms-2027/issues/24) VSAC: value sets the terminology server lacks** (see [measure developers](#issues-for-measure-developers)).
* **[#64](https://github.com/cqframework/dqm-content-cms-2027/issues/64) VSAC: v3-RoleCode versions.** VSAC lists date-based versions of `http://terminology.hl7.org/CodeSystem/v3-RoleCode` (`2023-02-01` and earlier), but HL7 Terminology (THO) publishes it as 4.0.0. It's used by the "Intensive Care Unit" value set (2.16.840.1.113762.1.4.1029.394), which is included in the one CQMCommon and CQMConcepts reference. So no version of v3-RoleCode can be pinned that both VSAC and THO recognize. This guide pins the THO version, 4.0.0.
* **[#65](https://github.com/cqframework/dqm-content-cms-2027/issues/65) tx.fhir.org: latest VSAC code system versions.** This guide's expansion manifest pins each code system to the latest version VSAC supports. tx.fhir.org doesn't have that version yet for ICD-10-CM and ICD-10-PCS (2027), CPT and HCPCS (2026), CVX (20260910) or CDC Race & Ethnicity (1.4), so it can't validate the direct-reference codes from those systems. This is intended, and nothing needs to change: the issue is logged only to track that these warnings are seen and deliberately ignored, and they're suppressed in the QA report (`input/ignoreWarnings.txt`).
* **[#66](https://github.com/cqframework/dqm-content-cms-2027/issues/66) IG Publisher: value set pins in the expansion manifest.** This guide's expansion manifest uses each value set's latest version available in VSAC, drafts included (`includeDraft`), as the [testing manifests](terminology.html#manifest) pin them. With version pinning on, the publisher instead pins each value set at the version in the `us.nlm.vsac` package, often years older. It also stops with an error when the manifest pins a different version. Pinning in the input manifest used to work, so this is a publisher regression. Until it's fixed, this guide turns the publisher's pinning off (`pin-canonicals` is `pin-none`), and keeps in the manifest, by hand, the profile and HL7 code system pins the publisher used to add.
* **[#5](https://github.com/cqframework/dqm-content-cms-2027/issues/5) IG Publisher: US Quality Core result types.** The publisher can't map US Quality Core types to FHIR types, so a library whose definitions return them gets no `dataRequirement` entries. Every measure in this guide uses US Quality Core. A fix to the IG Publisher is under review.

### CRMI 3.0.0 features the testing manifest pre-adopts

The [testing manifest](terminology.html#manifest) uses two features of CRMI 3.0.0 that CRMI 2.0.0, which this guide validates against, doesn't have. They aren't problems in the content, but each causes a build error, which `input/ignoreWarnings.txt` annotates so the QA report explains it.

* **[#77](https://github.com/cqframework/dqm-content-cms-2027/issues/77) `crmi-referenceSource` on direct reference codes.** Each direct reference code names the measures that use it with a `crmi-referenceSource` extension on its `valueCoding`. CRMI 3.0.0-ballot allows the extension on a Coding; CRMI 2.0.0 allows it only on a RelatedArtifact, so the publisher reports an error for each code.
* **[#79](https://github.com/cqframework/dqm-content-cms-2027/issues/79) `crmi-referenceIdentifier` on measure entries.** Each measure's entry gives the measure's identifiers in `crmi-referenceIdentifier` extensions. The extension is proposed in a CRMI 3.0.0 ballot comment and isn't defined yet, so the publisher reports two errors for each identifier.

### Measures and their issues

The table shows, for each measure, the issues that affect it, grouped by who can address them. Hover over an issue number to see its title.

* &#9679; marks a problem in the measure's own content: its Measure resource, its primary Library or its CQL.
* &#9675; marks a problem in a library the measure includes, directly or through another library.

{% include index-measure-issues.xhtml %}

### Resolved issues

These were found while building this guide and have since been fixed or merged into other issues:

* [#3](https://github.com/cqframework/dqm-content-cms-2027/issues/3): CQMConcepts' EMER display. The CQL was right; this became [#13](https://github.com/cqframework/dqm-content-cms-2027/issues/13).
* [#19](https://github.com/cqframework/dqm-content-cms-2027/issues/19): measures that didn't compile because they included other library versions. The extraction script now updates the includes; this became [#21](https://github.com/cqframework/dqm-content-cms-2027/issues/21).
* [#54](https://github.com/cqframework/dqm-content-cms-2027/issues/54) and [#55](https://github.com/cqframework/dqm-content-cms-2027/issues/55): links from measure pages to logic definitions that didn't resolve. These were fixed in the page templates, upstream in [sample-content-ig](https://github.com/cqframework/sample-content-ig/pull/154).
* The CMS0149 effective data requirements page used to show "Exception parsing generated Narrative" instead of its content. The page templates wrote the value set display "Value set Dementia & Mental Degenerations" without escaping the `&`. This was fixed upstream in the page templates ([sample-content-ig#145](https://github.com/cqframework/sample-content-ig/issues/145), [#166](https://github.com/cqframework/sample-content-ig/pull/166)). It wasn't logged as an issue in this repository.
* [#59](https://github.com/cqframework/dqm-content-cms-2027/issues/59): measures without test cases, and the CMS0142 measure package missing. CMS0142's package and every measure's test case export have since been received. The test cases are in `input/tests/measure/<library>/`, as exported and not yet checked against their expected results.
* [#62](https://github.com/cqframework/dqm-content-cms-2027/issues/62): the HTML-escaped publisher. This is now item 7 of [#60](https://github.com/cqframework/dqm-content-cms-2027/issues/60).
* [#69](https://github.com/cqframework/dqm-content-cms-2027/issues/69): the hospitalization start taken from `First()` of the included encounters, which CQMElements 0.6.000 orders by end, so the start came out late when one encounter lay inside another. CQMElements 0.8.000 takes the earliest start (`Min`) in `hospitalization()` and in the period `"Inpatient Hospitalization Encounters"` returns. The nine measures that computed the start themselves now call `hospitalization()`, so none takes it from `First()`.

### Method

`scripts/build_issue_index.py` generates both tables:

* Most issues are detected from the content as extracted: the Measure and Library resources and the CQL. For example, it finds the `++` markup, groups without codes, and codes whose exported display is their CQL name.
* The issues that come from translator messages, or from reading the logic, are listed in the script from the issues and their comments: #14 (CMS1028), #15, #21, #27, #32, #38, #42, #49, #53, #63, #67, #68 and the list problems of #60.

Run the script again after extracting measures, and add any new issue to it.
