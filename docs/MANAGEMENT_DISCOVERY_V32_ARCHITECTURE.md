# Management Discovery v3.2 — Architecture (Phase 0) and backend foundation (Phase 1)

**Branch:** `feature/management-discovery-v32` (from `mvp-stage1` at `3bcae03`).
**Requirements:** `documents/management-questionaire-v3.2/`. The JSON config and the
schemas are the source of truth for wording, IDs, order, options and stored types. The
functional specification and implementation guide define behaviour.
**Companion doc:** `docs/MANAGEMENT_QUESTIONNAIRE_V32_BUILD_PLAN.md` (the phase plan).

---

## 1. What Phase 0 and Phase 1 deliver

| In scope | Not in scope (later phases) |
|---|---|
| Versioned config loaded from the client's JSON, with checksums | Part B screens, voice, Simli/LiveAvatar, OpenAI extraction |
| Per-engagement engine switch | Part C (no endpoint, no job, no prompt) |
| Sessions, drafts, append-only answer revisions, snapshots, profile storage | Invited managers (public link), consultant screens |
| Platform-owned router: A01 → A02 → A03 → gate → B01 … B04 → B30 → B05 … B29 → AB_COMPLETE | Changes to pricing, kickoff emails or employee invitations |
| Scope gate with confirmation, boundary and authority checks | Writing `ManagementDiscoveryContext` rows for synthesis |
| Server validation of every committed answer (schema + business rules) | Consolidated multi-respondent profile |
| Respondent registry for B14/B15/B17/B24 choices | |
| Key-user API, plus a minimal Part A screen | |

## 2. Engine selection

`engagements.management_questionnaire_version` (string, nullable).

- `NULL` (every existing engagement): the KeyPerson leadership conversation. Nothing changes.
- `"3.2.0"`: the v3.2 questionnaire. The leadership page shows the questionnaire instead of
  the KeyPerson chat, and `KeyPerson::Conversation#start!` refuses to start a chat, so the
  two engines never run in one engagement.
- It is set only by an explicit operator action: `rails "management_questionnaire:enable[ENGAGEMENT_ID]"`.
  The task refuses when the engagement already has a KeyPerson session. There is no
  automatic migration and no default.

Engagement statuses are unchanged. The questionnaire runs while the engagement is in
`KEY_PERSON_DISCOVERY`. `AB_COMPLETE` is a state of the questionnaire session, never an
engagement status.

## 3. Components

```
Engagement (management_questionnaire_version = "3.2.0", status KEY_PERSON_DISCOVERY)
 ├─ EngagementDepartment           stable department IDs used as scope_ids
 └─ EngagementParticipant (KEY_USER)
     └─ ManagementQuestionnaire::Session     pinned version, state, cursor, scope, boundary
         ├─ AnswerDraft            one per question; never evidence
         ├─ Answer                 append-only revisions (answer.schema.json)
         ├─ RegistryEntry          apps / data sources / AI apps the respondent named
         ├─ Snapshot               immutable, frozen at AB_COMPLETE
         └─ ManagementDiscoveryProfile   profile.schema.json; created "pending" at AB_COMPLETE
```

| Layer | Files |
|---|---|
| Config | `backend/config/questionnaires/mjadi.management_onboarding/3.2.0/` (copied unchanged from the package, plus `SHA256SUMS`) |
| Services | `backend/app/services/management_questionnaire/` — `catalog`, `variant`, `router`, `scope_gate`, `answer_validator`, `commit`, `drafts`, `registry`, `snapshotter`, `start`, `navigation`, `scope_authority`, `scope_change`, `presenter` |
| Models | `backend/app/models/management_questionnaire/*`, `engagement_department.rb`, `management_discovery_profile.rb` |
| API | `Api::V1::Company::ManagementQuestionnaireController` at `/api/v1/company/management_questionnaire` |
| Frontend | `frontend/src/portals/company/managementQuestionnaire/*`, switched in from the leadership page |

## 4. State machine

