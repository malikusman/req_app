# Management Questionnaire v3.2 — Build plan (Parts A and B)

**Status:** Draft for team review. No code has been changed. Drafted 27 Nov 2026.
**Requirements:** `documents/management-questionaire-v3.2/` (README, 02 spec, 03 implementation guide, JSON config, schemas, 04 acceptance plan). Where this plan and that package disagree, the package wins.
**Out of scope:** Part C (no endpoint, prompt, job or UI), Arabic release, production launch.

---

## 1. Assumed decisions (confirm before Phase 1)

These were open questions. Each has a default chosen so the plan can be concrete. If you change one, revise the phases that list it under "Depends on".

| # | Decision | Default in this plan | Why |
|---|---|---|---|
| D1 | v3.2 vs KeyPerson | A per-engagement switch, `engagements.management_questionnaire_version`. `NULL` keeps today's KeyPerson flow. `"3.2.0"` replaces KeyPerson for that engagement during the `KEY_PERSON_DISCOVERY` status. The two engines never run in the same engagement. | Existing engagements, the e2e tests and the company 45 demo stay untouched. Lets the pilot switch on one engagement at a time. |
| D2 | Overlap with the onboarding form | Leave `OnboardingFields` unchanged. The questionnaire never pre-fills from onboarding answers or the website. Reusing confirmed details "with permission" comes later. | The spec forbids pre-fill. Asking twice is a pilot finding, not something to fix now. |
| D3 | Pricing trigger | Move to `STAGE_1_PRICING` when the key user's assignment reaches `AB_COMPLETE` **and** every planned department has a headcount. Headcounts still come from the existing scope card, shown after AB_COMPLETE as an engagement-administration step, never as a numbered question. | Former A06 now belongs to engagement administration. The scope card already does this job. |
| D4 | Arabic | v3.2 runs in English only. Engagements needing Arabic stay on KeyPerson until an approved translation exists. Build RTL-safe layout now. | The package says no Arabic translation is approved. |
| D5 | Department identity | New `engagement_departments` table with stable IDs. `departments_in_scope` stays as is for existing code and is kept in sync from the confirmed rows. | `scope_ids` and per-department tags need stable IDs. Names aren't enough. |
| D6 | Profile vs ManagementDiscoveryContext (MDC) | Keep the full v3.2 profile in its own table, **and** write a compatibility row into `management_discovery_contexts` (with `schema_version = "MDP.3.2-adapter"`) so synthesis, the dashboard and `agent_context` keep working without changes. | Synthesis (`context_pack.rb:37`, `LEADERSHIP_FIELDS`) reads MDC only. One adapter is less risky than changing every consumer. |

---

## 2. Architecture

```
Engagement (management_questionnaire_version = "3.2.0")
 └─ EngagementParticipant (KEY_PERSON; key user or invited manager)
     └─ ManagementQuestionnaire::Session   pinned version, state, cursor, scope, variant
         ├─ AnswerDraft        one per question, mutable, never evidence
         ├─ Answer             append-only revisions, answer.schema.json
         │    └─ extraction    fields + field_evidence, async, needs schema check
         ├─ Snapshot           immutable, frozen at AB_COMPLETE
         └─ Profile            profile.schema.json, consultant-reviewed
              └─ MDC adapter row → synthesis, dashboard, agent_context (unchanged)
```

Principles taken from the package:
- **The platform owns the order.** `Router` reads `section_sequences`. The LLM only extracts facts, and checks whether a clarification is allowed within a limit the platform sets. It never picks the next question.
- **The config is imported, never transcribed.** The frontend gets question text, options and controls from an API that serves the pinned JSON. This replaces the current pattern of a TS copy, a Ruby whitelist and a regex parity check.
- **Raw evidence is kept separate from interpretation.** Raw text, chosen option IDs and labels, Other text per option, and structured inputs are stored apart from the extracted `fields`.
- **Changing scope creates a new session revision**, never an edit in place.

### Namespace and files (proposed)

