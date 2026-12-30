library ResistantSecondaryHypertension version '0.1'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.1' called FHIRHelpers
include OHSUHTNCommon version '0.1' called Common

codesystem "LOINC": 'http://loinc.org'
codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "SNOMED": 'http://snomed.info/sct'

// Antihypertensive medications, by therapeutic class. Combination products are in the value set of each class they contain.
valueset "Thiazide Diuretics": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-thiazide-diuretics'
valueset "Loop Diuretics": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-loop-diuretics'
valueset "Mineralocorticoid Receptor Antagonists": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-mineralocorticoid-receptor-antagonists'
valueset "Potassium-Sparing Diuretics": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-potassium-sparing-diuretics'
valueset "ACE Inhibitors": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-ace-inhibitors'
valueset "Angiotensin II Receptor Blockers": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-arbs'
valueset "Direct Renin Inhibitors": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-direct-renin-inhibitors'
valueset "Calcium Channel Blockers": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-calcium-channel-blockers'
valueset "Beta Blockers": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-beta-blockers'
valueset "Alpha-1 Blockers": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-alpha-1-blockers'
valueset "Centrally Acting Antihypertensives": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-centrally-acting-agents'
valueset "Direct Vasodilators": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-direct-vasodilators'
valueset "Other Antihypertensives": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/antihypertensive-other-agents'

// Medications that can raise blood pressure or interfere with its treatment
valueset "NSAIDs": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/bp-interfering-nsaids'
valueset "Systemic Corticosteroids": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/bp-interfering-systemic-corticosteroids'
valueset "Combined Oral Contraceptives": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/bp-interfering-combined-oral-contraceptives'
valueset "Systemic Decongestants": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/bp-interfering-systemic-decongestants'
valueset "Stimulants": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/bp-interfering-stimulants'
valueset "Other Antidepressants": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/bp-interfering-other-antidepressants'
valueset "Calcineurin Inhibitors": 'http://fhir.org/guides/ohsuhypertensionig/ValueSet/bp-interfering-calcineurin-inhibitors'

valueset "BMI Ratio": 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.600.1.1490'

code "Potassium Serum Mass": '22760-3' from "LOINC" display 'Potassium [Mass/volume] in Serum or Plasma'
code "Potassium Serum Moles": '2823-3' from "LOINC" display 'Potassium [Moles/volume] in Serum or Plasma'
code "Potassium Blood Moles": '6298-4' from "LOINC" display 'Potassium [Moles/volume] in Blood'
code "Hypokalemia ICD10": 'E87.6' from "ICD10CM" display 'Hypokalemia'
code "Hypokalemia SNOMED": '43339004' from "SNOMED" display 'Hypokalemia'
code "STOP-BANG Score": '1367637007' from "SNOMED" display 'STOP-Bang questionnaire score'

concept "Potassium Lab Tests": { "Potassium Serum Mass", "Potassium Serum Moles", "Potassium Blood Moles" } display 'Serum or Blood Potassium Tests'
concept "Hypokalemia": { "Hypokalemia ICD10", "Hypokalemia SNOMED" } display 'Hypokalemia'

context Patient

define "Info":
  'info'

define "Warning":
  'warning'

define "Selection Behavior":
  'at-most-one'

define "Links":
  ''

/* Recommendation Criteria - Resistant and Secondary Hypertension */
define "Has Hypertension":
  exists Common."Condition Indicating Preexisting Hypertension"

define "Meets Inclusion Criteria":
  "Has Hypertension" and not Common."HTN Crisis"

define "Meets Exclusion Criteria":
  Common."Patient Under Age 18"
    or Common."Patient Over Age 100"
    or exists Common."Condition Indicating End Stage Renal Disease"
    or exists Common."Condition Indicating Pregnancy"

define "In Population":
  // Preserve this ordering so excluded patients fail fast
  not "Meets Exclusion Criteria" and "Meets Inclusion Criteria"

/***** Action Paths *****/
define "OSA Screening Action Path":
  "In Population" and "Needs STOP-BANG Screening"

