# Mjadi — Management Onboarding Questionnaire v3.2

**Developer handover baseline | Parts A and B | Part C disabled pending separate approval**

Two engagement scopes: **Company-wide** and **Department-level**. Part A now contains three common questions only. A03 includes the department name conditionally; once scope and any necessary authority are confirmed, the platform starts B01 directly. The former A05 operating-footprint question is now B30, placed immediately after B04. Former A06 belongs to engagement administration, not the interview. All other B IDs and singular wording are retained. There are 33 fixed questions (3 A + 30 B); A03 can contain a conditional input or spoken sub-turn. No individual engagement mode.

The respondent can speak, type, choose optional answers, or combine them. On desktop, the right-hand side contains the applicable selections and clearly labeled non-selectable thinking prompts; on mobile these appear below the answer. No optional field is mandatory. The scope choice and, if department-level, the actual department boundary must be confirmed before B. Unknown facts are acceptable. The selections are proposed implementation values, not verified copies of the historical build.

## Design purpose and shared implementation conventions

This is the first substantial interaction in Mjadi's paid Stage 1 Diagnosis. It should establish what the organization does, what management wants to achieve, how the business and its technology are organized, where to investigate and what boundaries must be respected. It should also help a leader recognize relevant opportunities to improve the business and their own professional effectiveness, without selling specific AI capabilities or promising results.

The result is a management discovery profile, not a diagnosis or solution design. Employee discovery and task deep dives provide the evidence for task-level effort, risk and feasibility. Stage 1 recommends solution directions and explains problems and evidence; build specifications belong to Stage 2. Mjadi can recommend simplification without technology, better use of existing tools, or leaving an area unchanged. Findings are keyed to roles rather than individual performance. No headcount-reduction recommendations or client payroll estimates.

### Engagement scope

- **COMPANY — Company-wide:** The whole organization, including relevant sites and business functions.
- **DEPARTMENT — Department-level:** A specific department or business function. A CEO may choose this mode; a department head may contribute to a company-wide engagement as an invited respondent with limited knowledge or authority. The wording follows the scope of that person's assigned response, not their job title. The platform can accommodate additional departments when explicitly selected, without presenting that as a separate engagement type.
- There is no standalone individual engagement mode in this version. Leadership productivity is a discovery theme within both scopes, not a third engagement type. It concerns the respondent's work in the organization, not private life.
- Record engagement scope separately from each respondent's role, knowledge and authority. A respondent's observations never expand the authorized scope.

### Questionnaire map

| Block | Focus | Fixed IDs |
|---|---|---|
| Part A | Respondent, organization and scope | A01–A03 (3; department entry conditional in A03) |
| B1 | Business understanding and strategic direction | B01–B04, B30 (5) |
| B2 | Operations, structure and documented practices | B05–B09 (5) |
| B3 | New capabilities and opportunity | B10 (1) |
| B4 | Systems, technology and data infrastructure | B11–B17 (7) |
| B5 | AI adoption and implementation capabilities | B18–B20 (3) |
| B6 | Management effectiveness and executive productivity | B21–B24 (4) |
| B7 | Boundaries, planned changes and expectations | B25–B29 (5) |
| Part C | Reserved; not in this release | Disabled |

There are 33 fixed question IDs in either mode, with a conditional department-name subfield in A03. The number reflects the information needed, not a target to fill. Part C is not counted among fixed questions.

### Design decisions relative to v2

The original source identifies historical option lists to preserve but does not contain their actual values. This revision reuses relevant *proposed* lists from v2, simplifies them and adds new prompts; it cannot claim verbatim preservation of the original build. Reconcile legacy option IDs and values before release. Some earlier mandatory questions have intentionally been merged or moved to later discovery: the actual business description replaces standalone classification questions; document volumes and customer inquiries/response times are no longer universal management questions. Connector, integration and database opportunities remain distinct internally without requiring three separate solution-led questions. No assumptions are made about what any particular company uses.

## Interview and form experience

**Opening wording:** “I'd like to understand how your organization works, what you would like to improve and the systems you rely on. This will help us identify where a closer look could be worthwhile. Answer from what you already know; it's fine to skip a question or say you're not sure. We won't go into the detailed steps of individual tasks today.”

### Same questions, two delivery modes

**Form:** Display the same question ID and scoped wording as the conversation. On desktop, a two-column layout puts an open answer area on the left and optional suggestions or factual selections on the right. On mobile, put the answer first and optional selections below, collapsible where lengthy. Both routes save to one record. The respondent may type, dictate, select or combine them. Use search for long product and country lists. Show a blank text box with neutral placeholder; never prepopulate with assumed answers. Expand secondary app or data fields only for selected/entered items. If an answer has no useful options, show only the answer area. Avoid long mandatory grids.

**Conversation:** The platform determines the next ID from the fixed sequence and scope. The AI speaks the exact scoped question (or its meaning-preserving localization) and records the answer. Do not recite menus. Where helpful, offer two or three neutral examples only on request or when the respondent has no idea what the question means. A usable partial answer is enough; do not pursue optional subfields. At most one clarification per fixed question, only if the answer cannot be interpreted or routing is unresolved. No repetitive acknowledgement, paraphrasing or answer echoing; no dynamic topic switches inside Part B. Provide voice and typing throughout, with pause, resume, edit and skip. English by default; Modern Standard Arabic if the respondent uses Arabic, dialect only if the respondent uses it first.

**Choice semantics:** All options in the question catalogue are proposed form choices or thinking prompts, not compulsory interview scripts. Unless marked single, choices are multi-select. Other (with optional text) is always available for relevant choice lists. “Not sure,” “not applicable” and “skipped” are distinct answer statuses; explicit “none known” is a substantive answered value, never implied by an empty answer. Specific factual selections are recorded as respondent confirmations, not as Mjadi verification. Prompts that the respondent never selects or mentions are not evidence. Preserve text and selections separately; do not overwrite either. If they disagree, flag the conflict and let the respondent correct it or defer it. Options may not be treated as a technology shopping menu.

**No preparation required:** Unknown database engines, subscription plans and app administrators become verification items, not interview failures. No request for credentials, connection strings, database schemas, confidential records, employee names for findings, revenue, AI budget, salaries, readiness scores or estimated hours lost. Documentation is identified here; any later upload or access is separately authorized. Website URL is context only, never a source of pre-filled answers.

### Shared data conventions

- Logical answer summary (the full persisted contract is `answer.schema.json`, which adds revision, variant, input channels, option labels, structured input values, per-option Other text and per-field evidence): `question_id:string`, `questionnaire_version:string`, `respondent_id:string`, `engagement_id:string`, `scope_mode:COMPANY|DEPARTMENT|null`, `scope_ids:string[]`, `status:answered|partial|unknown|not_applicable|skipped`, `raw_answer:string?`, `selected_option_ids:string[]`, `other_text_by_option:object`, `fields:object`, `evidence_refs:string[]`, `clarification_used:boolean`. Nullable fields are unknown unless explicitly established; preserve source answer IDs for every extracted claim.
- Types used below: `text` = string; `text[]` = list of strings; `enum` = stated categorical value; `bool?` = yes/no/unknown; `int?` = approximate or exact count (store `estimate_flag`); `record[]` = typed repeatable object with nullable fields. For options store stable codes, exact displayed labels and verbatim Other; use the IDs defined in the v3.2 JSON. Localized labels must be reviewed before release. Do not derive a count from missing data. Derive organization totals only when the departmental coverage is complete and non-overlapping; otherwise label a partial subtotal.
- `app_record`: `name:text`, `category:text[]`, `version:text?`, `purpose:text?`, `scope_ids:text[]`, `hosting:cloud|on_premises|external_hosting|hybrid|unknown`, `administrator_role_or_provider:text?`, `account_arrangement:personal|company|mixed|unknown`, `plan:text?`, `source_refs:text[]`. Keep distinct deployments separate; do not infer plan, hosting or use from vendor name. A suite does not prove all its apps are used.
- `data_record`: `description:text`, `kind:database|application|file_store|spreadsheet|paper|other|unknown`, `engine_or_service:text?`, `related_app_ids:text[]`, `hosting:cloud|on_premises|external_hosting|hybrid|unknown`, `region:text?`, `access_methods:text[]`, `controller_role_or_provider:text?`, `source_refs:text[]`. Do not require table names, field definitions, schema or credentials.
- `verification_item`: `missing_fact:text`, `source_answer_ids:text[]`, `reason:text`, `best_source_role:text?`, `scope_ids:text[]`, `status:unverified|confirmed|not_required`. No invented facts. Preserve separate perspectives when multiple managers answer; use a discrepancy register rather than merging conflicting claims into a single assertion.
- In the catalogue, **Company-wide** and **Department-level** are the exact COMPANY and DEPARTMENT voice/form question variants; a common wording means both use it. The department-level variant uses singular wording by default, regardless of the respondent’s job title. The form label is a concise section heading above the exact question. **Clarify** is an eligibility condition, not a requirement to use a clarification. **Feeds** references the internal solution-type matrix in Appendix 1; routing questions feed the scope/selection of all relevant solution types.