| Layer | Location |
|---|---|
| Config assets | `backend/config/questionnaires/mjadi.management_onboarding/3.2.0/` — `questionnaire.json`, `answer.schema.json`, `profile.schema.json`, `countries.iso3166.json`, `SHA256SUMS` |
| Services | `backend/app/services/management_questionnaire/` — `catalog.rb`, `router.rb`, `variant.rb`, `validator.rb`, `scope_gate.rb`, `commit.rb`, `drafts.rb`, `snapshotter.rb`, `extraction.rb`, `profile_builder.rb`, `mdc_adapter.rb`, `kickoff.rb`, `invite.rb`, `consultant_view.rb` |
| Models | `backend/app/models/management_questionnaire/` — `session.rb`, `answer_draft.rb`, `answer.rb`, `snapshot.rb`, `profile.rb`; `backend/app/models/engagement_department.rb` |
| Jobs | `management_questionnaire_extraction_job.rb`, `management_questionnaire_profile_job.rb` |
| Prompts | `backend/app/prompts/p05_mq_answer_extraction.v1.txt`, `p06_mq_profile.v1.txt` (Part C prompt: none) |
| Controllers | `api/v1/company/management_questionnaire_controller.rb`, `api/v1/public/management_questionnaire_controller.rb`, `api/v1/consultant/management_questionnaire_controller.rb`, shared concern `management_questionnaire_endpoints.rb` |
| Frontend | `frontend/src/portals/shared/questionnaire/*` (renderer), `portals/company/ManagementQuestionnaire.tsx`, `portals/public/ManagementQuestionnaireLink.tsx`, a consultant tab inside `ConsultantLeadership.tsx` |
| Docs | `docs/MANAGEMENT_QUESTIONNAIRE.md`, a design doc beside `KEY_PERSON_DISCOVERY.md` |

---

## 3. Data model

All tables are new except the column added to `engagements`. No existing table changes meaning.

**`engagements`**
- Add `management_questionnaire_version` (string, null). `NULL` means the KeyPerson engine.

**`engagement_departments`** (D5)
- Columns: `engagement_id`, `name`, `parent_unit`, `boundary_note`, `status` (proposed / confirmed / withdrawn), `source` (onboarding / respondent / consultant), `created_by`.
- Unique on (`engagement_id`, lower(`name`)).
- Department suggestions in A03 only fill editable entries. A row becomes `confirmed` only on explicit confirmation.

**`management_questionnaire_sessions`**
- Owner and version: `company_id`, `engagement_id`, `engagement_participant_id`, `questionnaire_id`, `questionnaire_version` (pinned).
- State: `state` (A_IN_PROGRESS / AWAITING_SCOPE / B_IN_PROGRESS / AB_COMPLETE / ABANDONED), `paused` (bool), `cursor_question_id`.
- Scope:
  - `scope_mode` (COMPANY / DEPARTMENT / null) and `scope_ids` (text[]).
  - `variant` (COMMON / COMPANY / DEPARTMENT / DEPARTMENT_MULTI).
  - `scope_status` (unconfirmed / confirmed).
  - `authority_status` (not_required / pending / approved / rejected).
  - `assigned_boundary` (jsonb). This is the limit set by engagement administration; the respondent can never widen it.
- Other: `clarification_counts` (jsonb by question), `language`, `consent_recorded_at` / `consent_text_version`, `revision` (session revision number for scope changes), `parent_session_id`, `state_history` (jsonb), `lock_version`, `started_at` / `last_activity_at` / `completed_at`.
- Unique on (`engagement_participant_id`, `revision`).

**`management_questionnaire_answer_drafts`**
- Columns: `session_id`, `question_id`, `payload` (jsonb), `updated_at`. Unique on (`session_id`, `question_id`).
- A draft is never evidence and never extracted.

**`management_questionnaire_answers`** (one row = one committed revision, per `answer.schema.json`)
- Identity: `answer_id` (uuid), `revision`, `question_id`, `questionnaire_version`, `engagement_id`, `respondent_id`.
- Scope and status: `scope_mode`, `scope_ids`, `variant`, `status`, `language`, `input_channels`.
- Raw evidence: `raw_answer`, `selected_option_ids`, `selected_option_labels`, `other_text_by_option`, `structured_input_values`.
- Extraction: `fields`, `field_evidence`, `evidence_refs`, `conflict_ids`, `clarification_used`, `extraction_status`, `extraction_attempts`, `extraction_error`.
- Bookkeeping: `client_request_id` (unique, for idempotent retries), `superseded_by_id`, `saved_at`.
- Rows are never updated except the extraction columns and `superseded_by_id`.

**`management_questionnaire_snapshots`**
- Columns: `snapshot_id` (uuid), `session_id`, `questionnaire_version`, `scope_mode`, `scope_ids`, `respondent_id`, `answer_ids` (the current revision of each question), `payload`, `checksum`, `created_at`.
- The model is read-only once saved. This is the future Part C input and is not sent anywhere in this release.

