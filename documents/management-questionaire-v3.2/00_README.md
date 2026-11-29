# Mjadi | Developer handover
**Version 3.2.0 — 25 November 2026 | Implementation baseline for Parts A and B**

## Start here
This package supersedes the v3.1 questionnaire documents for development. It incorporates the subsequently agreed routing change. It is intended to be reviewed and used by the development team to build and test Parts A and B. It is not an authorization to deploy the final production system, nor a complete application or an existing platform integration.

| File | Purpose |
|---|---|
| `01_Questionnaire_Review_v3.2.md` | Business/team review: wording, options, prompts and optional structured entries. |
| `02_Functional_Specification_v3.2.md` | Complete question catalogue, rationale, capture fields, constraints, solution coverage and internal discovery profile. |
| `03_Implementation_Guide.md` | Build sequence, UX, routing, persistence, model boundary and completion contract. |
| `questionnaire.v3.2.json` | Canonical English question content: exact sequence, variants, choices, stable IDs, field controls and visibility. Import this, rather than transcribing the Markdown. |
| `answer.schema.json` | JSON Schema Draft 2020-12 for persisted answers and typed captures by question and variant. |
| `profile.schema.json` | JSON Schema for the internal A/B management discovery profile. |
| `countries.iso3166.json` | Searchable country/territory reference list; optional fields can be left blank. |
| `migration.v3.1-to-v3.2.json` | Question-ID migration reference; old option IDs require review. |
| `04_Acceptance_Test_Plan.md` | QA scenarios, manual and automated checks, release gates. |
| `reference_checks.py` | Executable, illustrative contract checks and fixtures. Not production runtime code. |
| `validation_results.txt` | Actual results from running reference checks against this package. |

## Decisions and boundaries
- Exactly two scopes: COMPANY and DEPARTMENT. A CEO can choose either. Department-level is singular by default; explicitly selected additional departments are supported without introducing another scope.
- A01–A03 only. A03 includes the department name conditionally, then B01 immediately once scope is confirmed and required authority cleared. No A04–A06 screens. B30 (former A05) is located after B04. Preserve all other B IDs; never sort IDs to determine order.
- Thirty Part B items, 33 fixed items total. Both scopes follow the same sequence; wording and relevant answer assistance differ. The multi-department variant is a presentation variant, not a third mode.
- All optional selections, text, prompts and field controls are specified in the JSON. Free text remains unrestricted by the displayed options. No options are mandatory except resolving the scope by an explicit choice or clearly confirmed spoken answer.
- Part C is **disabled**. Stop at `AB_COMPLETE`; reserve the A/B snapshot as a future input. No generation prompt or user-facing follow-up UI is approved here.
- Existing v3.1 wording is preserved for remaining questions; certain option groups were separated, adapted or given explicit codes and UI types. New proposed selection labels, nested field controls, multi-department variants, schema details and engineering behavior require the team's implementation review. The historical option lists were not supplied and no actual legacy database/config was inspected.

## Pre-production dependencies
Review the updated options with the product owner, map old option IDs, agree on actual platform storage, authentication, retention/deletion, consent and authorization rules, translate and review Arabic UI/spoken text, integrate and test speech services, and pilot real respondents. The reference checks validate the supplied configuration and contracts only, not the live product or AI's extraction quality. No production infrastructure or existing source code has been inspected. Do not treat the proposed completion times as measured.

## Recommended implementation order
1. Import and version the JSON; implement A routing and B variants, save/resume and responsive form.
2. Implement raw-answer storage and typed captures, option validation and audit history.
3. Add voice/conversation mode on the same fixed state machine and extract facts from answers, then implement the internal discovery profile and verification queue.
4. Run the supplied tests and real UI/voice/user acceptance tests. Obtain approval before release. Part C will be separately designed.

**Configuration is authoritative for wording, IDs, order, options and display controls.** The functional specification and implementation guide are authoritative for intended behavior. The schemas govern stored contract types; where an ambiguity remains, raise it before coding an irreversible behavior. Do not derive requirements from illustrative examples or historic documents if they conflict with this package.