## Part A — Identification and routing

### A01 — Respondent and responsibilities

**Both scopes:** Could you tell us your name, your position and which parts of the organization you are responsible for?

**Form label:** About you and your responsibilities

**Answer assistance (shared):**
- **Role** (multi, optional): Owner/founder; CEO/managing director; Executive leadership; Department/function head; Other authorized representative.
- **Optional structured entries:** Name; Job title; Areas of responsibility.

**Captured:** `respondent_name:text; job_title:text; responsibility_areas:text[]; role_category:text[]; authority_as_stated:text?`

**Why we ask:** Establishes the viewpoint and enables scope-appropriate questions. Job title alone does not establish permission to authorize system access.

**Feeds:** All — routing.

**Clarification:** Only if the role or area of responsibility cannot be understood.

### A02 — Organization identity and context

**Both scopes:** What is the name of your organization, and where is it based?

**Form label:** Organization details

**Answer assistance (shared):**
- **Optional structured entries:** Organization name; Headquarters country; Website; Business phone or email.

**Captured:** `organization_name:text; headquarters_country_code:text?; headquarters_country_raw:text?; website_url:text?; business_contact:text?`

**Why we ask:** Identifies the engagement and its broad geographic context. The website may support background reading, never answer pre-filling.

**Feeds:** All — context.

**Clarification:** Only if the organization identity is ambiguous; missing website or contact details does not require a clarification.

### A03 — Engagement scope

**Both scopes:** Would you like a company-wide assessment or a department-level assessment focused on a specific department?

**Form label:** What should the assessment cover?

**Conditional department entry:** Which department or business function would you like us to assess? (Only if department-level; enter actual name.) **Not sure / discuss with Mjadi** is a separate pause-and-confirm action, not an engagement scope.

**Answer assistance (shared):**
- **Assessment scope** (single, optional): Company-wide; Department-level.
- **Department suggestions** (multi (department-level only), optional): Management/administration; Operations/service delivery; Production; Sales/business development; Marketing; Procurement; Finance/accounts; HR; IT; Logistics/warehouse; Quality/compliance; Other. A shortcut to populate an editable department name; selection alone must be confirmed.
- **Optional structured entries:** Department name (Actual department name; Parent unit (if relevant); Scope notes (if relevant)); Scope notes.

**Captured:** `scope_mode:COMPANY|DEPARTMENT|null; scope_selection:whole|one_function|several_functions|unknown; scope_status:confirmed|unconfirmed; scope_notes:text?; selected_functions:record[] (name:text, parent_unit:text?, boundary_note:text?)`

**Why we ask:** Determines the scope and exact Part B variant. In DEPARTMENT, the department name establishes the boundary; in COMPANY, no department selection is displayed.

**Feeds:** All — scope gate.

**Clarification:** Only if the selected mode or department name is unclear. A conditional department entry is part of A03, not a clarification or a new question.

**Implementation note:** Two scope modes only. Confirm mode and department boundary (when relevant); never default to COMPANY. If unresolved, save/pause for consultant routing. Check required scope authority in engagement administration, not by a further questionnaire question. On confirmation, go directly to B01. No A04–A06 screens. Department-level wording is singular by default; explicitly confirmed multiple departments use the prewritten DEPARTMENT_MULTI variant, with facts tagged by department.

## Part B1 — Business understanding and strategic direction

### B01 — What the organization does

**Company-wide:** Could you describe what your organization does, who it serves and broadly how it delivers its products or services?

**Department-level:** Could you describe what the department is responsible for, who depends on its work and what it delivers?

**Form label:** Business or departmental operating model

**Company-wide answer assistance:**
- **Industry / sector** (multi, optional): Manufacturing; Trading/distribution; Retail; Professional services; Construction/real estate; Logistics; Hospitality; Healthcare; Education; Finance; Technology; Public/nonprofit; Other.
- **Operating model** (multi, optional): Business-to-business; Consumer; Public sector; Project-based; Recurring services; Production; Distribution; Other.
- **Thinking prompts (not selectable):** What is provided or produced; Markets or recipients served; Principal activities and delivery channels; Broad flow from request to delivery, where relevant.

**Department-level answer assistance:**
- **Thinking prompts (not selectable):** Main outputs; Internal or external recipients; Dependencies on other functions.

**Multiple explicitly selected departments (exceptional):** Could you describe what the selected departments are responsible for, who depends on their work and what they deliver?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `description:text; sector_tags:text[]; operating_model_tags:text[]; outputs:text[]; recipients:text[]; markets_or_channels:text[]; broad_operating_flow:text?`

**Why we ask:** Provides the context for judging whether a suggested improvement actually fits the organization. The department wording works for internal functions without external clients.

**Feeds:** 1, 5, 6, 7, 9, 10, 12.

**Clarification:** Only if the basic purpose or activities cannot be understood.

**Implementation note:** Do not turn the broad operating flow into task steps. Avoid assuming physical products, clients or sales.

### B02 — Why now

**Company-wide:** What has prompted you to undertake this assessment at this particular time?

**Department-level:** What has prompted you to undertake this assessment of the department at this particular time?

**Form label:** Reason for the assessment

**Answer assistance (shared):**
- **Reasons for assessment** (multi, optional): Exploring possibilities; Growth or increasing complexity; Recurring operational concerns; Management visibility; New technology or system change; Changing market or organizational requirements; A specific initiative; Other.

**Multiple explicitly selected departments (exceptional):** What has prompted you to undertake this assessment of the selected departments at this particular time?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `motivation:text; drivers:text[]; urgency_as_stated:text?; triggering_event:text?`

**Why we ask:** Distinguishes an exploratory engagement from a response to a particular business issue, change or deadline and helps prioritize discovery.

**Feeds:** 1, 2, 3, 5, 6, 9, 10, 11, 12.

**Clarification:** Only if the response provides no interpretable motivation; “exploring possibilities” is sufficient.

### B03 — Business direction

**Company-wide:** What are the main objectives you want your organization to achieve over the next 12 to 24 months?

**Department-level:** What are the main objectives for the department over the next 12 to 24 months, and what is expected of it by the wider organization?

**Form label:** Objectives for the next 12–24 months

**Company-wide answer assistance:**
- **Objectives** (multi, optional): Business growth; Better profitability or cost control; Quality or service consistency; Increased capacity; Market expansion; Better governance; Speed and responsiveness; Stronger organizational capabilities; Other.

**Department-level answer assistance:**
- **Objectives** (multi, optional): Service to other functions; Delivery targets; Quality and consistency; Capacity; Risk and control; Efficiency; Strategic contribution; Speed and responsiveness; Stronger capabilities; Other.

**Multiple explicitly selected departments (exceptional):** What are the main objectives for the selected departments over the next 12 to 24 months, and what is expected of them by the wider organization?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `objectives:record[] (description:text, category:text?, target_as_stated:text?, timeframe:text?, priority_as_stated:text?); organizational_expectations:text?`

**Why we ask:** Aligns the investigation with business objectives rather than isolated technical possibilities. Captures what management considers important without promising financial results.

**Feeds:** 1–12 (prioritization).

**Clarification:** Only if no objective or stated exploratory intention can be interpreted.

**Implementation note:** Do not request revenue, budget or forecast amounts. Nonfinancial targets voluntarily provided may be recorded as management aspirations, not validated results.

### B04 — Structure and staffing

**Company-wide:** How is your organization organized into departments or functions, and roughly how many people work in each?

**Department-level:** How is the department organized, and roughly how many people work in its different roles or teams?

**Form label:** Functions, responsibilities and approximate staffing