**`management_discovery_profiles`**
- Columns: `profile_id`, `snapshot_id`, `engagement_id`, `status` (pending / ready / failed / needs_review / consultant_reviewed), `payload` (validated against `profile.schema.json`), `prompt_version`, `reviewed_by`, `reviewed_at`.

**`management_discovery_contexts`**
- Make `conversation_session_id` nullable.
- Add `management_questionnaire_session_id`.
- Add a check constraint that exactly one of the two is set.
- Existing rows are unaffected.

Audit: state changes go to `state_history` and to `PlatformAuditService`, matching what `Engagements::Transition` already does.

---

## 4. Build phases

Each phase lists its deliverables, the acceptance IDs from `04_Acceptance_Test_Plan.md` it must pass, and its exit gate. Each phase runs behind the D1 switch, so nothing reaches existing engagements.

### Phase 0 — Groundwork (S)
- Get sign-off on D1–D6, and get product-owner review of the proposed options (release_status is `pending_owner_review`).
- Copy the package files into `config/questionnaires/…/3.2.0/` with checksums.
- Add the `json_schemer` gem. The backend has no JSON-schema validator today.
- CI: run `reference_checks.py` against the copied files (Python 3 + `jsonschema`). The 20 tests must stay green.
- Snapshot the current test suite as a baseline so non-regression can be shown: RSpec, e2e `onboarding`, `key_person` and `pricing`.

**Exit:** decisions are recorded, and CI runs the reference checks.

### Phase 1 — Catalog, data model, router (M)
- `Catalog.fetch(version)` loads the JSON, checks the checksum and caches it. It returns `question(id, variant)`, `sequence`, and `transition_text`.
- `Variant.for(scope_mode, scope_ids)` works only before scope is set (COMMON), then picks COMPANY, DEPARTMENT or DEPARTMENT_MULTI.
- `Router` is pure Ruby and ports `route()` / `next_id()`. A01 → A02 → A03 → gate → B01 … B04 → B30 → B05 … B29 → AB_COMPLETE.
- Migrations from section 3, plus models with state validations.
- RSpec: port the 20 reference contract tests to Ruby. Add the order test: B30 is fifth in Part B, B29 is last, and the order is never derived from sorted IDs.

**Exit:** the router and catalog specs pass, and both the Ruby and Python contract suites are green.
**Acceptance:** R09 (order part).

### Phase 2 — Scope gate and authority (M) · *Depends on D5*
- `ScopeGate` decides between B01 and AWAITING_SCOPE:
  - **Mode:** COMPANY or DEPARTMENT must be explicitly selected; never fall back to COMPANY.
  - **Department names:** for DEPARTMENT, at least one confirmed, non-blank, unique department name.
  - **Boundary:** `assigned_boundary` must contain the requested scope.
  - **Authority:** `authority_status` must be not_required or approved.
- A03 skip, "Not sure / discuss with Mjadi", unknown or a contradictory answer → AWAITING_SCOPE, save, and notify the lead consultant. One neutral clarification is allowed, counted by the platform.
- Consultant / admin actions: set assigned boundary, approve or reject authority, confirm departments. Only these actions can widen scope.
- **Scope change after B has started:** require explicit confirmation, then create a new session revision with `parent_session_id`. Old answers stay linked to their original scope and are never copied over automatically.
- Keep `engagement.departments_in_scope` in sync from the confirmed `engagement_departments` rows, so existing code keeps working.

**Exit:** R01–R08 and R10 pass at request-spec level.

### Phase 3 — Answer persistence and validation (M)
- Drafts endpoint: autosave, no validation beyond shape, no extraction.
- `Commit`:
  - Runs in one transaction with a row lock / `lock_version`.
  - `client_request_id` makes retries idempotent: a repeat returns the original result and the cursor doesn't move twice.
  - Sets the revision number and marks the old revision superseded.
  - Validates against `answer.schema.json`, then runs `Validator` (business rules):
    - option IDs belong to the current variant;
    - single/multi limits and the max-3 cap on B06/B28;
    - exclusive options within the same group;
    - hidden fields or options not submitted as current;
    - Other text only for a chosen Other option;
    - a clarification flag is not allowed on B29;
    - `scope_ids` sit inside the assigned boundary.
  - Queues extraction, then returns the next state from `Router`.
- Status rules:
  - answered / partial / unknown / not_applicable / skipped are distinct;
  - a blank draft is never an answer;
  - choices alone with blank text are valid;
  - an empty or missing value never means none or zero.
- Pause and resume keep the version, drafts, cursor and clarification counts.
- History endpoint: list the revisions for a question.