```
A_IN_PROGRESS ──A03 committed──► scope gate ──ok──► B_IN_PROGRESS ──B29 committed──► AB_COMPLETE
                                     │                                  (all 33 answered)
                                     └─not ok──► AWAITING_SCOPE ──A03 re-answered / authority approved──► gate
paused_at: an overlay on any open state; keeps the cursor.
SUPERSEDED: a session replaced by a confirmed scope change after B started.
```

- The platform chooses the next question from `section_sequences`. B30 comes fifth in B;
  B29 is last. IDs are never sorted to find the order.
- **Back** moves the cursor to an earlier visited question. **Save & next** commits the
  cursor question and moves to the next one in the sequence.
- Completion needs a committed answer, of any status, for every question. Skipped and
  unknown answers count.

### Scope gate (A03)

B is entered only when **all** of these hold:

1. **Explicit mode.** `A03.mode.company` or `A03.mode.department` is selected. There is no default.
2. **Department names.** For DEPARTMENT, at least one non-blank department name; names must be unique, ignoring case.
3. **Confirmation.** The commit carries `scope_confirmed: true`. The UI asks for it on a summary step.
4. **Within the assigned boundary.** The respondent cannot widen the scope set by engagement administration.
5. **Authority cleared.** `authority_status` is `not_required` or `approved`.

Skip, "Not sure / discuss with Mjadi" (saved as status `unknown`), a missing name, a
duplicate name, no confirmation, or a request outside the boundary → `AWAITING_SCOPE`,
with `awaiting_reason` saying which.

**Assigned boundary for the key user** is taken from the engagement as contracted: a
COMPANY engagement allows company-wide or any department within the company. A
DEPARTMENT engagement allows only its `departments_in_scope`. Asking for more than the
boundary sets `authority_status = pending`. `ManagementQuestionnaire::ScopeAuthority`
records an approval or rejection with the actor. No endpoint calls it yet, because **who
grants authority is an open business decision** (section 7).

**Variant:** COMPANY → `COMPANY`; one department → `DEPARTMENT`; several → `DEPARTMENT_MULTI`.
**Scope IDs:** COMPANY → `company:<id>`; departments → `EngagementDepartment` IDs
(`dept:<id>`). Department rows are found or created by name, ignoring case, with status
`proposed` and source `respondent`. `engagements.departments_in_scope` is not touched.

### Scope change after B started (R10)

Re-committing A03 with a different scope while in B returns `409 scope_change_requires_confirmation`.
Sending `confirm_scope_change: true` creates a new session revision (`revision + 1`,
`parent_session_id`). The old session becomes `SUPERSEDED` with every answer kept. The new
session starts at A01, with drafts pre-filled from the old A01–A03 answers. Drafts are not
evidence, so nothing is reused silently. B answers are never copied.

## 5. Answers

**Draft** (`PUT /draft`): raw text, selections, Other text and structured values, as typed.
It is only shape-checked and never becomes evidence.

**Commit** (`POST /answers`): one transaction, holding a row lock on the session.

- **Idempotency.** `client_request_id` is unique per session. A retry returns the original
  revision and the current state; it never advances the cursor twice.
- **Revisions.** The first commit of a question is revision 1; a later commit adds a new
  row (revision n+1) and marks the previous one `superseded_by`. Rows are never edited,
  except the extraction columns in later phases.
- **Server-computed fields:** `answer_id` (UUID), revision, version, engagement, respondent,
  scope mode and IDs, variant, option labels, input channels, `saved_at`,
  `extraction_status = not_run`.
- **Validation**, in this order:
  1. Status rules.
     - `answered` and `partial` need content.
     - `skipped` must have none.
     - `unknown` and `not_applicable` may carry an explanation.
     - A blank `answered` is rejected; the respondent must press Skip instead.
  2. Option IDs belong to this question's variant.
  3. Choice groups:
     - the group is visible;
     - single-select allows one choice;
     - `max_selections` is respected (3 on B06 and B28);
     - an exclusive option can't be combined with others in its group.
  4. Other text is attached only to a selected option that allows it.
  5. Structured inputs:
     - the input exists and is visible;
     - required record fields are filled;
     - country codes are in the supplied ISO list;
     - `{ref_id}` references exist in this respondent's registry.
  6. Clarification is not allowed where `clarification.max` is 0.
  7. The whole document is validated against `answer.schema.json` (Draft 2020-12, `json_schemer`).