**Company-wide answer assistance:**
- **Functions to add** (multi, optional): Management/administration; Operations/service delivery; Production; Sales/business development; Marketing; Procurement; Finance/accounts; HR; IT; Logistics/warehouse; Quality/compliance; Other. Populate editable function rows; do not assume unselected functions are absent.
- **Optional structured entries:** Functions / teams and approximate staffing (Function or team; Main responsibility; Approximate headcount; Role groups and counts (Role; Approximate count); Shared or outsourced support; Count is approximate).

**Department-level answer assistance:**
- **Thinking prompts (not selectable):** Named roles or teams; Shared responsibilities; Outsourced support.
- **Optional structured entries:** Functions / teams and approximate staffing (Function or team; Main responsibility; Approximate headcount; Role groups and counts (Role; Approximate count); Shared or outsourced support; Count is approximate).

**Multiple explicitly selected departments (exceptional):** How are the selected departments organized, and roughly how many people work in their different roles or teams?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `functions:record[] (name:text, responsibility:text?, approximate_headcount:int?, role_groups:record[], shared_or_outsourced:text?, estimate_flag:bool?); role_groups contain role_title:text and approximate_count:int?; total_headcount:int? (derived only when coverage is complete)`

**Why we ask:** Determines the scale and shape of employee discovery, including roles with many people doing similar work and roles with unique responsibilities. Also reveals shared responsibilities and dependencies.

**Feeds:** 1, 2, 6, 9, 10, 11, 12.

**Clarification:** Only if the organizational structure is entirely unclear; do not chase exact counts.

**Implementation note:** Do not collect staff salaries or assess named employees. Headcount is for participant planning and understanding work distribution, never for recommending reductions.

### B30 — Locations and operating footprint

**Company-wide:** Does the organization operate from one location or across several locations or countries?

**Department-level:** Where does the department operate, including any other sites it depends on?

**Form label:** Operating locations

**Answer assistance (shared):**
- **Operating footprint** (single, optional): Single site; Multiple sites in one country; Multiple countries; Remote/distributed operations; Combination.
- **Optional structured entries:** Approximate number of sites; Relevant sites (Site name; Country; Relevance).

**Multiple explicitly selected departments (exceptional):** Where do the selected departments operate, including any other sites they depend on?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `footprint:text[]; site_count:int?; sites:record[] (name:text?, country:text?, relevance:text?); operating_model:text?`

**Why we ask:** Reveals where work and systems may be distributed and how discovery participants should be selected.

**Feeds:** All — context; especially 6, 7, 10, 12.

**Clarification:** Only if the footprint cannot be interpreted; precise site count is optional.

## Part B2 — Operations, structure and documented practices

### B05 — Formal procedures and organizational knowledge

**Company-wide:** What written procedures, role descriptions or management system certifications does your organization have in place?

**Department-level:** What written procedures, role descriptions or management system certifications apply to the department?

**Form label:** Documented procedures and certifications

**Answer assistance (shared):**
- **Certifications** (multi, optional): ISO 9001 certification; Other management system certification; No management system certification known; Not sure.
- **Documented practices** (multi, optional): Written SOPs; Departmental procedures; Job descriptions/responsibility documents; Process maps; Work instructions/checklists; Internal policies; Informal/undocumented practices; No formal documentation known; Not sure.
- **Optional structured entries:** Other certification (specify); Optional details for named documents (Document type; Covered functions; Currency [current, partly_outdated, outdated, unknown]; Availability for later review [available, subject_to_permission, not_available, unknown]).

**Multiple explicitly selected departments (exceptional):** What written procedures, role descriptions or management system certifications apply to the selected departments?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `certifications:record[] (standard:text, scope:text?, status_as_stated:text?); documentation:record[] (type:text, covered_functions:text[], currency:current|partly_outdated|outdated|unknown, availability:text?, repository_or_owner_role:text?); undocumented_areas:text[]`

**Why we ask:** Identifies valuable evidence for comparing intended work with actual work, planning interviews and avoiding unnecessary duplication. Documentation may reveal simplifying opportunities or constraints, but does not prove actual compliance.

**Feeds:** 1, 5, 6, 9, 10, 11, 12.

**Clarification:** Only if unclear whether any documented practices or certification are known; do not request documents now.

**Implementation note:** ISO 9001 is one example, not an assumption or requirement. Capture certification and documented practices independently; an organization can have either, both or neither.

### B06 — Priority operational improvements

**Company-wide:** Which parts of your organization would you most like to work better, and why?

**Department-level:** Which aspects of the department’s work would you most like to improve, and why?

**Form label:** Priority areas for improvement

**Answer assistance (shared):**
- **Priority improvements** (multi, max 3, optional): Unnecessary complexity; Slow turnaround; Inconsistent quality; Workload pressures; Information gaps; Repeated work; Coordination; Approvals; Limited system capability; Service or delivery performance; Other. Up to three selected priorities; free text unrestricted.

**Multiple explicitly selected departments (exceptional):** Which aspects of the selected departments’ work would you most like to improve, and why?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `priority_areas:record[] (area:text, perceived_issue:text?, business_effect:text?, priority_rank:int?); other_observations:text[]`

**Why we ask:** Directs discovery toward management’s highest-value concerns while allowing alternative explanations, including non-technology solutions.

**Feeds:** 1, 2, 5, 6, 7, 9, 10, 11, 12.

**Clarification:** Only if the area or intended improvement is unintelligible; “no specific concern” is acceptable.

### B07 — Coordination, approvals and dependencies

**Company-wide:** Where does work tend to wait for a decision, approval or input from another person or department?

**Department-level:** Where does work in the department tend to wait for a decision, approval or input from others?

**Form label:** Handoffs and decision dependencies

**Answer assistance (shared):**
- **Common dependencies** (multi, optional): Approvals/sign-offs; Information from another function; Work queues; External parties; Scheduling or resource availability; Unclear responsibilities; None known; Other.
- **Thinking prompts (not selectable):** Affected functions or roles; Approval responsibility; System, email, message, paper or verbal approval; Usual elapsed approval time, if known (not effort).

**Multiple explicitly selected departments (exceptional):** Where does work in the selected departments tend to wait for a decision, approval or input from others?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `handoffs:record[] (from_role_or_function:text?, to_role_or_function:text?, dependency:text, consequence:text?, approving_role:text?, approval_channel:text?, elapsed_approval_as_stated:text?); recurring_dependency:text?`

**Why we ask:** Identifies organizational interfaces and bottlenecks that may require clearer responsibilities, changed approvals or automation. Helps choose cross-function interview participants.

**Feeds:** 1, 2, 6, 7, 9, 10, 12.

**Clarification:** Only if it is unclear where the dependency sits; do not request an approval sequence.

**Implementation note:** Elapsed turnaround, if volunteered or readily known, is a process observation, not an estimate of staff time lost. No names or personal performance judgments.

### B08 — Work outside main systems

**Company-wide:** Which areas still rely on manual work, spreadsheets or tools outside your main business systems?

**Department-level:** Which areas of work in the department still rely on manual work, spreadsheets or tools outside the main systems?

**Form label:** Manual, spreadsheet and parallel working

**Answer assistance (shared):**
- **Work outside core systems** (multi, optional): Planning/scheduling; Record keeping; Data entry or transfer; Reporting; Document preparation; Reconciliation; Tracking requests or assignments; Sales or service administration; Procurement; Stock; Approvals; Compliance/quality records; Other; None known.

**Multiple explicitly selected departments (exceptional):** Which areas of work in the selected departments still rely on manual work, spreadsheets or tools outside the main systems?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `work_arrangements:record[] (area:text, medium_or_tool:text?, reason_as_stated:text?, existing_system:text?, perceived_effect:text?)`

**Why we ask:** Reveals where technology may be bypassed, missing or used well. Mjadi can investigate whether a workaround should be retained, simplified or replaced.

**Feeds:** 1, 2, 3, 5, 6, 7, 8, 9, 10, 12.

**Clarification:** Only if no area or working arrangement can be understood.

### B09 — Errors, repetition and quality

**Company-wide:** Are there areas where mistakes, duplicated work or repeated corrections are a recurring concern?

**Department-level:** Are there areas in the department where mistakes, duplicated work or repeated corrections are a recurring concern?

**Form label:** Rework and quality concerns

