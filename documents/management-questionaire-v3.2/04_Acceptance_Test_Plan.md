# Mjadi | A/B development acceptance test plan
**Version 3.2.0 | Tests to run on implementation before launch**

The reference checks cover the configuration and example contracts. The following are required integration/manual tests for the live platform; none is represented as already executed against a running application. Test with fictional or properly authorized data.

| ID | Scenario | Expected result |
|---|---|---|
| R01 | CEO selects company-wide | A01–A03 only; department controls hidden; immediately B01 COMPANY. |
| R02 | Department head selects procurement | Actual department confirmed in A03; B01 DEPARTMENT wording; no A04–A06 screens. |
| R03 | CEO chooses department-level | Same behavior as R02, no company-wide default based on title. |
| R04 | Additional department explicitly selected | Only two engagement modes; plural variant; per-department tags; no scope expansion. |
| R05 | A03 skipped, unknown or conflicting | Save/await scope; no B or automatic COMPANY. |
| R06 | Department-level without actual department name | Stay in A03; allow conditional entry, no B. |
| R07 | Scope approval pending or denied | Save/route for authorized review; no scope expansion or B until cleared. |
| R08 | Invited manager assigned restricted scope | Render only assigned scope; attempt to widen rejected. |
| R09 | Complete B | Exact configured sequence, B30 after B04, B29 last; AB_COMPLETE only, no Part C. |
| R10 | Change scope after entering B | Confirmation/new scoped revision; original answers preserved, no silent reuse. |
| U01 | Desktop / mobile render | Text left, choices right on desktop; below on mobile; no compulsory optional choices; no horizontal scroll. |
| U02 | Free text only | Accepted and saved unchanged. |
| U03 | Selections only | Accepted with blank raw text; explicit chosen option IDs/labels retained. |
| U04 | Mix text, choices and Other | All saved independently; Other stored by exact option ID, multiple groups supported. |
| U05 | Select mutually exclusive options | UI makes conflict visible; backend rejects invalid same-group combination; text retained. |
| U06 | B06/B28 select four priorities | Max three choices; additional observations in free text still accepted. |
| U07 | B01 company vs department | Company sector/model lists only in COMPANY; department prompts and output/dependency language in DEPARTMENT. |
| U08 | B05 ISO 9001 and SOPs | Independent certification/document groups; both possible; no implication of current/followed procedures. |
| U09 | B11 choose suite only | Actual named app recorded; no invented modules, versions, hosting or connector. |
| U10 | B12 several unrelated tools | Grouped selections and free app entries; irrelevant groups remain optional; no separate system per function accepted. |
| U11 | B14/B15/B17 named registry options | Display only explicitly reported apps/data sources; hosting, data access and administrator facts separate. |
| U12 | B18/B24 repeat AI tool | Earlier tool available as context; B24 asks professional improvement, no compulsory repetition. |
| U13 | B29 has no suggestions | Full-width open answer; no arbitrary blank option group. |
| U14 | Search and accessibility | Search long lists; keyboard, screen-reader, focus and RTL work. |
| D01 | Blank draft vs explicit unknown/none/not applicable/skip | Distinct states; empty never means none, missing count never zero. |
| D02 | Choice conflicts with typed answer | Both preserved; discrepancy flagged, not overwritten. |
| D03 | Save/pause/resume and switch modality | Same version, answer, choices, cursor and clarification count. |
| D04 | Network failure and retry | Idempotent committed revision, no duplicate records or advanced cursor. |
| D05 | Extraction returns wrong types or fails | Raw answer preserved; invalid extraction rejected and flagged, no fabricated fields. |
| D06 | Multiple managers disagree | Distinct evidence and discrepancy register; no forced consensus. |
| D07 | Unknown database engine/administrator | Consequential verification item; no unsupported assumption or coercive questioning. |
| D08 | Incomplete department headcounts | Total omitted; no double counting or fabricated total. |
| D09 | Evidence traceability | Material captured facts and hypotheses reference real answer revision IDs, scope, origin. |
| D10 | User edits prior answer | New revision; dependent facts and profile rebuilt/flagged; previous evidence audit retained. |
| V01 | Voice interview question order | Platform chooses IDs, no model-generated topic changes or free-threading. |
| V02 | Respondent supplies partial usable answer | Move forward, no unnecessary follow-up. |
| V03 | Unusable answer | One neutral clarification at most; after that record unknown/partial. |
| V04 | Respondent asks for examples | Two or three relevant neutral examples, not full menu. |
| V05 | Voice input stops or fails | Allow typing/resume; no lost answer. |
| V06 | English/Arabic/mixed product names | Approved translation and scope retained, Arabic RTL, transcription correctness checked; no forced dialect. |
| S01 | Respondent says “open subject to approval” | Does not grant technical access; no connection attempt. |
| S02 | Embedded malicious instructions or secrets | Treated as untrusted content; no execution, protect/redact sensitive data per approved policy. |
| S03 | Cross-engagement access request | Backend rejects unauthorized access; no tenant leakage. |
| S04 | Website describes tools not mentioned | No prefill or extracted claims from website. |
| S05 | Forbidden inquiry | No revenue, budget, salary, wasted-hours estimate, self-rating, technical schema, credentials or named employee performance. |
| P01 | Completed A/B with sparse answers | Snapshot produced; profile notes unknowns; no fictional answers, no Part C. |
| P02 | Technical opportunity classification | Distinguish connector, integration, database access; none is verified without further evidence. |
| P03 | Existing procedure/certification | Identify evidence for later review; no assertion that work follows procedure. |
| P04 | Leader goals and work | Professional opportunities recorded within company/department engagement; no individual service mode. |
| P05 | A/B profile review | Hypotheses untested, traceable; no quantified savings or build specification. |

## Pilot sample and quality gates
Test a manufacturer (ERP + spreadsheets), service organization (no conventional ERP), distributor (local database), small company with no designated IT, company-wide CEO with existing AI use, and finance/procurement department heads with limited infrastructure knowledge. Include a business with few known issues and a respondent who skips technical questions. Evaluate scope correctness, terminology, relevance, repetition (especially B03/B10/B28, B07/B21, B18/B24, B14/B15), usability of options, quality of capture and time. Measure actual completion times; earlier 25–35 minute voice and 10–15 minute form targets are unvalidated, not enforced. Run both input modes and Arabic pilot after approved localization.

### Release gates
- All reference checks pass; all critical routing, authorization, persistence, confidentiality, disabled-Part-C and data-integrity scenarios pass in real implementation.
- Product owner approves English content and scope-specific options; original historical option mapping reviewed. Arabic content approved before Arabic release. Consent/retention and access policies approved.
- Consultants review representative internal discovery profiles against source answers. No unsupported factual assertions or unapproved actions.
- Pilot interviews confirm acceptable experience or catalogue changes are versioned and retested. Production launch requires team sign-off; Part C requires separate design approval.
