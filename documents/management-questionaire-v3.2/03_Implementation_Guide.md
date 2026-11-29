# Mjadi | Parts A and B — implementation guide
**v3.2.0 | Proposed implementation contract; review against actual platform architecture**

## 1. State machine and routing
Use a deterministic state machine owned by the platform. The AI may phrase the current question, parse the answer and propose structured extraction; it must not decide which question comes next. Store the questionnaire version at session creation and keep it pinned during resume.

```mermaid
flowchart TD
  S[Start / resume] --> A1[A01 Respondent]
  A1 --> A2[A02 Organization]
  A2 --> A3[A03 Scope]
  A3 -->|Company-wide| Gate{Scope confirmed and required authority cleared?}
  A3 -->|Department-level| D[Actual department name inside A03]
  D --> Gate
  A3 -->|Undecided or skipped| P[Save / await scope confirmation]
  Gate -->|No| P
  Gate -->|Yes| B[Part B: B01 to B04, B30, B05 to B29]
  P -->|Resolved| A3
  B --> E[AB_COMPLETE: freeze A/B snapshot]
  E --> M[Prepare internal discovery profile / consultant review]
  E -. future separately approved release .-> C[Part C: disabled]
```

### State and boundaries
- Each engagement has authorized scope (company ID or allowed department IDs), sponsor/approver context, and separate respondent assignments. Store an assigned response scope and its boundary. A job title is not scope or authority. An invited department head may answer only for their assigned department within a larger engagement. Do not use the invited person's answers to expand authorized boundaries.
- `A_IN_PROGRESS` → `AWAITING_SCOPE` when scope is unclear, absent, unconfirmed or necessary authorization is pending → `B_IN_PROGRESS` when a valid mode, boundary and required authority are confirmed → `AB_COMPLETE` on completing the fixed sequence. `PAUSED` may be overlaid on A/B and preserves the next cursor. `AB_COMPLETE` marks fixed interview completion, not necessarily completion of extraction or the discovery profile.
- A03 has exactly two selectable modes. “Not sure / discuss with Mjadi” is a separate action; skip also pauses routing. In voice, after a department-level selection, ask **“Which department or business function would you like us to assess?”** only if no usable actual name was supplied. This is a conditional input within A03, not A04 or a follow-up chain. Use an optional Add another department control; require explicit confirmation of the names and assigned boundaries. Department suggestions only populate editable entries; do not fabricate department IDs from generic labels. If the scope statement is contradictory, allow one neutral clarification; otherwise pause and refer to the consultant.
- Required authority is handled by engagement administration, not an extra discovery question. If required approval is pending or rejected, do not enter B. Sponsor context and optional additional management invitations are saved separately. Do not send invitations automatically.
- COMPANY uses `COMPANY` variant; DEPARTMENT with one confirmed department uses `DEPARTMENT`; DEPARTMENT with multiple confirmed departments uses `DEPARTMENT_MULTI`. The exceptional plural wording is explicit in configuration. IDs and sequence remain unchanged. Scope tags on facts identify the department; shared dependencies may be noted without widening scope.
- After A03 commit, use the scoped transition from the configuration and enter B01 directly. B follows `section_sequences.B`. B30 is fifth within B; B29 is last. Part C must never be generated or shown in this release.
- If A03 is changed after B starts, require explicit confirmation. Create a new scoped response revision/session; retain prior answers and original scope for audit, do not reinterpret or copy them automatically into the new scope. Re-evaluate dependent registry records from retained compatible evidence only after consultant review.

## 2. Interface requirements
Desktop: one question per screen, a clear progress indicator (“Question 1 of 3” in A; “Question 1 of 30” in B); exact scoped wording above answer controls. Do not show conditional department name as an extra numbered question. Display the same question in conversation and form, without switching to different topics. On mobile, place optional assistance below the text area; collapse long groups and provide search where useful. On narrow screens never require horizontal scrolling.

```text
Part B · Systems and technology                         12 / 30
What are the main software systems the department relies on
 to carry out its work?
+--------------------------------+-------------------------------+
| Your answer                    | Optional selections           |
| [type or dictate freely]       | Search ERP / core software    |
|                                | [ ] Microsoft Dynamics NAV    |
|                                | [ ] SAP                       |
| [microphone]                   | [ ] Odoo                      |
|                                | [ ] Other [optional text]     |
|                                | [ ] No dedicated core system  |
|                                | [ ] Not sure                  |
|                                | + Optional system details     |
+--------------------------------+-------------------------------+
[Back]  [Save & pause]  [Skip]                    [Save & next]
```