**Answer assistance (shared):**
- **Quality and rework** (multi, optional): Inaccurate records; Duplicate entry; Inconsistent documents; Reconciliation issues; Missed or late actions; Reporting discrepancies; Repeated corrections; Quality/control issues; Handoff or communication problems; Other; No recurring concern known.

**Multiple explicitly selected departments (exceptional):** Are there areas in the selected departments where mistakes, duplicated work or repeated corrections are a recurring concern?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `rework_areas:record[] (area:text, recurring_issue:text, impact_as_stated:text?, affected_functions:text[]); no_known_concern:bool?`

**Why we ask:** Provides a direction for examining quality, process design and evidence of rework without assuming the cause or asking management to quantify it.

**Feeds:** 1, 2, 5, 6, 7, 8, 9, 10, 12.

**Clarification:** Only if a stated concern cannot be located in a broad business area.

## Part B3 — New capabilities and opportunity

### B10 — What the organization could become capable of

**Company-wide:** What would you like your organization to be able to do that it cannot easily do today?

**Department-level:** What would you like the department to be able to do that it cannot easily do today?

**Form label:** Unmet capabilities and opportunities

**Company-wide answer assistance:**
- **Desired capabilities** (multi, optional): Handle more work without equivalent increases in resources; Serve new markets or needs; Respond faster to change; Deliver more consistent work; Use existing information better; Anticipate risks or opportunities; Develop new products/services or internal capabilities; Other; None identified.

**Department-level answer assistance:**
- **Desired capabilities** (multi, optional): Handle more work without equivalent increases in resources; Meet new internal or external needs; Respond faster to change; Deliver more consistent work; Use existing information better; Anticipate risks or opportunities; Develop new departmental capabilities; Other; None identified.

**Multiple explicitly selected departments (exceptional):** What would you like the selected departments to be able to do that they cannot easily do today?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `unmet_capabilities:record[] (desired_capability:text, current_limitation:text?, intended_business_value:text?, associated_objective:text?); opportunities:text[]`

**Why we ask:** Looks beyond inefficiency at growth, capacity and strategic capability. Distinguishes an aspiration from the operational obstacles identified earlier; motivates investigation even in a well-performing business.

**Feeds:** 2, 3, 5, 6, 7, 8, 9, 10, 11.

**Clarification:** Only if the intended capability is ambiguous; do not prompt the respondent to invent a need.

**Implementation note:** Suggestions describe desired outcomes, not a menu of AI services. No savings or profitability promise is made.

## Part B4 — Systems, technology and data infrastructure

### B11 — Core operating systems

**Company-wide:** What are the main software systems you rely on to run your business operations?

**Department-level:** What are the main software systems the department relies on to carry out its work?

**Form label:** ERP and core operational systems

**Answer assistance (shared):**
- **ERP / core operating software** (multi, optional): SAP; Oracle ERP; NetSuite; Microsoft Dynamics 365; Microsoft Dynamics 365 Business Central; Microsoft Dynamics NAV; Odoo; Sage; Industry-specific system; Custom-built system; Other; No dedicated core system; Not sure. Choose exact products where known. Product family is not an exact version or deployment.
- **Optional structured entries:** Additional or selected application details (Exact system / app name; Broad purpose; Version, if known).

**Multiple explicitly selected departments (exceptional):** What are the main software systems the selected departments rely on to carry out their work?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `apps:app_record[]; core_system_absence:bool?; core_operating_areas:text[]`

**Why we ask:** Identifies the main operating environment and avoids recommending changes that do not fit the company’s actual systems.

**Feeds:** 2, 3, 4, 5, 6, 7, 8, 9, 12.

**Clarification:** Only if a stated system cannot be identified at all; if exact name or version is unknown, keep the description.

### B12 — Other business applications

**Company-wide:** What other software do you use for particular business functions, alongside your main operating systems?

**Department-level:** What additional software does the department use, including systems shared with the wider organization?

**Form label:** Business applications by function

**Answer assistance (shared):**
- **Finance** (multi, optional): QuickBooks; Xero; Tally; Zoho Books; Sage; ERP finance module; Other; No separate system. Expand only relevant functions.
- **CRM** (multi, optional): Salesforce; HubSpot; Zoho CRM; Dynamics 365 Sales; Pipedrive; ERP CRM module; Other; No separate system. Expand only relevant functions.
- **HR / payroll** (multi, optional): Workday; SAP SuccessFactors; Zoho People; Bayzat; ERP HR module; Other; No separate system. Expand only relevant functions.
- **Optional structured entries:** Procurement; Inventory / warehouse; Production; Projects / service delivery; Industry-specific tools; Custom applications; Additional or selected application details (Exact system / app name; Broad purpose; Version, if known).

**Multiple explicitly selected departments (exceptional):** What additional software do the selected departments use, including systems shared with the wider organization?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `apps:app_record[]; function_system_coverage:record[] (function:text, app_ids:text[], separate_system:bool?)`

**Why we ask:** Surfaces functional tools and existing capabilities that can be reused or connected, including tools that do not fit generic ERP categories.

**Feeds:** 2, 3, 4, 5, 6, 7, 8, 9, 12.

**Clarification:** Only if a reported functional tool or purpose is unintelligible; do not inventory all modules.

### B13 — Everyday work and information tools

**Company-wide:** What tools do people use for everyday communication, documents, files and coordinating their work?

**Department-level:** What tools do people in the department use for communication, documents, files and coordinating their work?

**Form label:** Communication, collaboration and office tools

**Answer assistance (shared):**
- **Everyday tools** (multi, optional): Microsoft 365; Outlook; Exchange; Google Workspace; Gmail; Microsoft Teams; Slack; WhatsApp; WhatsApp Business; Zoom; Google Meet; Excel; Google Sheets; SharePoint; OneDrive; Google Drive; Dropbox; Box; Shared network folders; Calendar tools; Notion; Asana; Trello; Monday.com; Other. Search; suite selection alone does not imply use of constituent apps.
- **Optional structured entries:** Additional or selected application details (Exact system / app name; Broad purpose; Version, if known).

**Multiple explicitly selected departments (exceptional):** What tools do people in the selected departments use for communication, documents, files and coordinating their work?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `apps:app_record[]; usage_context:record[] (app_id:text, function_or_role:text?, purpose:text?); official_or_unofficial_as_stated:text?`

**Why we ask:** Identifies everyday working environments and potential low-cost improvements, including ready-made connections and better use of existing software. It does not assume any connector is available.

**Feeds:** 1, 2, 3, 4, 5, 6, 7, 9, 10, 11.

**Clarification:** Only if no tools or working environment can be interpreted; generic descriptions are acceptable.

### B14 — Hosting of business systems

**Company-wide:** Are your main business systems hosted in the cloud, on your own servers, or through a combination of arrangements?

**Department-level:** Where are the main systems the department uses hosted, as far as you know?

**Form label:** System hosting and deployment

**Answer assistance (shared):**
- **Thinking prompts (not selectable):** Cloud / SaaS; Company-hosted / on-premises; Externally managed or hosted; Hybrid; Not sure.
- **Optional structured entries:** Hosting by named system (Previously named system or enter another; Hosting [cloud, on_premises, external_hosting, hybrid, unknown]; Hosting provider; Location / region).

**Multiple explicitly selected departments (exceptional):** Where are the main systems the selected departments use hosted, as far as you know?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `hosting_updates:record[] (app_id:text?, app_name:text?, hosting:enum, provider:text?, region:text?, source_refs:text[]); general_hosting_description:text?`

**Why we ask:** Changes the feasible investigation approach, likely access requirements and support arrangements. Hosting must be verified rather than inferred from product name.

**Feeds:** 4, 5, 6, 7, 8, 9, 12.

**Clarification:** Only if a statement about where a named system is hosted is unusable; “not sure” is sufficient.

**Implementation note:** Display a lightweight list drawn only from B11–B13 answers, not website data or vendor defaults. This question is about the software deployment; the next is about where underlying information resides.

### B15 — Data infrastructure and access

**Company-wide:** Where is your important business data stored, and how do people normally access it?

**Department-level:** Where is the information the department relies on stored, and how does the team normally access it?

**Form label:** Data sources, databases and current access