**Exit:** U02–U06, D01, D03 (backend part), D04 and D10 pass.

### Phase 4 — Form renderer, frontend (L) · *Depends on D4*
- `GET /company/management-questionnaire` returns the pinned config for the current question and variant, the session state and the draft.
- Components in `portals/shared/questionnaire/`:
  - Page structure: `QuestionScreen`, `ProgressHeader` ("Question n of 3" in A, "n of 30" in B), `SectionTransition` (B01, B21).
  - Choices: `ChoiceGroup` (checkbox or radio, exclusive options with visible feedback, search for long lists, collapse on mobile).
  - Structured inputs: `text`, `text_list`, `record_list`, `combobox` (custom values allowed), `country_select` (ISO list, may be left blank), `integer`, `url`.
  - `ThinkingPrompts`, clearly marked as not selectable.
  - `ScopeStep` for A03: the department entry appears inside A03, not as its own numbered question. "Not sure / discuss with Mjadi" is a separate action.
- Layout: answer on the left and choices on the right on desktop; stacked on mobile; B29 full width; no horizontal scrolling.
- Accessibility: keyboard use, visible focus, labels, and `dir` attributes ready for RTL.
- Reuse `FieldRenderer` / `useFormAutosave` patterns where they fit. Don't change `LeadershipChat.tsx`.
- `CompanyLeadership.tsx` shows either the questionnaire or KeyPerson, depending on `engagement.management_questionnaire_version`.
- Public signed-link page for invited managers, mirroring `LeadershipLink.tsx`.
- Playwright `e2e/management_questionnaire.spec.ts`: COMPANY path, DEPARTMENT path, multi-department path, pause and resume.

**Exit:** U01–U14 checked manually on desktop and mobile; the e2e test is green; the existing e2e tests are still green.

### Phase 5 — Extraction, snapshot, profile, MDC adapter (L) · *Depends on D6*
- `ManagementQuestionnaireExtractionJob` (prompt P05):
  - **Input:** question ID, the exact scoped wording, the allowed options and fields, the answer, and only the relevant earlier confirmed facts. Transcripts are wrapped as untrusted content, and the model gets no tools.
  - **Output:** `fields` and `field_evidence`, validated against `fields_<QID>` in `answer.schema.json`.
  - **Failure:** invalid output → `needs_review`; errors → limited retries, then `failed` and the consultant queue. The respondent is never asked to repeat an answer.
- `Snapshotter` runs on AB_COMPLETE: it picks the current revision of each question and freezes them.
- `ManagementQuestionnaireProfileJob` (prompt P06):
  - Validates the output against `profile.schema.json`.
  - Builds reported facts, the app and data registries, verification items, conflicts (across respondents too), untested hypotheses (the 12 directions in Appendix 1) and the discovery plan.
  - If extraction is still pending, the profile is `pending`.
  - Must never contain savings figures, headcount advice or build specs.
- `MdcAdapter` maps the profile onto `LEADERSHIP_FIELDS` and writes a compatible MDC row:

  | MDC field | Source questions |
  |---|---|
  | `strategic_objectives` | B03 |
  | `ambition_and_missed_capability` | B10 |
  | `management_priorities` | B21 |
  | `priority_areas`, `concerns` | B06, B09 |
  | `operational_bottlenecks` | B07, B08 |
  | `people_and_capacity` | B04, B20 |
  | `systems_view` | B11–B17 |
  | `reporting_gaps` | B22 |
  | `decision_structure` | B23 |
  | `data_document_concerns` | B05, B15 |
  | `constraints` | B25, B27 |
  | `success_definition` | B28 |
  | `PlannedInitiative` rows | B26 |

  It creates no `StrategicFinding` rows, because a hypothesis is not a finding. The mapping needs consultant review.
- Consultant UI: answers with their revisions and evidence, the extraction review queue, retry, the profile, and the discrepancy register.

**Exit:** D02, D05–D09 and P01–P05 pass. Synthesis runs end to end on an engagement that used the questionnaire.

### Phase 6 — Voice and conversation mode (M)
- Voice input reuses the KeyPerson voice-note path: upload, then `Openai::Client#transcribe_audio`. The transcript comes back into the answer box for editing and is committed with `input_channels: ["voice", …]`. The audio is not kept.
- Conversation layout: the exact configured wording is shown and read; option lists are never read out. If the respondent asks for examples, give at most two or three neutral ones from the config. The respondent can switch between voice and typing on the same question without losing anything.
- Clarification check: a small LLM call decides whether the configured condition is met, but the platform enforces the limit (0 or 1).
- Spoken questions (text-to-speech) are **not** in this plan. KeyPerson has none today, so raise it as a follow-up decision if needed.