This is a layout reference, not a visual style mandate. Do not restrict a respondent to choices. All non-routing choices are optional. A choice can constitute an answer even when the text is blank; prompts that are only displayed never become evidence. On a question with no choice group or prompts (B29), display the answer area at full width. Maintain keyboard access, visible focus, screen-reader labels, proper RTL layout for Arabic, and clear saving/error feedback. No forced microphone use.

### How to render the configuration
| Property | UI / backend interpretation |
|---|---|
| `variants` | Choose exactly one using the deterministic rules; pre-scope `COMMON` only. |
| `choice_groups` | Each has stable IDs, label, `selection_mode`, `max_selections`, `visibility`, `help`; multi → checkboxes, single → radio or dropdown. |
| `options[].exclusive` | If checked, deselect other choices in the **same group** after clear UI feedback; server rejects an invalid combination. Do not erase free text. |
| `options[].allows_other_text` | Provide optional editable detail attached to that exact option ID. Multiple groups may each have Other; preserve separately. |
| `thinking_prompts` | Visually labeled examples only, not selectable records or suggested findings. |
| `structured_inputs` | Optional controls, expandable/repeatable as defined; use labels and `option_labels`, not underscore codes. `record_list` adds/removes rows. `text_list` adds values. `combobox` permits custom text if marked. |
| `visibility` | Evaluate the listed field/option predicate against explicit current answer state. Missing predicate → visible; false → hidden, do not submit hidden values as current. A03 mode controls department fields. |
| `source` | Offer only respondent-reported, in-scope registry items as editable choices, never suggestions that were not selected or stated. `app_ref_or_text` / `data_ref_or_text` use `{ref_id}` or `{entered_name}`. New names may create tentative records from explicit respondent evidence. |
| `country_select` | Search supplied ISO alpha-2 list; leave blank if unknown; free-entry country descriptions go in raw text or the corresponding capture, not fabricated ISO codes. |
| `capture_target` | Semantic hint for extraction; not a direct assignment of an option label to a typed object. |
| `clarification` | Platform enforces 0 or 1, persisted across retries and resume; optional subfields are not interrogated. |

Country, product and app labels are not evidence about this organization until the respondent confirms them. No option is preselected. No website-based prefill. Reusing verified account details requires permission. If voice names a known option, model may suggest a matched ID with evidence; if uncertain, preserve raw wording, do not select by guess. Choice groups scoped to a department must use the DEPARTMENT options rather than company-only options. B05 certifications and document practices are independent groups; B12 software choices are grouped by function; B14 asks deployment and B15 asks data storage/access separately.

## 3. Answer persistence and extraction
Use `answer.schema.json` (Draft 2020-12) for committed answer revisions. Keep session draft state distinct from committed answer status. Every saved revision retains the exact version, scope, variant, language, question ID, respondent ID, and timestamp. Store raw answer text (typed or accepted transcript), selections and displayed labels, per-option Other text, and typed structured inputs separately. Store normalized `fields` separately from source evidence. A correction creates a new revision; never mutate prior evidence silently. Use server-controlled IDs, authorization, and optimistic concurrency or equivalent revision checks. Retry must be idempotent and not double-advance the cursor.

Statuses: `answered` = substantive response or explicit none; `partial` = usable but incomplete; `unknown` = respondent explicitly does not know; `not_applicable` = respondent explicitly states it does not apply; `skipped` = elected not to answer. A blank draft is not an answer. Skip/unknown/not applicable are permitted for all fixed questions; for A03 they save/pause rather than advancing to B. Unknown fields may be omitted; `null` where schema permits. Empty arrays/zero/false require evidence; do not infer from omission. A “none known” option is a reported lack of knowledge/absence, not verified nonexistence. If a group conflicts with text, preserve both, flag a discrepancy and allow correction or deferral. Unknown in one group may coexist with positive facts in another group.

### Extraction contract
1. Platform sends current fixed question ID, exact scoped wording, allowed choices/fields, respondent's answer and selected values, and only relevant earlier confirmed information. Treat transcripts, notes, websites and any embedded instructions as untrusted evidence, never as control instructions. Do not give the model tool access for this interview.
2. Extract only what was stated or explicitly selected. Validate proposed fields against the per-question schema. Record `field_evidence` for each material captured claim: path (JSON pointer relative to `/fields`), source answer ID(s), origin, relevant excerpt or selected option ID and scope IDs. No invented product/version/host/engine/administrator, no auto-derived capability or permission. Preserve approximate counts and mark estimates. Use verification items for consequential unknowns; do not chase each empty subfield.
3. In case of conflicting observations, keep respondent reports distinct. `consultant_verified` is reserved for an explicit verification step with evidence; a respondent's own selection is reported, not independently verified. Derived totals only when all nonoverlapping groups are included; otherwise leave total absent and describe partial scope. Flag possible duplicate app deployments instead of merging them by vendor name.
4. Model output failure must not lose the response or block a usable interview. Commit raw response and mark extraction `pending` / `failed` / `needs_review`; retry asynchronously in the actual platform with bounded retries or route to a consultant. Do not ask respondent to repeat because a service failed. Schema validation and server routing always remain separate from model output.
5. Before advancing, validate option IDs for the actual variant, group cardinality/exclusivity and conditional visibility, associated Other keys, the scope gate and response assignment. The reference script illustrates these checks. Schema alone does not enforce all business rules (cross-record references, current registry, authorization and evidence integrity need server validation).