**Answer assistance (shared):**
- **Data sources** (multi, optional): Business applications; Company databases; Shared network drives; Cloud storage; Spreadsheets; Local computers; Email/messages; Paper records; Third-party portals; Other.
- **Ways information is accessed** (multi, optional): Application screens; Dashboards/reports; Exports; Shared files; Direct queries; Request from another role; Other.
- **Optional structured entries:** Optional data-source details (Source; Kind [database, application, file_store, spreadsheet, paper, other, unknown]; Database engine/service, if known [SQL Server, PostgreSQL, MySQL, MariaDB, Oracle Database, Other, Unknown]; Hosting [on_premises, cloud, external_hosting, hybrid, unknown]; Access methods; Related named apps; Location / region).

**Multiple explicitly selected departments (exceptional):** Where is the information the selected departments rely on stored, and how do the teams normally access it?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `data_sources:data_record[]; general_access_arrangements:text[]; database_engine_known:bool?; data_ownership_notes:text?`

**Why we ask:** Identifies the data landscape and separates direct database-query opportunities from app connectivity or file-based approaches. Determines what must be verified before proposing a technical direction.

**Feeds:** 2, 3, 4, 5, 6, 7, 8, 9, 12.

**Clarification:** Only if the broad storage or access arrangement cannot be understood; do not ask for technical internals.

**Implementation note:** Capture the existence and general structure of data sources, not schemas or table/field mappings. Storage location, app hosting and access rights are independent facts.

### B16 — Systems and information exchange

**Company-wide:** Are there systems that do not share information you need them to share, or that require a workaround to do so?

**Department-level:** Are there systems the department uses that do not share the information it needs, or that require a workaround?

**Form label:** System-to-system information gaps

**Answer assistance (shared):**
- **If applicable** (multi, optional): No gap known.
- **Optional structured entries:** System pairs with information gaps (System A; System B, if known; Current information exchange [no_connection, partial_exchange, manual_copying, export_import, shared_spreadsheet, other, unknown]; Broad information needed; Effect on work).

**Multiple explicitly selected departments (exceptional):** Are there systems the selected departments use that do not share the information they need, or that require a workaround?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `system_pairs:record[] (system_a:text, system_b:text?, relationship:text?, information_need:text?, business_effect:text?, direction_as_stated:text?); no_gap_known:bool?`

**Why we ask:** Identifies genuine cross-system information needs instead of proposing integrations simply because two products exist. Supports comparison with native connections, simpler working methods or custom development.

**Feeds:** 1, 4, 5, 6, 7, 8, 9, 10.

**Clarification:** Only if an asserted gap cannot be related to any system or information need; a partly known pair is useful.

**Implementation note:** No interface specifications, mappings, triggers or integration design here.

### B17 — IT support, system administration and access control

**Company-wide:** Who looks after your technology and business systems, and who controls access to them and their data?

**Department-level:** Who supports the systems the department uses, and who is responsible for approving access to those systems and their data?

**Form label:** IT, system ownership and permission responsibility

**Answer assistance (shared):**
- **Support arrangements** (multi, optional): Internal IT employee; IT team; Internal developers; Business staff who configure tools; External provider; Software vendor; Shared arrangement; No designated support; Not sure.
- **Optional structured entries:** Administrators of named apps (System; Administrator role or provider); Data controllers (Data source; Responsible role or provider); Access approval decision owners.

**Multiple explicitly selected departments (exceptional):** Who supports the systems the selected departments use, and who is responsible for approving access to those systems and their data?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `support_arrangement:text[]; support_roles_or_providers:text[]; app_admin_updates:record[] (app_id:text?, role_or_provider:text?); data_controller_updates:record[] (data_id:text?, role_or_provider:text?); access_approval_roles:text[]; change_delivery_responsibility:text?`

**Why we ask:** Identifies who can verify systems, configure improvements and decide whether future access is permitted. Reveals practical implementation and support constraints.

**Feeds:** 3, 4, 5, 6, 7, 8, 9, 11, 12.

**Clarification:** Only if no support arrangement or responsible role can be understood; “unknown” becomes a verification item.

## Part B5 — AI adoption and implementation capabilities

### B18 — AI tools actually used

**Company-wide:** What AI tools, if any, are currently being used in the organization, whether formally provided or adopted independently by staff?

**Department-level:** What AI tools, if any, are currently used in the department, whether formally provided or adopted independently by staff?

**Form label:** Current AI use

**Answer assistance (shared):**
- **AI tools used** (multi, optional): ChatGPT; Claude; Microsoft Copilot; Google Gemini; Perplexity; AI features within business software; Specialist AI tools; Custom/internal AI tools; Other; No known use.
- **Optional structured entries:** Optional details for named AI tools (AI tool; Role or function; Broad use; Account arrangement [personal, company, mixed, unknown]; Official status [approved, independent, unknown]; Plan class [free, individual_paid, team_or_business, enterprise, bundled, unknown]).

**Multiple explicitly selected departments (exceptional):** What AI tools, if any, are currently used in the selected departments, whether formally provided or adopted independently by staff?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `ai_apps:app_record[]; ai_use:record[] (app_id:text, roles_or_functions:text[], purpose:text?, arrangement:text?, official_status:approved|independent|unknown, plan_class:text?); no_known_ai_use:bool?`

**Why we ask:** Reveals existing adoption and opportunities to improve what is already used. Plan and permission information may help identify ready-made capabilities; exact compatibility is later verified.

**Feeds:** 2, 3, 4, 5, 6, 9, 11, 12.

**Clarification:** Only if current use is unclear; “not aware of any” is useful.

### B19 — Previous attempts and experience

**Company-wide:** What improvements involving new systems, automation or AI have you tried before, and what became of them?

**Department-level:** What improvements involving new systems, automation or AI have been tried in the department, and what became of them?

**Form label:** Previous initiatives and their outcomes

**Answer assistance (shared):**
- **Previous initiatives** (multi, optional): System introduced; Automation developed; AI trial; External tool purchased; Internal change initiative; Other; No previous initiative.
- **Optional structured entries:** Optional initiative details (Initiative; Outcome/status [still_in_use, partly_used, abandoned, bought_not_deployed, replaced, trial_ended, ongoing, unknown]; Broad lesson; Broad obstacle).

**Multiple explicitly selected departments (exceptional):** What improvements involving new systems, automation or AI have been tried in the selected departments, and what became of them?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `initiatives:record[] (description:text, type:text?, status:text?, scope:text?, outcome_or_lesson:text?, broad_obstacle:text?); previous_initiatives_known:bool?`

**Why we ask:** Past behavior is more informative than a readiness score. Helps avoid repeating failed approaches and identify working practices or capabilities that can support delivery.

**Feeds:** 1, 3, 4, 5, 6, 7, 9, 10, 11, 12.

**Clarification:** Only if the initiative or its outcome cannot be understood; no investigation into resistance or named individuals.

### B20 — Skills and practical initiative

**Company-wide:** Where have people developed useful ways of working with technology, and where would additional skills make a difference?

**Department-level:** Where have people in the department developed useful ways of working with technology, and where would additional skills make a difference?

**Form label:** Technology skills and practical initiative

**Answer assistance (shared):**
- **Thinking prompts (not selectable):** Information analysis; Spreadsheets; Digital working; Use of existing systems; Responsible AI use; Reporting; Configuring tools; Sharing knowledge.
- **Optional structured entries:** Optional role-specific learning needs (Role or function; Capability; Why it matters).

**Multiple explicitly selected departments (exceptional):** Where have people in the selected departments developed useful ways of working with technology, and where would additional skills make a difference?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `capability_examples:record[] (role_or_function:text?, practice:text); learning_needs:record[] (role_or_function:text?, capability:text, reason:text?); internal_support_examples:text[]`

**Why we ask:** Identifies existing practices worth extending and situations where training or a simpler method may be preferable to building something new.

**Feeds:** 1, 2, 3, 5, 6, 9, 11, 12.

**Clarification:** Only if an example or skill need is not interpretable. Do not ask the respondent to rate their team.

## Part B6 — Management effectiveness and executive productivity

**Transition:** I’d also like to understand your own working responsibilities as a leader, so we can consider improvements that might help you directly as well as the wider organization. This block is optional and concerns professional responsibilities only.

### B21 — Management workload and attention

**Company-wide:** What regularly occupies your attention as a leader that you would ideally like to handle more easily or with less involvement?

**Department-level:** In overseeing the department, what regularly occupies your attention that you would ideally like to handle more easily or with less involvement?

**Form label:** Your management workload