define "Secondary Hypertension Action Path":
  "In Population" and "Needs Secondary Hypertension Evaluation"

define "Medication Optimization Action Path":
  "In Population" and "Needs Medication Optimization"

/***** OBSTRUCTIVE SLEEP APNEA (OSA) SCREENING CARD OUTPUT *****/
define "OSA Screening Recommendation":
  if not "OSA Screening Action Path" then ''
  else 'Discuss screening for obstructive sleep apnea.'

define "OSA Screening Rationale Combined Data":
  "OSA Screening Rationale" + '|' + "OSA Screening Suggestions" + '|' + "Selection Behavior" + '|' + "Links"

define "OSA Screening Rationale":
  if not "OSA Screening Action Path" then ''
  else '{{#patient}}Sleep apnea is a common condition that can raise blood pressure and make it harder to control. We did not find a sleep apnea screening for you in the last 2 years. Please ask your care team about completing the STOP-BANG questionnaire, a short set of questions about your sleep and health.{{/patient}}{{#careTeam}}Patient has hypertension and no STOP-BANG score was found in the last 2 years. Please administer the STOP-BANG questionnaire to screen for obstructive sleep apnea.{{/careTeam}}'

define "OSA Screening Suggestions":
  if not "OSA Screening Action Path" then ''
  else '[ { "id": "contact-suggestion", "label": "Contact care team", "type": "suggestion-link", "actions": [{"label":"Contact your care team about sleep apnea screening", "url":"/contact?token=osa-screening"}] } ]'

define "OSA Screening Indicator Status":
  "Info"

/***** SECONDARY HYPERTENSION EVALUATION CARD OUTPUT *****/
define "Secondary Hypertension Recommendation":
  if not "Secondary Hypertension Action Path" then ''
  else if "Is Resistant Hypertension" then 'Possible resistant hypertension: discuss evaluation for secondary causes.'
  else 'Discuss evaluation for secondary causes of high blood pressure.'

define "Secondary Hypertension Rationale Combined Data":
  "Secondary Hypertension Rationale" + '|' + "Secondary Hypertension Suggestions" + '|' + "Selection Behavior" + '|' + "Links"

define "Secondary Hypertension Rationale":
  if not "Secondary Hypertension Action Path" then ''
  else '{{#patient}}Sometimes high blood pressure is caused by another health condition that can be treated. Information in your chart suggests it may be worth checking for this. Please talk with your care team about whether you need any tests. Do not stop or change any of your medications without talking to your care team first.{{/patient}}'
    + '{{#careTeam}}Patient meets criteria for secondary hypertension evaluation: ' + Combine("Secondary Hypertension Reasons", '; ') + '. '
    + (if "Is Resistant Hypertension" then "Resistant Hypertension Guidance" else '')
    + "Secondary Hypertension Guidance"
    + '{{/careTeam}}'

define "Secondary Hypertension Reasons":
  ({
    if "Is Resistant Hypertension" then 'possible resistant hypertension' else null,
    if "Has Hypokalemia" then 'hypokalemia' else null,
    if "Has At-Risk STOP-BANG Score" then 'STOP-BANG score of 3 or more' else null,
    if "Has Young Onset Hypertension" then 'hypertension diagnosed before age 30 without obesity' else null
  }) Reason where Reason is not null

define "Resistant Hypertension Guidance":
  '<br><strong>Resistant hypertension:</strong> First rule out pseudo-resistance: check for white-coat hypertension with home or ambulatory monitoring, confirm medication adherence and optimal dosing, and discontinue interfering substances. If confirmed, reinforce weight loss, sodium reduction, and exercise'
    + (if "Is Taking Mineralocorticoid Receptor Antagonist" then '. '
       else ', and consider adding a mineralocorticoid receptor antagonist (spironolactone or eplerenone) as the fourth-line agent. ')
    + 'Renal denervation can be considered through shared decision-making once secondary causes are ruled out. '