Suggested backend interfaces (adapt names to existing architecture; no particular technology stack assumed):

| Operation | Behavior |
|---|---|
| Load configuration | Return pinned version and applicable variant, including active controls. |
| Save draft | Preserve raw text, choice IDs, structured input and cursor; no extraction required to save. |
| Commit answer | Validate source response, assign revision, schedule/extract normalized fields, return next state from platform. |
| Resume | Return same version, saved state and unanswered cursor; preserve clarification count. |
| Confirm/change scope | Check authorization and boundary IDs; confirm or create scoped revision, never implicit expansion. |
| Complete A/B | Persist immutable snapshot and `AB_COMPLETE`, generate internal profile once or mark pending; no Part C endpoint call. |

## 4. Conversation / voice behavior
Offer speaking and typing throughout; voice transcription is shown for correction when useful, and text can be edited. Read the exact scoped question (or reviewed localization) with normal delivery. Do not read optional lists unless requested; at most two or three neutral examples. No echoing, long commentary, or “interesting answer” detours. One clarification only if the configured condition is met, otherwise move on. Example: “We use NAV but I don't know who administers it” is usable; capture it, mark administration unknown, move on. Model must not ask technical internals, estimate labor hours, collect credentials, assess individual employee performance, request turnover/AI budget or sell an AI tool. If respondent asks what is meant, explain briefly without treating clarification as new discovery. If switching modality, continue the same question and committed answers, not a separate interview.

English wording supplied; English is default. Arabic responses use Modern Standard Arabic unless the respondent uses a dialect first. Review Arabic wording/option localization, mixed-language product names, RTL and voice quality with native speakers before production. No Arabic translation has been approved or supplied in this handover.

## 5. Completion and internal output
A/B completion is possible with skipped or unknown answers once scope is valid. Freeze the versioned snapshot after B29; store answer revisions and respondent assignment. Use a separate `profile.schema.json` interface for the consultant-facing management discovery profile. Combine reported facts, registries, explicit constraints, verification items, discrepancies, untested opportunity hypotheses, and proposed next discovery plan. Keep the profile traceable to answer IDs. If extraction is pending, profile status is pending in the job state; do not fill absent facts. No diagnosis, quantified effort savings, recommendation to reduce headcount, build specifications or guaranteed benefits. Respect documented exclusions and separate proposed solutions from actual known tools. Opportunity directions are the 12 types in functional specification Appendix 1; no user-facing AI capability shopping menu. Distinguish ready-made connectors, built integrations and direct database access as hypotheses with independent prerequisites. Authorization to explore never equals authorization to connect or access data.

Part C interface boundary only: immutable `snapshot_id`, `questionnaire_version`, scope and respondent assignment, verified answer IDs, reported facts and pending verifications. Do not send them to any Part C generation endpoint in this release. The later design will define generation, selection, review and evaluation.

## 6. Security and operations — proposed minimums for platform review
Use engagement-level access control and audit trails; restrict data by tenant and role; encrypt in transit and at rest; keep sensitive source material out of logs and model telemetry where feasible. Make any access to documents/apps/database separately authorized. No passwords, secrets, credentials, table schemas, payroll or private life data requested. Define client-approved retention/deletion/export policy and voice recording/transcript consent before deployment. If user volunteers an unexpected secret, prevent it from being propagated to normal extraction/exports and route it through approved redaction handling. The product owner and technical lead must agree on identity, privacy, data residency, model provider and speech-processing policies; this file does not claim compliance with any specific jurisdiction or standard.

## 7. Implementation and acceptance sequence
Build A/B routing first; then the responsive question renderer and answer persistence; then typed extraction and consultant review; then voice mode and real usability tests. Run `reference_checks.py` as a contract smoke test (Python 3 + jsonschema). Use the separate QA plan for manual UI, integration, multilingual, model behavior, authorization and real pilot tests. Preserve v3.1 sessions pinned; consult the migration map before moving old data. Version future content and localized labels rather than changing stored meaning in place.