**Answer assistance (shared):**
- **Management responsibilities** (multi, optional): Keeping track of commitments; Following up on work; Reviewing correspondence or documents; Preparing for meetings; Routine approvals; Checking progress; Coordinating teams; Recurring reports or administration; Prioritizing requests; Other; None identified.

**Multiple explicitly selected departments (exceptional):** In overseeing the selected departments, what regularly occupies your attention that you would ideally like to handle more easily or with less involvement?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `leadership_responsibilities:record[] (activity:text, desired_change:text?, involved_roles_or_functions:text[], current_support:text?); desired_attention_shift:text?`

**Why we ask:** Finds leader-level practical improvements, delegation and management dependencies. A leader may value released attention and better focus even before wider operational changes.

**Feeds:** 1, 2, 3, 4, 5, 6, 9, 10.

**Clarification:** Only if the responsibility is too vague to identify; no time estimates or step-by-step routine.

### B22 — Management information and visibility

**Company-wide:** Which information or reports do you rely on, and what would you like to be available without having to ask someone or search for it?

**Department-level:** Which information or reports do you rely on to manage the department, and what would you like to be available without having to ask someone or search for it?

**Form label:** Management reports and information access

**Company-wide answer assistance:**
- **Thinking prompts (not selectable):** Business performance; Operational exceptions; Outstanding commitments; Progress against objectives; Financial or commercial information where relevant; Information across functions.
- **Optional structured entries:** Reports or information needs (Information/report; Current availability [received, requested, not_received, directly_available, unknown]; Source; Preferred cadence [daily, weekly, monthly, event_based, on_demand]; Purpose).

**Department-level answer assistance:**
- **Thinking prompts (not selectable):** Department performance; Operational exceptions; Outstanding commitments; Progress against objectives; Information from other functions; Resource or delivery information.
- **Optional structured entries:** Reports or information needs (Information/report; Current availability [received, requested, not_received, directly_available, unknown]; Source; Preferred cadence [daily, weekly, monthly, event_based, on_demand]; Purpose).

**Multiple explicitly selected departments (exceptional):** Which information or reports do you rely on to manage the selected departments, and what would you like to be available without having to ask someone or search for it?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `information_needs:record[] (description:text, current_availability:received|requested|not_received|directly_available|unknown, audience_role:text?, current_source:text?, desired_cadence:text?, business_purpose:text?); existing_reports:text[]`

**Why we ask:** Provides direct signals for improved information access, recurring reporting and management visibility; distinguishes an unavailable report from a report that exists but is inconvenient to obtain.

**Feeds:** 2, 3, 4, 5, 6, 7, 8, 9, 10.

**Clarification:** Only if the information needed cannot be identified; “existing reports are sufficient” is valid.

**Implementation note:** Keep report names and broad needs; no report layouts, metrics definitions or data mappings at this stage.

### B23 — Better decisions and earlier awareness

**Company-wide:** Which decisions would benefit most from better analysis, more timely information or earlier awareness of emerging issues?

**Department-level:** Which decisions about the department would benefit most from better analysis, more timely information or earlier awareness of emerging issues?

**Form label:** Decisions and early warning

**Company-wide answer assistance:**
- **Decisions and early awareness** (multi, optional): Comparing alternatives; Resource or capacity planning; Investment or commercial decisions; Anticipating risk; Identifying trends or opportunities; Resolving exceptions; Prioritizing actions; Checking progress; Other; None identified.

**Department-level answer assistance:**
- **Decisions and early awareness** (multi, optional): Comparing alternatives; Resource or capacity planning; Department priorities or trade-offs; Anticipating risk; Identifying trends or opportunities; Resolving exceptions; Prioritizing actions; Checking progress; Other; None identified.

**Multiple explicitly selected departments (exceptional):** Which decisions about the selected departments would benefit most from better analysis, more timely information or earlier awareness of emerging issues?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `decision_needs:record[] (decision_or_issue:text, missing_or_delayed_evidence:text?, desired_improvement:text?, frequency_as_stated:text?); early_warning_needs:text[]`

**Why we ask:** Distinguishes information delivery from decision support, and identifies where analytical intelligence or proactive monitoring may be worth investigating.

**Feeds:** 2, 3, 4, 5, 8, 9, 12.

**Clarification:** Only if an intended decision or issue cannot be understood; do not ask for decision rules, thresholds or private details.

### B24 — Personal working methods and AI

**Company-wide:** How do you use digital or AI tools in your own work today, and what would you like them to help you do better?

**Department-level:** How do you use digital or AI tools in your own work overseeing the department, and what would you like them to help you do better?

**Form label:** Your own professional use of technology and AI

**Answer assistance (shared):**
- **Desired improvements** (multi, optional): Finding information; Interpreting reports/data; Communicating clearly; Preparing for meetings; Organizing work and commitments; Research; Managing recurring responsibilities; Connecting information across functions; Other; Nothing further desired.
- **Thinking prompts (not selectable):** Not using AI currently is a valid answer. Do not repeat tools already described; add only if useful..
- **Optional structured entries:** Tools you use personally in your work (Select earlier tool or enter another; Professional use).

**Multiple explicitly selected departments (exceptional):** How do you use digital or AI tools in your own work overseeing the selected departments, and what would you like them to help you do better?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `leader_tools:app_record[]; leader_use_cases:record[] (tool_or_method:text?, professional_activity:text?, current_use:text?, desired_outcome:text?); leader_account_arrangement:text?; desired_working_method:text?`

**Why we ask:** Identifies practical professional benefits and opportunities to improve the respondent’s existing working methods. Connects executive needs to the systems and policy landscape without promising that any app can be connected.

**Feeds:** 2, 3, 4, 5, 8, 9, 11, 12.

**Clarification:** Only if the desired outcome or current use is entirely unclear; no request for access to personal accounts.

**Implementation note:** If the respondent already provided personal AI use in B18, retain it and invite additional goals; do not ask them to repeat tool names. This is not a separate individual engagement or a menu of Mjadi services.

## Part B7 — Boundaries, planned changes and expectations

### B25 — Data, security and regulatory boundaries

**Company-wide:** Are there restrictions or approvals we should respect when examining your systems and using business information, including with new technology or AI?

**Department-level:** Are there restrictions or approvals we should respect when examining the department’s systems and information, including with new technology or AI?

**Form label:** Information protection, permissions and compliance

**Answer assistance (shared):**
- **Applicable boundaries** (multi, optional): Privacy or personal data; Client/contract confidentiality; Regulated industry requirements; Financial or audit obligations; Data residency/cross-border limits; Quality/certification requirements; Internal IT/security policies; Human review/sign-off; Restricted external services; Approval needed before access; Other; No specific restrictions known; Not sure.
- **Stance on exploring controlled data access** (single, optional): Open subject to approval; Restricted; Not open; Decision belongs elsewhere; Unknown. Not consent to access or connect anything.

**Multiple explicitly selected departments (exceptional):** Are there restrictions or approvals we should respect when examining the selected departments’ systems and information, including with new technology or AI?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `constraints:record[] (type:text, description:text?, affected_scope:text?, applicable_system_or_data:text?, approval_role:text?); exploration_stance:open_subject_to_approval|restricted|not_open|other_authority|unknown; known_ai_policy:text?`

**Why we ask:** Establishes where investigation or solution options must be constrained, verified or referred for approval. Helps distinguish feasible exploration from prohibited use.

**Feeds:** 3, 4, 5, 6, 7, 8, 9, 11, 12.

**Clarification:** Only if a specific restriction cannot be interpreted; unknown is recorded and referred to the relevant authority.

**Implementation note:** No consent to connect an app or database is inferred from willingness to explore. No legal conclusions or security self-ratings. Specific technical access authorization belongs to a separate controlled step.

### B26 — Planned changes and timing

**Company-wide:** What significant changes are already planned or underway that we should take into account?

**Department-level:** What significant changes affecting the department are already planned or underway that we should take into account?

**Form label:** Upcoming business and technology changes

**Company-wide answer assistance:**
- **Planned changes** (multi, optional): New or replacement systems; Expansion/new locations; Restructuring; Changes to products/services or markets; Regulatory or policy changes; Infrastructure migration; Other; None known.
- **Optional structured entries:** Optional change details (Change; Status [exploring, selected_or_approved, underway, unknown]; Expected date or timing; Dependency); Desired improvement timing [as_soon_as_practical, within_3_months, within_6_months, within_12_months, after_dependency, no_fixed_date].