define "Secondary Hypertension Guidance":
  '<br><strong>Evaluation:</strong> Consider a plasma aldosterone-to-renin ratio to screen for primary aldosteronism; patients with resistant hypertension should be screened regardless of potassium level, and most antihypertensive medications other than mineralocorticoid receptor antagonists can be continued during screening. '
    + 'Depending on clinical clues, also consider: renal duplex ultrasound, CT angiography, or MR angiography for renovascular disease (abdominal bruit); polysomnography for obstructive sleep apnea (snoring, apnea); plasma free or 24-hour urinary metanephrines for pheochromocytoma (episodic headache, palpitations); and 24-hour urinary free cortisol or a dexamethasone suppression test for Cushing\'s syndrome.'

define "Secondary Hypertension Suggestions":
  if not "Secondary Hypertension Action Path" then ''
  else '[ { "id": "contact-suggestion", "label": "Contact care team", "type": "suggestion-link", "actions": [{"label":"Contact your care team about other causes of high blood pressure", "url":"/contact?token=secondary-htn-evaluation"}] } ]'

define "Secondary Hypertension Indicator Status":
  "Warning"

/***** MEDICATION OPTIMIZATION CARD OUTPUT *****/
define "Medication Optimization Recommendation":
  if not "Medication Optimization Action Path" then ''
  else 'Review medications that affect blood pressure.'

define "Medication Optimization Rationale Combined Data":
  "Medication Optimization Rationale" + '|' + "Medication Optimization Suggestions" + '|' + "Selection Behavior" + '|' + "Links"

define "Medication Optimization Rationale":
  if not "Medication Optimization Action Path" then ''
  else '{{#patient}}'
    + (if "Has Interfering Medication" then 'One or more of your medications may raise your blood pressure or affect how well your blood pressure treatment works. ' else '')
    + (if "Missing Thiazide Optimization" or "Missing Loop Optimization" then 'You previously took a diuretic (water pill) that may help lower your blood pressure. ' else '')
    + 'Please review your medications with your care team. Do not stop or change any of your medications without talking to your care team first.{{/patient}}{{#careTeam}}'
    + Combine("Medication Optimization Reasons", ' ')
    + '{{/careTeam}}'

define "Medication Optimization Reasons":
  ({
    if "Missing Thiazide Optimization" then 'Consider restarting thiazide diuretic (previously prescribed, not currently active).' else null,
    if "Missing Loop Optimization" then 'Consider restarting loop diuretic (previously prescribed, not currently active).' else null,
    if "Has Interfering Medication" then 'Review active medications that may raise blood pressure, and discontinue where appropriate: ' + Combine("Interfering Medication Types", ', ') + '.' else null
  }) Reason where Reason is not null

define "Medication Optimization Suggestions":
  if not "Medication Optimization Action Path" then ''
  else '[ { "id": "contact-suggestion", "label": "Contact care team", "type": "suggestion-link", "actions": [{"label":"Contact your care team about reviewing your medications", "url":"/contact?token=medication-review"}] } ]'

define "Medication Optimization Indicator Status":
  "Warning"

/***** Blood Pressure *****/
define "BP Above Goal":
  Coalesce(Common."Most Recent BP Reading".systolic >= 130.0 or Common."Most Recent BP Reading".diastolic >= 80.0, false)

define "BP Controlled":
  Coalesce(Common."Most Recent BP Reading".systolic < 130.0 and Common."Most Recent BP Reading".diastolic < 80.0, false)

/***** Active Antihypertensive Medications *****/
define "Active Medication Concepts":
  Common."Medication Requests With Medication" Rx
    return all FHIRHelpers.ToConcept(Rx.medication as FHIR.CodeableConcept)

define "Is Taking Thiazide Diuretic":
  exists ("Active Medication Concepts" M where M in "Thiazide Diuretics")

define "Is Taking Loop Diuretic":
  exists ("Active Medication Concepts" M where M in "Loop Diuretics")

define "Is Taking Mineralocorticoid Receptor Antagonist":
  exists ("Active Medication Concepts" M where M in "Mineralocorticoid Receptor Antagonists")

define "Is Taking Potassium-Sparing Diuretic":
  exists ("Active Medication Concepts" M where M in "Potassium-Sparing Diuretics")