**Exit:** V01–V05 pass. V06 is limited to English mixed with product names until Arabic is approved.

### Phase 7 — Engagement lifecycle integration (M) · *Depends on D1, D3*
This phase is where existing code paths get small switches on the engine. Every change must leave the KeyPerson path byte-for-byte the same in behaviour.

| Touch point | Change |
|---|---|
| `Api::V1::Company::OnboardingController#hand_over!` (line 183) → `KeyPersonKickoffJob` | Branch: if the version is set, run `ManagementQuestionnaire::Kickoff`, which creates the key-user assignment and sessions for invited managers. |
| `Engagements::Transition#check_ready_for_pricing!` (around line 88) | Engine-aware check: KeyPerson session finished, **or** questionnaire session AB_COMPLETE. The headcount rule is unchanged. |
| New completion hook | On AB_COMPLETE: snapshot, profile job, notify the consultant, show the scope card, call `KeyPerson::Completion.hand_over_to_pricing` (reused as is). |
| `Dashboard::CompanySummary#leadership_json` (line 75), `Platform::EngagementsController` (line 103), `KeyPerson::ConsultantView` | Read the questionnaire session when the engine is v3.2. |
| Invites and reminders | `ManagementQuestionnaire::Invite` mirrors `KeyPerson::Invite` (signed token, 14-day expiry). Invites are never sent automatically (implementation guide §1). Reminders are a follow-up. |
| Consent | Reuse the consent pattern and text versioning from `KeyPersonConversationEndpoints`. |

**Exit:** the full lifecycle works on a test engagement, from onboarding through AB_COMPLETE to pricing. All existing RSpec and e2e suites still match the Phase 0 baseline.

### Phase 8 — Security, QA, pilot, release gates (M)
- Tenant and engagement scoping on every endpoint; a respondent can reach only their own session.
- Keep secrets out of logs and model telemetry. Unexpected secrets in answers are redacted before extraction (S02).
- Run S01–S05, then the pilot set (manufacturer, services company, distributor, small company with no IT, CEO company-wide, finance and procurement heads). Measure real completion times; never enforce a timer.
- Release gates (04 plan): reference checks green, the owner approves the English content and options, consent and retention approved, consultants have reviewed profiles, team sign-off. Part C stays disabled.

---

## 5. Non-regression guardrails
- The KeyPerson engine, prompts P02–P04, `ConversationSession` and `OnboardingFields` are not changed. `ConversationSession::SESSION_TYPES` stays `KEY_PERSON` only, because at least 10 call sites assume `participant.conversation_sessions.last` is a KeyPerson session.
- The legacy `QuestionnaireConfig` (q01–q41) and `questionnaireOptions.ts` are left alone. They appear to be the "original 41-question inventory" in spec Appendix 2. Deleting them is a separate clean-up.
- **Demo data:** never run `demo:*` rake tasks or migrations with seed resets against **company 45** (Meridian walkthrough). It stays on the KeyPerson engine because its version column stays `NULL`.
- Required green suites at every phase exit:
  - `spec/services/key_person/**`
  - `spec/requests/api/v1/{company,consultant,public}/key_person_*`
  - `spec/requests/onboarding_flow_spec.rb`
  - the synthesis specs
  - e2e `onboarding`, `key_person`, `pricing`

## 6. Open items to raise with the client or product owner
1. Legacy option-ID mapping: no v3.1 build exists in this codebase, so there is nothing to migrate. Confirm that no v3.1 data exists anywhere else.
2. Spoken questions (text-to-speech) for conversation mode — wanted for the pilot?
3. Who approves scope authority in engagement administration: company admin, consultant, or both?
4. Retention and deletion of answers and voice transcripts, and consent wording for v3.2.
5. Whether invited managers' answers feed the same profile (with a discrepancy register) or one profile per respondent. This plan builds one profile per respondent snapshot plus an engagement-level conflict view.

## 7. Rough sizing
S ≈ under 1 week, M ≈ 1–2 weeks, L ≈ 2–3 weeks for one full-stack developer. These are not estimates to commit to. Phases 3 and 4 can overlap once Phase 2's API is fixed. Phase 6 can run in parallel with Phase 5.

| Phase | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|---|
| Size | S | M | M | M | L | L | M | M | M |