**Department-level answer assistance:**
- **Planned changes** (multi, optional): New or replacement systems; Changes to locations or capacity; Restructuring; Changes to responsibilities or service needs; Regulatory or policy changes; Infrastructure migration; Other; None known.
- **Optional structured entries:** Optional change details (Change; Status [exploring, selected_or_approved, underway, unknown]; Expected date or timing; Dependency); Desired improvement timing [as_soon_as_practical, within_3_months, within_6_months, within_12_months, after_dependency, no_fixed_date].

**Multiple explicitly selected departments (exceptional):** What significant changes affecting the selected departments are already planned or underway that we should take into account?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `planned_changes:record[] (description:text, type:text?, status:text?, expected_timing:text?, affected_scope:text?, dependency:text?); engagement_timing_as_stated:text?`

**Why we ask:** Prevents investigation and recommendations from ignoring decisions already taken or investments about to be superseded. Helps sequence practical wins versus longer-term changes.

**Feeds:** 1–12 (sequencing and avoidance).

**Clarification:** Only if a material named change is too unclear to identify; do not chase precise dates.

### B27 — What should remain unchanged

**Company-wide:** Is there anything you would deliberately leave as it is or keep outside this assessment, and why?

**Department-level:** Is there anything within the department that you would deliberately leave as it is or keep outside this assessment, and why?

**Form label:** Areas to protect or leave unchanged

**Answer assistance (shared):**
- **Areas to protect** (multi, optional): Existing arrangements that work well; Sensitive or regulated activities; Contractual commitments; Decisions requiring human judgment; Systems being replaced; Areas outside the agreed scope; Other; Nothing specific.
- **Optional structured entries:** Optional boundary details (Area; Reason; Boundary [exclude_from_investigation, examine_no_change, retain_human_control, revisit_only_with_approval]).

**Multiple explicitly selected departments (exceptional):** Is there anything within the selected departments that you would deliberately leave as it is or keep outside this assessment, and why?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `boundaries:record[] (area:text, reason:text?, boundary_type:text?, approving_role:text?); retained_practices:text[]`

**Why we ask:** Recognizes that good transformation includes retaining effective practices and protecting human judgment. Differentiates a hard scope exclusion from an area that can be investigated but not changed.

**Feeds:** 1, 6, 9, 10, 12.

**Clarification:** Only if an exclusion is ambiguous in a way that affects scope; do not ask the respondent to defend it.

### B28 — Success of the engagement

**Company-wide:** What would make you look back on this engagement and consider it genuinely worthwhile?

**Department-level:** What would make you look back on this engagement and consider it genuinely worthwhile for the department?

**Form label:** What would success look like?

**Answer assistance (shared):**
- **Success criteria** (multi, max 3, optional): Useful, actionable findings; More capacity for valuable work; Better service or quality; Clearer information and control; Fewer errors or delays; Better decision-making; Effective use of systems and AI; Stronger skills; Support for growth; Practical improvements to management work; Other. Optional top three; additional free text welcome.

**Multiple explicitly selected departments (exceptional):** What would make you look back on this engagement and consider it genuinely worthwhile for the selected departments?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `success_criteria:record[] (description:text, category:text?, priority_as_stated:int?, evidence_of_success_as_stated:text?); desired_timing:text?`

**Why we ask:** Provides a standard for relevance and eventual evaluation of the engagement. Distinguishes long-term strategic goals from what would make Mjadi’s diagnosis and later work valuable.

**Feeds:** 1–12 (evaluation and prioritization).

**Clarification:** Only if the answer is not interpretable as an expectation; avoid forcing a numerical target.

**Implementation note:** Aspirations are not forecast benefits. Never claim that Mjadi has already established savings, profitability or feasibility.

### B29 — Anything else

**Company-wide:** Is there anything else you think we should understand before we begin the next stage of examining your organization?

**Department-level:** Is there anything else you think we should understand before we begin the next stage of examining the department?

**Form label:** Anything else you would like to add

**Answer assistance (shared):**
No preset selections; free text or voice only.

**Multiple explicitly selected departments (exceptional):** Is there anything else you think we should understand before we begin the next stage of examining the selected departments?
Uses department-level answer assistance; tag facts by the department.

**Captured:** `additional_context:text?; referred_topics:text[]; verification_items:record[]`

**Why we ask:** Gives the respondent control over the closing and captures relevant context the fixed questions did not anticipate.

**Feeds:** 1–12 (as relevant).

**Clarification:** No. Record and continue.


## Part C — Out of scope for this release

Do not generate, show, queue or call a model for Part C. Persist a versioned A/B snapshot and mark AB_COMPLETE. Future design and approval will be separate.

## Internal output after onboarding

The system should produce a management discovery profile with traceable claims, not just a summary or a generic list of AI opportunities.

| Profile component | Sources | Use in next stage |
|---|---|---|
| Scope and authority | A01–A03, B30, engagement administration | Set permitted boundaries, sponsor, relevant sites and management perspectives. |
| Business context and objectives | B01–B04, B30, B10, B28 | Understand operating model, staffing structure, intended outcomes and desired capabilities. |
| Operating concerns and dependencies | B05–B09 | Select role groups and functions for broad discovery; identify available procedures and handoff dependencies. |
| Technology landscape | B11–B17 | Maintain actual app and data registry, hosting, system ownership, access methods and existing exchange gaps. |
| Adoption and implementation experience | B18–B20 | Identify actual use, past outcomes, delivery support and training needs without maturity scores. |
| Leadership opportunity profile | B21–B24 | Identify professional needs tied to the respondent’s role: attention, visibility, decisions and current working methods. |
| Constraints and timing | B25–B28 | Protect restricted information, preserve successful arrangements and avoid investing in systems about to be replaced. |
| Open matters | B29; Part C answers only in a future approved release | Record relevant remaining questions and their best evidence source. |

Maintain a separate **opportunity hypothesis register**: `hypothesis_id`, `scope_ids`, `role_or_function`, `observed_need_or_goal`, `source_answer_ids`, `possible_solution_directions[]`, `expected_value_dimensions[]`, `unknowns[]`, `required_verifications[]`, `suggested_evidence_sources[]`, `status:untested|needs_evidence|not_to_investigate`. No confirmed benefits, estimated hours, deployment design or guaranteed feasibility at this point. Record alternatives, including simplification and no change. Mark which facts are respondent-reported, verified later, or inferred as a hypothesis. A hypothesis is not a finding.

Use four complementary value lenses: operational performance (including quality and capacity), commercial/strategic capability, information and decision intelligence, and leadership effectiveness. These are analytical lenses, not a new client-facing capability menu. Do not force every opportunity into all four.

The next-stage discovery plan specifies relevant role groups, broad areas to investigate, available procedure documents, cross-function dependencies, technical facts to verify, and exclusions. Employee discovery establishes actual tasks, frequency, effort, exceptions and evidence; selected tasks are examined further. Keep technical feasibility checks and the later solution design separate. Obtain explicit permission for document/system access at the appropriate point. Do not infer authority from a completed questionnaire.

## Appendix 1. Internal coverage of solution directions

Coverage means there are enough signals to choose what to investigate, not that a solution is technically feasible or recommended. The respondent never sees this as a catalogue to choose from.

| No. | Solution direction | Main signals in v3 | Further evidence required |
|---|---|---|---|
| 1 | Eliminate or simplify unnecessary work | B05–B09, B19, B21, B27 | Actual process, purpose, obligations and downstream effects |
| 2 | Immediate practical wins | B08, B10, B13, B20–B24 | Specific recurring work or report, desired outcome, access and effort |
| 3 | Better use of existing/affordable AI tools | B13, B18–B20, B24–B25 | Actual tool capabilities, licensing, policy and fit |
| 4 | Ready-made AI-to-app connector | B11–B15, B17–B18, B22, B24–B25 | Verified native connector, exact service/deployment and plan, administrator authorization, scopes and data policy |
| 5 | Select/configure a commercial tool | B01, B06, B08–B14, B17–B20, B25–B26 | Need, current capabilities, compatibility, suitability and constraints |
| 6 | Workflow automation | B05–B09, B11–B17, B21–B22, B25 | Task steps, rules, exceptions, controls and technical feasibility in later stages |
| 7 | Built system integration | B11–B17, B22, B25–B26 | Confirm named system pair, exchange gap, interfaces, native alternatives, authorization and feasibility |
| 8 | Direct company database query/access | B14–B15, B17, B22–B25 | Verify database engine, deployment, access control, approved read-only/controlled access and data suitability |
| 9 | Supervised AI agents for repeatable work | B06–B10, B11–B18, B21–B25, B27 | Repeatable tasks, supervision, permitted actions, evaluation and risk |
| 10 | Better human/departmental handoffs | B04–B09, B16, B21–B22 | Actual dependencies, roles, queues and decision responsibility |
| 11 | Capability building | B18–B20, B24–B25 | Role-specific skill needs, tool access and appropriate training |
| 12 | Leave areas alone | B05, B08, B19, B25–B28 | Confirm scope, reasons, existing performance and any changes requiring approval |