define "Is Taking Diuretic":
  "Is Taking Thiazide Diuretic"
    or "Is Taking Loop Diuretic"
    or "Is Taking Mineralocorticoid Receptor Antagonist"
    or "Is Taking Potassium-Sparing Diuretic"

define "Active Non-Diuretic Classes":
  ({
    exists ("Active Medication Concepts" M where M in "ACE Inhibitors"),
    exists ("Active Medication Concepts" M where M in "Angiotensin II Receptor Blockers"),
    exists ("Active Medication Concepts" M where M in "Direct Renin Inhibitors"),
    exists ("Active Medication Concepts" M where M in "Calcium Channel Blockers"),
    exists ("Active Medication Concepts" M where M in "Beta Blockers"),
    exists ("Active Medication Concepts" M where M in "Alpha-1 Blockers"),
    exists ("Active Medication Concepts" M where M in "Centrally Acting Antihypertensives"),
    exists ("Active Medication Concepts" M where M in "Direct Vasodilators"),
    exists ("Active Medication Concepts" M where M in "Other Antihypertensives")
  }) IsTaking where IsTaking return all IsTaking

// Different classes, where all diuretics together are a single class
define "Count of Antihypertensive Classes":
  Count("Active Non-Diuretic Classes") + (if "Is Taking Diuretic" then 1 else 0)

// Different agents, where each type of diuretic is counted, e.g. spironolactone added to chlorthalidone is another agent.
// Potassium-sparing diuretics are nearly always combined with a thiazide in one product, so that pair counts once.
define "Count of Antihypertensive Agents":
  Count("Active Non-Diuretic Classes")
    + (if "Is Taking Thiazide Diuretic" or "Is Taking Potassium-Sparing Diuretic" then 1 else 0)
    + (if "Is Taking Loop Diuretic" then 1 else 0)
    + (if "Is Taking Mineralocorticoid Receptor Antagonist" then 1 else 0)

/***** Resistant Hypertension *****/
// Above goal on 3 or more classes including a diuretic, or controlled but requiring 4 or more medications
define "Is Resistant Hypertension":
  "Has Hypertension"
    and (
      ("BP Above Goal" and "Is Taking Diuretic" and "Count of Antihypertensive Classes" >= 3)
      or ("BP Controlled" and "Count of Antihypertensive Agents" >= 4)
    )

/***** Secondary Hypertension *****/
define "Needs Secondary Hypertension Evaluation":
  "Is Resistant Hypertension"
    or "Has Hypokalemia"
    or "Has At-Risk STOP-BANG Score"
    or "Has Young Onset Hypertension"

define function "Observation Date"(observation FHIR.Observation):
  Coalesce(end of Common."Normalize Interval"(observation.effective), observation.issued)

// Hypokalemia, spontaneous or diuretic-induced: potassium below 3.5 mmol/L (equal to 3.5 mEq/L or 13.68 mg/dL)
define function "Is Low Potassium"(observation FHIR.Observation):
  if not (observation.value is FHIR.Quantity) then false
  else if Common.WithUnit(observation.value as FHIR.Quantity, 'mmol/L') or Common.WithUnit(observation.value as FHIR.Quantity, 'meq/L')
    then (observation.value as FHIR.Quantity).value.value < 3.5
  else if Common.WithUnit(observation.value as FHIR.Quantity, 'mg/dL')
    then (observation.value as FHIR.Quantity).value.value < 13.68
  else false

define "Low Potassium Observations in Last Year":
  (Common.QualifiedObservation(Common."All Observations" A where FHIRHelpers.ToConcept(A.code) ~ "Potassium Lab Tests")) K
    where "Is Low Potassium"(K)
      and "Observation Date"(K) >= Now() - 1 year

define "Condition Indicating Hypokalemia":
  Common."Conditions" Condition
    where exists ((Common.TransformCodeableConcept(Condition.code)) C where C ~ "Hypokalemia ICD10" or C ~ "Hypokalemia SNOMED")
      and Common."Is Valid Prevalence Period"(Condition)