- **Statuses are never inferred.** They come only from the respondent's action: Save, Skip,
  "I don't know", "Doesn't apply", or "Not sure / discuss with Mjadi" on A03. An empty
  value never means none or zero.

## 6. Respondent registry (B14, B15, B17, B24)

Rebuilt from **committed raw inputs** inside the same transaction as the commit. It never
depends on AI extraction.

| Registry | Built from |
|---|---|
| `apps` | B11 `core_apps` + `apps` rows; B12 finance/CRM/HR selections, the function text lists and `apps` rows; B13 `everyday` + `apps` rows |
| `data_sources` | B15 `sources` selections + `data_sources` rows |
| `ai_apps` | B18 `ai` selections + `ai_use` names |

- **Excluded:** options flagged `exclusive` (every one is a "no system" or "not sure"
  option), and an "Other" option with no text. When "Other" has text, that text becomes
  the entry.
- **Entry IDs** are stable for the life of the session: `reg_<sha1(registry|kind|key)>`.
- **Withdrawn entries.** An entry whose source answer is revised and no longer names it is
  marked `withdrawn`, not deleted, so answers that refer to it still resolve.
- **Visibility.** A respondent sees only their own registry entries.

## 7. Open business decisions (not assumed in code)

| # | Decision | What the code does meanwhile |
|---|---|---|
| 1 | Who approves scope authority (company admin, consultant, platform) | `ScopeAuthority` service exists, but no endpoint calls it |
| 2 | Does A03 narrowing a COMPANY contract to departments change the commercial scope? | Treated as inside the boundary (containment), so it proceeds to B |
| 3 | What triggers pricing for v3.2 engagements (key user only vs all respondents) | Pricing untouched. `check_ready_for_pricing!` still looks only at KeyPerson sessions, so a v3.2 engagement can't hand over to pricing yet. |
| 4 | v3.2 consent and retention wording | No consent step yet; must exist before any pilot |
| 5 | How invited managers answer A01–A03 and where their boundary comes from | Only the key user has a session |
| 6 | Single `snapshot_id` in `profile.schema.json` vs several respondents | One pending profile per snapshot |
| 7 | Labels for "I don't know" / "Doesn't apply" (not in the wireframe) | Placeholder labels in the Part A UI |
| 8 | Whether the signed-off q01–q41 set is formally replaced | Legacy config untouched |
| 9 | Website pre-fill (S04) vs existing onboarding pre-fill | Questionnaire never pre-fills |

## 8. Compatibility guarantees

- No existing table changes meaning. The only change to an existing table is a nullable
  column on `engagements`.
- `ConversationSession`, prompts P02–P04, `OnboardingFields`, `Engagements::Transition`,
  pricing and invitations are unchanged.
- The only edit to KeyPerson: `KeyPerson::Conversation#start!` raises `NotAvailable` when
  the engagement uses v3.2. When the column is `NULL` (every existing engagement and the
  company 45 demo), behaviour is unchanged.
- `ManagementDiscoveryContext` is not written. Synthesis, the dashboard and employee
  discovery read exactly what they read before.

## 9. Left for Phase 2

- Part B screens on the same renderer, including registry-sourced choices.
- Lifecycle integration:
  - engine-aware kickoff;
  - `check_ready_for_pricing!` reading AB_COMPLETE (needs decision 3);
  - `leadership_json` for the dashboard.
- Invited managers: public link, assigned boundaries, invitations sent by hand.
- Endpoint for scope authority decisions (needs decision 1) and the consultant view.
- Extraction (P05), profile builder (P06), and the MDC adapter (makes
  `management_discovery_contexts.conversation_session_id` nullable).
- Consent and retention step (needs decision 4). Voice.