**Three distinct technical paths:** Ready-made AI-to-app connectivity is a configuration/authorization opportunity where a suitable connector actually exists; custom system integration is a development opportunity if a genuine exchange gap cannot be met by an existing capability; direct database access is a data-access opportunity with its own security and governance requirements. A company may need one, several or none. The fact that apps are cloud-hosted or a database exists proves neither permission nor technical compatibility. Avoid declaring a connector "no build work" before checking actual deployment, plan, capability and permissions. These are internal feasibility checks, not separate compulsory questionnaire topics.

## Appendix 2. Reconciliation with the original 41-question inventory

The following is a design trace rather than a claim that all historical questions or lists have been reproduced. Later discussion takes precedence where it intentionally changes the original brief. Proposed lists are not historical verbatim values.

| Original | Theme | v3 disposition |
|---|---|---|
| 1 | Industry | B01 optional classification; integrated with actual business description. |
| 2 | Employee count band | B04 approximate headcount by function/role group; total derived only if complete. |
| 3 | HQ country | A02 field; no standalone interview turn. |
| 4 | Business model | B01 optional classifications and narrative. |
| 5 | Annual revenue | Excluded. |
| 6 | Departments present | A03 scope selection and B04 actual organization structure. |
| 7 | Centralization/approvals | B07 observed dependencies and approving roles; B21 leadership involvement. |
| 8 | Locations | B30 (moved from A05). |
| 9 | Manual work concern | B06 priority improvements, without assuming manual work is the cause. |
| 10 | ERP | B11, B14, B17. |
| 11 | CRM | B12 grouped option and registry; hosting and ownership in B14/B17. |
| 12 | Accounting software | B12 grouped option and registry; hosting and ownership in B14/B17. |
| 13 | HR/payroll system | B12 grouped option and registry; hosting and ownership in B14/B17. No payroll amounts. |
| 14 | Communication tools | B13, B14, B17. |
| 15 | Technology maturity rating | Excluded; B17–B20 capture observable circumstances instead. |
| 16 | Manual/spreadsheet work | B08. |
| 17 | Repetitive-task frequency | Deferred to employee discovery. |
| 18 | Approvals | B07. |
| 19 | Report frequency | B22: existing reports, requested information, desired cadence if known. |
| 20 | Where data stored | B15. |
| 21 | Document types handled | Deferred from universal management questions; collect only where relevant in employee discovery. B05 documents procedures, not transaction documents. |
| 22 | Documents/month | Deferred to process evidence or system data if relevant. Not a universal management question. |
| 23 | Ease of finding information | Excluded as a self-rating; B22 identifies concrete information access and reporting needs. |
| 24 | How customers reach company | Removed as universal question; B01 captures broad delivery/interaction channels if relevant; detailed channel mix later if needed. |
| 25 | Inquiries/month | Deferred to relevant process evidence, not every organization. |
| 26 | Typical response time | Deferred to relevant employee/system evidence; not an assumed universal business measure. |
| 27 | Support staffing | B04 approximate function/role headcount. |
| 28 | Top bottlenecks | B06 up to three priorities; B07 and B09 clarify types of friction. |
| 29 | Staff hours lost | Excluded; diagnosis derives from actual task evidence. |
| 30 | Where errors occur | B09. |
| 31 | AI use | B18 actual use; no self-rating. |
| 32 | Which AI tools | B18 and B24; optional account and plan details. |
| 33 | AI areas to improve | Removed as a technology menu; B06, B10, B21–B24 identify desired outcomes and unmet needs. |
| 34 | AI readiness rating | Excluded. |
| 35 | Data hosting | B14–B15. |
| 36 | Compliance | B25, plus documented certification facts in B05. |
| 37 | Security self-rating | Excluded; B17 and B25 capture responsible roles, restrictions and approvals. |
| 38 | Outcomes that matter | B03, B10, B28, with optional priorities rather than forced ranking. |
| 39 | Adoption timeline | B26 and B28 optional timing and dependencies. |
| 40 | Budget range | Excluded. |
| 41 | Anything else | B29. |

### Additional gaps in original Part 9

| Gap | Coverage |
|---|---|
| Actual business | B01 |
| Specific systems not communicating | B16 |
| Connector readiness | B11–B14, B17–B18, B25; technical verification later |
| Prior attempts | B19 |
| Who builds/configures | B17, B20 |
| Information management cannot see | B22–B23 |
| Handoffs and waiting | B07 |
| What must not be touched | B25, B27 |
| Changes planned/underway | B26 |
| Database access openness and controller | B15, B17, B25 (neutral boundaries and optional exploration stance); specific permission later |
| Team capability and initiative | B18–B20 |
| Desired future state | B03, B10, B28 |

The two new major themes are B05 (formal documented work and certification) and B21–B24 (management effectiveness). B10 specifically extends discovery beyond fixing problems to uncovering unmet business capabilities.

## Appendix 3. Duration, review and acceptance tests

### Estimated duration — not yet validated

The brief originally targeted 25–35 minutes for conversation and 10–15 minutes for the form. With 33 displayed questions, these are ambitious targets, not guarantees. For conversation, allow about 3–5 minutes for A, about 22–30 minutes for B at an average of roughly 45–60 seconds per item including question and answer, and additional time for any clarifications or Part C. Part C is excluded from this timing and release. Form completion may take around 12–20 minutes when selections are used, and longer if the respondent writes detailed answers or enters many app records. Do not enforce a timer. Pilot Parts A/B first with different business sizes and scopes; measure median and slower completion times, skipped fields, repetition and respondent experience. Shorten or consolidate weak questions before expanding Part C.

### Acceptance checks before production

- COMPANY and DEPARTMENT modes work without requiring assumptions about industry or customer contact. Test a CEO selecting company-wide, a department head or CEO selecting a specific department, the optional additional-department case (including grammatical rendering and scope tags), a manager invited into a wider engagement, and a business without an ERP.
- Every question makes a distinct contribution to discovery. Check B03 vs B10 vs B28, B07 vs B21, B18 vs B24, and B14 vs B15 in pilots to detect repetition. In form mode reuse respondent-confirmed information as optional context; in conversation mode never force a duplicate answer.
- The respondent can provide open text, select optional suggestions, combine them, answer by voice, skip and resume. Options are clearly optional; no option list is recited in full. No answers are fabricated from website content or suggestion lists.
- Unknown, not applicable, explicit none, skipped and partial are distinct. Conflicting evidence is retained. No unsupported total headcount, AI capability, hosting or permission is inferred. No guessed system names, employee identities, personal account details or technical access credentials.
- At most one clarification per fixed question, only if no usable information exists or scope cannot be routed. No echoing or model-driven change of question order. The question set remains within the agreed scope.
- All twelve solution directions are internally discoverable, with the connector/integration/database distinction maintained. Any possible recommendation remains a hypothesis until evidence and permissions support it.
- Respondent-facing wording avoids readiness ratings, estimates of wasted hours, salary/payroll amounts, turnover, budgets, individual performance and implementation detail. No promise of savings, profit or headcount reductions. The leadership block addresses professional work only.
- Documents are not presumed current or accurate; certification does not imply procedure compliance. Permission to access documents/systems is separate from the questionnaire.
- Validate the original option lists and map legacy IDs before release; the actual historical lists were not supplied. Review form layout and spoken phrasing with real owners/department heads in English and Arabic before production use. No live usability or timing validation has yet been conducted.
- Part C remains disabled for this release. Its final prompt, selection model, evaluation rubric and approval flow must be discussed separately.

**End of v3.2 implementation baseline.**