define "Has Hypokalemia":
  exists "Low Potassium Observations in Last Year" or exists "Condition Indicating Hypokalemia"

// Obstructive sleep apnea risk
define "STOP-BANG Scores":
  (Common.QualifiedObservation(Common."All Observations" A where exists ((Common.TransformCodeableConcept(A.code)) C where C ~ "STOP-BANG Score"))) S
    return Tuple {
      effective: "Observation Date"(S),
      score: if S.value is FHIR.integer then ToDecimal((S.value as FHIR.integer).value)
        else if S.value is FHIR.Quantity then (S.value as FHIR.Quantity).value.value
        else null as Decimal
    }

define "Most Recent STOP-BANG Score":
  Last("STOP-BANG Scores" S where S.effective is not null and S.score is not null sort by effective)

define "Has At-Risk STOP-BANG Score":
  Coalesce("Most Recent STOP-BANG Score".score >= 3.0, false)

define "Needs STOP-BANG Screening":
  "Has Hypertension"
    and ("Most Recent STOP-BANG Score" is null or "Most Recent STOP-BANG Score".effective < Now() - 2 years)

// Young onset: hypertension diagnosed before age 30, without obesity
define function "Diagnosis Date"(condition FHIR.Condition):
  Coalesce(
    if condition.onset is null or condition.onset is FHIR.string then null as DateTime
      else start of Common."Normalize Interval"(condition.onset),
    FHIRHelpers.ToDateTime(condition.recordedDate)
  )

define "Hypertension Diagnosis Date":
  Min(Common."Condition Indicating Preexisting Hypertension" C return all "Diagnosis Date"(C))

define "Most Recent BMI":
  Last(
    (Common.QualifiedObservation(Common."All Observations" A where Common.TransformCodeableConcept(A.code) in "BMI Ratio")) B
      where B.value is FHIR.Quantity and Common.WithUnit(B.value as FHIR.Quantity, 'kg/m2')
      return Tuple { effective: "Observation Date"(B), bmi: (B.value as FHIR.Quantity).value.value }
      sort by effective
  )

// If no BMI is available, the patient is not assumed to be obese
define "Is Obese":
  Coalesce("Most Recent BMI".bmi >= 30.0, false)

define "Has Young Onset Hypertension":
  "Has Hypertension"
    and Coalesce(AgeInYearsAt(date from "Hypertension Diagnosis Date") < 30, false)
    and not "Is Obese"

/***** Medication Optimization *****/
define "Needs Medication Optimization":
  "Missing Thiazide Optimization" or "Missing Loop Optimization" or "Has Interfering Medication"

define "Historical Medication Concepts":
  (["MedicationRequest"] Rx where Rx.status.value in { 'completed', 'stopped', 'on-hold' }) Rx
    return all FHIRHelpers.ToConcept(Common.getMedication(Rx).code)

define "Missing Thiazide Optimization":
  exists ("Historical Medication Concepts" M where M in "Thiazide Diuretics") and not "Is Taking Thiazide Diuretic"

define "Missing Loop Optimization":
  exists ("Historical Medication Concepts" M where M in "Loop Diuretics") and not "Is Taking Loop Diuretic"

define "Interfering Medication Types":
  ({
    if exists ("Active Medication Concepts" M where M in "NSAIDs") then 'NSAIDs' else null,
    if exists ("Active Medication Concepts" M where M in "Systemic Corticosteroids") then 'systemic corticosteroids' else null,
    if exists ("Active Medication Concepts" M where M in "Combined Oral Contraceptives") then 'combined oral contraceptives' else null,
    if exists ("Active Medication Concepts" M where M in "Systemic Decongestants") then 'decongestants' else null,
    if exists ("Active Medication Concepts" M where M in "Stimulants") then 'stimulants' else null,
    if exists ("Active Medication Concepts" M where M in "Other Antidepressants") then 'antidepressants' else null,
    if exists ("Active Medication Concepts" M where M in "Calcineurin Inhibitors") then 'calcineurin inhibitors' else null
  }) MedicationType where MedicationType is not null

define "Has Interfering Medication":
  exists "Interfering Medication Types"
