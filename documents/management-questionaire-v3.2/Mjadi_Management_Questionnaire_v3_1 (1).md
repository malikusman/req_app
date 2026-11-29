# Mjadi — Management Questionnaire

**Version 3.1 | Discussion and development specification**  
**Parts A and B:** Complete proposed wording, form options and capture requirements.  
**Part C:** Provisional design for discussion; not approved for production.  
**Basis:** Management Questionnaire Design Prompt v1.2, Questionnaire v2.0, and subsequent management design discussions.

## 1. Design purpose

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
| Part A | Respondent, organization and scope | A01–A06 (6; A04 conditional) |
| B1 | Business understanding and strategic direction | B01–B04 (4) |
| B2 | Operations, structure and documented practices | B05–B09 (5) |
| B3 | New capabilities and opportunity | B10 (1) |
| B4 | Systems, technology and data infrastructure | B11–B17 (7) |
| B5 | AI adoption and implementation capabilities | B18–B20 (3) |
| B6 | Management effectiveness and executive productivity | B21–B24 (4) |
| B7 | Boundaries, planned changes and expectations | B25–B29 (5) |
| Part C | Organization-specific follow-ups | 0–10 proposed, after Part B only |

There are 35 fixed question IDs, normally 34 displayed in COMPANY mode and 35 in DEPARTMENT mode. The number reflects the information needed, not a target to fill. Part C is not counted among fixed questions.

### Design decisions relative to v2

The original source identifies historical option lists to preserve but does not contain their actual values. This revision reuses relevant *proposed* lists from v2, simplifies them and adds new prompts; it cannot claim verbatim preservation of the original build. Reconcile legacy option IDs and values before release. Some earlier mandatory questions have intentionally been merged or moved to later discovery: the actual business description replaces standalone classification questions; document volumes and customer inquiries/response times are no longer universal management questions. Connector, integration and database opportunities remain distinct internally without requiring three separate solution-led questions. No assumptions are made about what any particular company uses.

## 2. Interview and form experience

**Opening wording:** “I'd like to understand how your organization works, what you would like to improve and the systems you rely on. This will help us identify where a closer look could be worthwhile. Answer from what you already know; it's fine to skip a question or say you're not sure. We won't go into the detailed steps of individual tasks today.”

### Same questions, two delivery modes

**Form:** Display the same question ID and scoped wording as the conversation. On desktop, a two-column layout puts an open answer area on the left and optional suggestions or factual selections on the right. On mobile, put the answer first and optional selections below, collapsible where lengthy. Both routes save to one record. The respondent may type, dictate, select or combine them. Use search for long product and country lists. Show a blank text box with neutral placeholder; never prepopulate with assumed answers. Expand secondary app or data fields only for selected/entered items. If an answer has no useful options, show only the answer area. Avoid long mandatory grids.

**Conversation:** The platform determines the next ID from the fixed sequence and scope. The AI speaks the exact scoped question (or its meaning-preserving localization) and records the answer. Do not recite menus. Where helpful, offer two or three neutral examples only on request or when the respondent has no idea what the question means. A usable partial answer is enough; do not pursue optional subfields. At most one clarification per fixed question, only if the answer cannot be interpreted or routing is unresolved. No repetitive acknowledgement, paraphrasing or answer echoing; no dynamic topic switches inside Part B. Provide voice and typing throughout, with pause, resume, edit and skip. English by default; Modern Standard Arabic if the respondent uses Arabic, dialect only if the respondent uses it first.

**Choice semantics:** All options in the question catalogue are proposed form choices or thinking prompts, not compulsory interview scripts. Unless marked single, choices are multi-select. Other (with optional text) is always available for relevant choice lists. “Not sure,” “not applicable,” “none known” and “skipped” are separate statuses; none is not implied by an empty answer. Specific factual selections are recorded as respondent confirmations, not as Mjadi verification. Prompts that the respondent never selects or mentions are not evidence. Preserve text and selections separately; do not overwrite either. If they disagree, flag the conflict and let the respondent correct it or defer it. Options may not be treated as a technology shopping menu.

**No preparation required:** Unknown database engines, subscription plans and app administrators become verification items, not interview failures. No request for credentials, connection strings, database schemas, confidential records, employee names for findings, revenue, AI budget, salaries, readiness scores or estimated hours lost. Documentation is identified here; any later upload or access is separately authorized. Website URL is context only, never a source of pre-filled answers.

### Shared data conventions

- Each answer: `question_id:string`, `questionnaire_version:string`, `respondent_id:string`, `engagement_id:string`, `scope_mode:COMPANY|DEPARTMENT|null`, `scope_ids:string[]`, `status:answered|partial|unknown|not_applicable|skipped`, `raw_answer:string?`, `selected_option_ids:string[]`, `other_text:string?`, `fields:object`, `evidence_refs:string[]`, `clarification_used:boolean`. Nullable fields are unknown unless explicitly established; preserve source answer IDs for every extracted claim.
- Types used below: `text` = string; `text[]` = list of strings; `enum` = stated categorical value; `bool?` = yes/no/unknown; `int?` = approximate or exact count (store `estimate_flag`); `record[]` = typed repeatable object with nullable fields. For options store stable codes, localized labels and verbatim Other. Do not derive a count from missing data. Derive organization totals only when the departmental coverage is complete and non-overlapping; otherwise label a partial subtotal.
- `app_record`: `name:text`, `category:text[]`, `version:text?`, `purpose:text?`, `scope_ids:text[]`, `hosting:cloud|on_premises|external_hosting|hybrid|unknown`, `administrator_role_or_provider:text?`, `account_arrangement:personal|company|mixed|unknown`, `plan:text?`, `source_refs:text[]`. Keep distinct deployments separate; do not infer plan, hosting or use from vendor name. A suite does not prove all its apps are used.
- `data_record`: `description:text`, `kind:database|application|file_store|spreadsheet|paper|other|unknown`, `engine_or_service:text?`, `related_app_ids:text[]`, `hosting:cloud|on_premises|external_hosting|hybrid|unknown`, `region:text?`, `access_methods:text[]`, `controller_role_or_provider:text?`, `source_refs:text[]`. Do not require table names, field definitions, schema or credentials.
- `verification_item`: `missing_fact:text`, `source_answer_ids:text[]`, `reason:text`, `best_source_role:text?`, `scope_ids:text[]`, `status:unverified|confirmed|not_required`. No invented facts. Preserve separate perspectives when multiple managers answer; use a discrepancy register rather than merging conflicting claims into a single assertion.
- In the catalogue, **Company-wide** and **Department-level** are the exact COMPANY and DEPARTMENT voice/form question variants; a common wording means both use it. The department-level variant uses singular wording by default, regardless of the respondent’s job title. The form label is a concise section heading above the exact question. **Clarify** is an eligibility condition, not a requirement to use a clarification. **Feeds** references the internal solution-type matrix in Appendix 1; routing questions feed the scope/selection of all relevant solution types.

## 3. Part A — Respondent and engagement context


### A01 — Respondent and responsibilities

**Both scopes (voice and form):** Could you tell us your name, your position and which parts of the organization you are responsible for?

**Form label:** About you and your responsibilities

**Optional selections / prompts:** Optional structured fields: name; job title; areas of responsibility. Role prompts: owner/founder; CEO/managing director; executive leadership; department/function head; other authorized representative. Choose more than one if applicable.

**Captured:** `respondent_name:text; job_title:text; responsibility_areas:text[]; role_category:text[]; authority_as_stated:text?`

**Why we ask:** Establishes the viewpoint and enables scope-appropriate questions. Job title alone does not establish permission to authorize system access.

**Feeds:** All — routing.

**Clarify:** Only if the role or area of responsibility cannot be understood.


### A02 — Organization identity and context

**Both scopes (voice and form):** What is the name of your organization, and where is it based?

**Form label:** Organization details

**Optional selections / prompts:** Short fields: organization name; headquarters country (searchable country list); website URL if available; business contact phone or email, if useful. These are administrative fields, not a spoken list; contact details can be entered separately or reused from verified account details with permission.

**Captured:** `organization_name:text; headquarters_country_code:text?; headquarters_country_raw:text?; website_url:text?; business_contact:text?`

**Why we ask:** Identifies the engagement and its broad geographic context. The website may support background reading, never answer pre-filling.

**Feeds:** All — context.

**Clarify:** Only if the organization identity is ambiguous; missing website or contact details does not require a clarification.


### A03 — Engagement scope

**Both scopes (voice and form):** Would you like a company-wide assessment or a department-level assessment focused on a specific department?

**Form label:** What should the assessment cover?

**Optional selections / prompts:** Single choice: Company-wide (the entire organization); Department-level (a specific department or business function). Not sure / discuss with Mjadi is available if the scope has not been decided.

**Captured:** `scope_mode:COMPANY|DEPARTMENT|null; scope_selection:whole|one_function|several_functions|unknown; scope_status:confirmed|unconfirmed; scope_notes:text?`

**Why we ask:** Sets the questionnaire framing and prevents accidental expansion of the engagement.

**Feeds:** All — scope gate.

**Clarify:** One neutral clarification if the scope is not clear; otherwise mark unconfirmed and save for consultant routing.

**Implementation note:** A03 presents only the two engagement modes; an undecided response is a routing status, not a third mode. Retain the existing `scope_selection` codes: set `whole` for COMPANY; for DEPARTMENT, derive `one_function` or `several_functions` from the confirmed A04 entries (use `unknown` pending confirmation). A skipped or unresolved scope never defaults to COMPANY. The platform may allow saving and returning, but cannot launch scope-dependent Part B until a mode has been explicitly selected or agreed with the consultant.


### A04 — Department in scope

**Company-wide (voice and form):** Not displayed in COMPANY mode.

**Department-level (voice and form):** Which department or business function would you like us to assess?

**Form label:** Department to be assessed

**Optional selections / prompts:** Department suggestions: management/administration; operations/service delivery; production; sales/business development; marketing; procurement; finance/accounts; HR; IT; logistics/warehouse; quality/compliance; other. Enter the actual department name if preferred; no assumed organizational chart. An optional “Add another department” control is available if needed.

**Captured:** `selected_functions:record[] (name:text, parent_unit:text?, boundary_note:text?); scope_status:confirmed|unconfirmed`

**Why we ask:** Defines who and what will be included in employee discovery. Allows related but out-of-scope functions to be recorded as dependencies rather than silently added.

**Feeds:** All — scope gate.

**Clarify:** Only if no usable department boundary is given.

**Implementation note:** Applies only in DEPARTMENT. Default to one department entry, with an optional add-another control. If the respondent volunteers additional departments in conversation, record them and confirm the scope without introducing a third mode. Keep `selected_functions` and `scope_ids` as arrays. Where multiple departments are explicitly included, the platform selects a prevalidated grammatical plural variant of the same fixed question ID (same meaning and capture fields); do not let the model change topics or invent new questions. Answer Part B once across the agreed scope and tag facts by function. If materially different, another authorized manager may complete a separate response. Do not force an artificial merged answer.


### A05 — Locations and operating footprint

**Company-wide (voice and form):** Does the organization operate from one location or across several locations or countries?

**Department-level (voice and form):** Where does the department operate, including any other sites it depends on?

**Form label:** Operating locations

**Optional selections / prompts:** Single site; multiple sites in one country; multiple countries; remote/distributed operations; combination. Optional number of sites, relevant countries or site names.

**Captured:** `footprint:text[]; site_count:int?; sites:record[] (name:text?, country:text?, relevance:text?); operating_model:text?`

**Why we ask:** Reveals where work and systems may be distributed and how discovery participants should be selected.

**Feeds:** All — context; especially 6, 7, 10, 12.

**Clarify:** Only if the footprint cannot be interpreted; precise site count is optional.


### A06 — Other management perspectives and authority

**Company-wide (voice and form):** Who else in management should contribute to this assessment, and who can confirm its scope?

**Department-level (voice and form):** Who else should contribute to the assessment of this department, and who can confirm its scope?

**Form label:** Management participants and engagement sponsor

**Optional selections / prompts:** Optional roles/functions: owner or executive sponsor; operations; finance; IT/systems; department leadership; quality/compliance; another relevant function; no additional manager identified. Add names/contact details only for authorized invitations, not diagnostic findings.

**Captured:** `additional_manager_roles:text[]; sponsor_role:text?; scope_approver_role:text?; invitation_contacts:record[] (name:text?, business_contact:text?, role:text?) restricted to engagement administration; authority_note:text?`

**Why we ask:** Supports broader perspectives and confirms the proper decision owner without requiring the respondent to grant technical access.

**Feeds:** All — routing and governance.

**Clarify:** Only if a necessary scope authority or suggested role is ambiguous; no pressure to invite anyone.


**Routing checkpoint:** Resolve A03 and A04 (where applicable), assign scope IDs, and keep A01/A06 authority context separate. In COMPANY mode A04 is stored as not applicable and not shown. A skipped administrative field is allowed. A missing scope boundary is deferred for confirmation rather than widened. The same fixed Part B sequence is used for both scopes. Each manager sees wording matching their assigned response scope. No new per-role branch is introduced.

## 4. Part B — Fixed discovery questions

### B1. Business understanding and strategic direction


### B01 — What the organization does

**Company-wide (voice and form):** Could you describe what your organization does, who it serves and broadly how it delivers its products or services?

**Department-level (voice and form):** Could you describe what the department is responsible for, who depends on its work and what it delivers?

**Form label:** Business or departmental operating model

**Optional selections / prompts:** Thinking prompts: what is provided or produced; markets or recipients served; principal activities and delivery channels; broad flow from request to delivery, if relevant. Optional organization tags: manufacturing; trading/distribution; retail; professional services; construction/real estate; logistics; hospitality; healthcare; education; finance; technology; public/nonprofit; other. Optional operating model tags: business-to-business; consumer; public sector; project-based; recurring services; production; distribution; other. These tags are not additional compulsory questions. Department prompts: outputs; internal/external recipients; dependencies.

**Captured:** `description:text; sector_tags:text[]; operating_model_tags:text[]; outputs:text[]; recipients:text[]; markets_or_channels:text[]; broad_operating_flow:text?`

**Why we ask:** Provides the context for judging whether a suggested improvement actually fits the organization. The department wording works for internal functions without external clients.

**Feeds:** 1, 5, 6, 7, 9, 10, 12.

**Clarify:** Only if the basic purpose or activities cannot be understood.

**Implementation note:** Do not turn the broad operating flow into task steps. Avoid assuming physical products, clients or sales.


### B02 — Why now

**Company-wide (voice and form):** What has prompted you to undertake this assessment at this particular time?

**Department-level (voice and form):** What has prompted you to undertake this assessment of the department at this particular time?

**Form label:** Reason for the assessment

**Optional selections / prompts:** Exploring possibilities; growth or increasing complexity; recurring operational concerns; management visibility; new technology or system change; changing market or organizational requirements; a specific initiative; other. No choice is required.

**Captured:** `motivation:text; drivers:text[]; urgency_as_stated:text?; triggering_event:text?`

**Why we ask:** Distinguishes an exploratory engagement from a response to a particular business issue, change or deadline and helps prioritize discovery.

**Feeds:** 1, 2, 3, 5, 6, 9, 10, 11, 12.

**Clarify:** Only if the response provides no interpretable motivation; “exploring possibilities” is sufficient.


### B03 — Business direction

**Company-wide (voice and form):** What are the main objectives you want your organization to achieve over the next 12 to 24 months?

**Department-level (voice and form):** What are the main objectives for the department over the next 12 to 24 months, and what is expected of it by the wider organization?

**Form label:** Objectives for the next 12–24 months

**Optional selections / prompts:** Business growth; better profitability or cost control; quality or service consistency; increased capacity; market expansion; better governance; speed and responsiveness; stronger organizational capabilities; other. Department alternatives: service to other functions; delivery targets; quality; capacity; risk/control; efficiency; strategic contribution.

**Captured:** `objectives:record[] (description:text, category:text?, target_as_stated:text?, timeframe:text?, priority_as_stated:text?); organizational_expectations:text?`

**Why we ask:** Aligns the investigation with business objectives rather than isolated technical possibilities. Captures what management considers important without promising financial results.

**Feeds:** 1–12 (prioritization).

**Clarify:** Only if no objective or stated exploratory intention can be interpreted.

**Implementation note:** Do not request revenue, budget or forecast amounts. Nonfinancial targets voluntarily provided may be recorded as management aspirations, not validated results.


### B04 — Structure and staffing

**Company-wide (voice and form):** How is your organization organized into departments or functions, and roughly how many people work in each?

**Department-level (voice and form):** How is the department organized, and roughly how many people work in its different roles or teams?

**Form label:** Functions, responsibilities and approximate staffing

**Optional selections / prompts:** Add named functions or teams using A04 suggestions as optional shortcuts. For each: approximate headcount, principal role groups and approximate counts where known; combined/shared functions and outsourced support can be noted. Not sure is valid.

**Captured:** `functions:record[] (name:text, responsibility:text?, approximate_headcount:int?, role_groups:record[], shared_or_outsourced:text?, estimate_flag:bool?); role_groups contain role_title:text and approximate_count:int?; total_headcount:int? (derived only when coverage is complete)`

**Why we ask:** Determines the scale and shape of employee discovery, including roles with many people doing similar work and roles with unique responsibilities. Also reveals shared responsibilities and dependencies.

**Feeds:** 1, 2, 6, 9, 10, 11, 12.

**Clarify:** Only if the organizational structure is entirely unclear; do not chase exact counts.

**Implementation note:** Do not collect staff salaries or assess named employees. Headcount is for participant planning and understanding work distribution, never for recommending reductions.


### B2. Operations, structure and documented practices


### B05 — Formal procedures and organizational knowledge

**Company-wide (voice and form):** What written procedures, role descriptions or management system certifications does your organization have in place?

**Department-level (voice and form):** What written procedures, role descriptions or management system certifications apply to the department?

**Form label:** Documented procedures and certifications

**Optional selections / prompts:** ISO 9001 certification; other management system certification (specify); written SOPs; departmental procedures; job descriptions/responsibility documents; process maps; work instructions/checklists; internal policies; informal/undocumented practices; no formal documentation known; not sure. Optional per item: current / partly out of date / not sure; available for later review / subject to permission / not available / unknown. Certification options indicate stated status, not verified certification.

**Captured:** `certifications:record[] (standard:text, scope:text?, status_as_stated:text?); documentation:record[] (type:text, covered_functions:text[], currency:current|partly_outdated|outdated|unknown, availability:text?, repository_or_owner_role:text?); undocumented_areas:text[]`

**Why we ask:** Identifies valuable evidence for comparing intended work with actual work, planning interviews and avoiding unnecessary duplication. Documentation may reveal simplifying opportunities or constraints, but does not prove actual compliance.

**Feeds:** 1, 5, 6, 9, 10, 11, 12.

**Clarify:** Only if unclear whether any documented practices or certification are known; do not request documents now.

**Implementation note:** ISO 9001 is one example, not an assumption or requirement. Capture certification and documented practices independently; an organization can have either, both or neither.


### B06 — Priority operational improvements

**Company-wide (voice and form):** Which parts of your organization would you most like to work better, and why?

**Department-level (voice and form):** Which aspects of the department’s work would you most like to improve, and why?

**Form label:** Priority areas for improvement

**Optional selections / prompts:** If helpful, identify up to three priorities: unnecessary complexity; slow turnaround; inconsistent quality; workload pressures; information gaps; repeated work; coordination; approvals; limited system capability; service or delivery performance; other. Free text may mention additional areas; only tag explicit priorities.

**Captured:** `priority_areas:record[] (area:text, perceived_issue:text?, business_effect:text?, priority_rank:int?); other_observations:text[]`

**Why we ask:** Directs discovery toward management’s highest-value concerns while allowing alternative explanations, including non-technology solutions.

**Feeds:** 1, 2, 5, 6, 7, 9, 10, 11, 12.

**Clarify:** Only if the area or intended improvement is unintelligible; “no specific concern” is acceptable.


### B07 — Coordination, approvals and dependencies

**Company-wide (voice and form):** Where does work tend to wait for a decision, approval or input from another person or department?

**Department-level (voice and form):** Where does work in the department tend to wait for a decision, approval or input from others?

**Form label:** Handoffs and decision dependencies

**Optional selections / prompts:** Approvals/sign-offs; information from another function; work queues; external parties; scheduling or resource availability; unclear responsibilities; none known; other. Optional factual fields: affected functions or roles, approval responsibility, medium (system/email/message/paper/verbal), normal elapsed approval time if readily known.

**Captured:** `handoffs:record[] (from_role_or_function:text?, to_role_or_function:text?, dependency:text, consequence:text?, approving_role:text?, approval_channel:text?, elapsed_approval_as_stated:text?); recurring_dependency:text?`

**Why we ask:** Identifies organizational interfaces and bottlenecks that may require clearer responsibilities, changed approvals or automation. Helps choose cross-function interview participants.

**Feeds:** 1, 2, 6, 7, 9, 10, 12.

**Clarify:** Only if it is unclear where the dependency sits; do not request an approval sequence.

**Implementation note:** Elapsed turnaround, if volunteered or readily known, is a process observation, not an estimate of staff time lost. No names or personal performance judgments.


### B08 — Work outside main systems

**Company-wide (voice and form):** Which areas still rely on manual work, spreadsheets or tools outside your main business systems?

**Department-level (voice and form):** Which areas of work in the department still rely on manual work, spreadsheets or tools outside the main systems?

**Form label:** Manual, spreadsheet and parallel working

**Optional selections / prompts:** Planning/scheduling; record keeping; data entry or transfer; reporting; document preparation; reconciliation; tracking requests or assignments; sales or service administration; procurement; stock; approvals; compliance/quality records; other; none known. Do not imply spreadsheets are necessarily a problem.

**Captured:** `work_arrangements:record[] (area:text, medium_or_tool:text?, reason_as_stated:text?, existing_system:text?, perceived_effect:text?)`

**Why we ask:** Reveals where technology may be bypassed, missing or used well. Mjadi can investigate whether a workaround should be retained, simplified or replaced.

**Feeds:** 1, 2, 3, 5, 6, 7, 8, 9, 10, 12.

**Clarify:** Only if no area or working arrangement can be understood.


### B09 — Errors, repetition and quality

**Company-wide (voice and form):** Are there areas where mistakes, duplicated work or repeated corrections are a recurring concern?

**Department-level (voice and form):** Are there areas in the department where mistakes, duplicated work or repeated corrections are a recurring concern?

**Form label:** Rework and quality concerns

**Optional selections / prompts:** Inaccurate records; duplicate entry; inconsistent documents; reconciliation issues; missed or late actions; reporting discrepancies; repeated corrections; quality/control issues; handoff or communication problems; other; no recurring concern known.

**Captured:** `rework_areas:record[] (area:text, recurring_issue:text, impact_as_stated:text?, affected_functions:text[]); no_known_concern:bool?`

**Why we ask:** Provides a direction for examining quality, process design and evidence of rework without assuming the cause or asking management to quantify it.

**Feeds:** 1, 2, 5, 6, 7, 8, 9, 10, 12.

**Clarify:** Only if a stated concern cannot be located in a broad business area.


### B3. New capabilities and opportunity


### B10 — What the organization could become capable of

**Company-wide (voice and form):** What would you like your organization to be able to do that it cannot easily do today?

**Department-level (voice and form):** What would you like the department to be able to do that it cannot easily do today?

**Form label:** Unmet capabilities and opportunities

**Optional selections / prompts:** Handle more work without equivalent increases in resources; serve new markets or needs; respond faster to change; deliver more consistent work; use existing information better; anticipate risks or opportunities; develop new products/services or internal capabilities; other. None identified is a valid answer.

**Captured:** `unmet_capabilities:record[] (desired_capability:text, current_limitation:text?, intended_business_value:text?, associated_objective:text?); opportunities:text[]`

**Why we ask:** Looks beyond inefficiency at growth, capacity and strategic capability. Distinguishes an aspiration from the operational obstacles identified earlier; motivates investigation even in a well-performing business.

**Feeds:** 2, 3, 5, 6, 7, 8, 9, 10, 11.

**Clarify:** Only if the intended capability is ambiguous; do not prompt the respondent to invent a need.

**Implementation note:** Suggestions describe desired outcomes, not a menu of AI services. No savings or profitability promise is made.


### B4. Systems, technology and data infrastructure


### B11 — Core operating systems

**Company-wide (voice and form):** What are the main software systems you rely on to run your business operations?

**Department-level (voice and form):** What are the main software systems the department relies on to carry out its work?

**Form label:** ERP and core operational systems

**Optional selections / prompts:** Search or enter exact product: SAP; Oracle ERP/NetSuite; Microsoft Dynamics 365/Business Central/NAV; Odoo; Sage; industry-specific system; custom-built system; other; no dedicated core system; not sure. Capture system purpose and version if known. A non-ERP operational system is equally valid.

**Captured:** `apps:app_record[]; core_system_absence:bool?; core_operating_areas:text[]`

**Why we ask:** Identifies the main operating environment and avoids recommending changes that do not fit the company’s actual systems.

**Feeds:** 2, 3, 4, 5, 6, 7, 8, 9, 12.

**Clarify:** Only if a stated system cannot be identified at all; if exact name or version is unknown, keep the description.


### B12 — Other business applications

**Company-wide (voice and form):** What other software do you use for particular business functions, alongside your main operating systems?

**Department-level (voice and form):** What additional software does the department use, including systems shared with the wider organization?

**Form label:** Business applications by function

**Optional selections / prompts:** Grouped searchable suggestions, expandable: finance (QuickBooks, Xero, Tally, Zoho Books, Sage, ERP finance module); CRM (Salesforce, HubSpot, Zoho CRM, Dynamics 365 Sales, Pipedrive, ERP CRM module); HR/payroll (Workday, SAP SuccessFactors, Zoho People, Bayzat, ERP HR module); procurement; inventory/warehouse; production; projects/service delivery; industry-specific tools; custom applications; other. Each group accepts free entry or no separate system. Do not ask about every function if irrelevant.

**Captured:** `apps:app_record[]; function_system_coverage:record[] (function:text, app_ids:text[], separate_system:bool?)`

**Why we ask:** Surfaces functional tools and existing capabilities that can be reused or connected, including tools that do not fit generic ERP categories.

**Feeds:** 2, 3, 4, 5, 6, 7, 8, 9, 12.

**Clarify:** Only if a reported functional tool or purpose is unintelligible; do not inventory all modules.


### B13 — Everyday work and information tools

**Company-wide (voice and form):** What tools do people use for everyday communication, documents, files and coordinating their work?

**Department-level (voice and form):** What tools do people in the department use for communication, documents, files and coordinating their work?

**Form label:** Communication, collaboration and office tools

**Optional selections / prompts:** Microsoft 365 / Outlook / Exchange; Google Workspace / Gmail; Microsoft Teams; Slack; WhatsApp / WhatsApp Business; Zoom / Google Meet; Excel / Google Sheets; SharePoint / OneDrive; Google Drive; Dropbox / Box; shared network folders; calendar tools; Notion; Asana / Trello / Monday.com; other. Exact apps can be entered individually.

**Captured:** `apps:app_record[]; usage_context:record[] (app_id:text, function_or_role:text?, purpose:text?); official_or_unofficial_as_stated:text?`

**Why we ask:** Identifies everyday working environments and potential low-cost improvements, including ready-made connections and better use of existing software. It does not assume any connector is available.

**Feeds:** 1, 2, 3, 4, 5, 6, 7, 9, 10, 11.

**Clarify:** Only if no tools or working environment can be interpreted; generic descriptions are acceptable.


### B14 — Hosting of business systems

**Company-wide (voice and form):** Are your main business systems hosted in the cloud, on your own servers, or through a combination of arrangements?

**Department-level (voice and form):** Where are the main systems the department uses hosted, as far as you know?

**Form label:** System hosting and deployment

**Optional selections / prompts:** For apps already named by the respondent: cloud/SaaS; company-hosted/on-premises; externally managed or hosted; hybrid; not sure. Optional hosting provider or location if known. If several deployments exist, add separate entries. Free text accepted without filling every row.

**Captured:** `hosting_updates:record[] (app_id:text?, app_name:text?, hosting:enum, provider:text?, region:text?, source_refs:text[]); general_hosting_description:text?`

**Why we ask:** Changes the feasible investigation approach, likely access requirements and support arrangements. Hosting must be verified rather than inferred from product name.

**Feeds:** 4, 5, 6, 7, 8, 9, 12.

**Clarify:** Only if a statement about where a named system is hosted is unusable; “not sure” is sufficient.

**Implementation note:** Display a lightweight list drawn only from B11–B13 answers, not website data or vendor defaults. This question is about the software deployment; the next is about where underlying information resides.


### B15 — Data infrastructure and access

**Company-wide (voice and form):** Where is your important business data stored, and how do people normally access it?

**Department-level (voice and form):** Where is the information the department relies on stored, and how does the team normally access it?

**Form label:** Data sources, databases and current access

**Optional selections / prompts:** Data sources: business applications; company databases; shared network drives; cloud storage; spreadsheets; local computers; email/messages; paper records; third-party portals; other. Optional database details if known: SQL Server; PostgreSQL; MySQL/MariaDB; Oracle Database; other; type unknown. Hosting: company premises; cloud; externally hosted; hybrid; unknown. Access: application screens; dashboards/reports; exports; shared files; direct queries; request from another role; other. No expectation that all fields can be answered.

**Captured:** `data_sources:data_record[]; general_access_arrangements:text[]; database_engine_known:bool?; data_ownership_notes:text?`

**Why we ask:** Identifies the data landscape and separates direct database-query opportunities from app connectivity or file-based approaches. Determines what must be verified before proposing a technical direction.

**Feeds:** 2, 3, 4, 5, 6, 7, 8, 9, 12.

**Clarify:** Only if the broad storage or access arrangement cannot be understood; do not ask for technical internals.

**Implementation note:** Capture the existence and general structure of data sources, not schemas or table/field mappings. Storage location, app hosting and access rights are independent facts.


### B16 — Systems and information exchange

**Company-wide (voice and form):** Are there systems that do not share information you need them to share, or that require a workaround to do so?

**Department-level (voice and form):** Are there systems the department uses that do not share the information it needs, or that require a workaround?

**Form label:** System-to-system information gaps

**Optional selections / prompts:** Select or enter any two named systems where relevant. Relationship: no connection; partial exchange; manual copying; export/import; shared spreadsheet; other; unknown. State which broad information is missing if known. No gap known is valid.

**Captured:** `system_pairs:record[] (system_a:text, system_b:text?, relationship:text?, information_need:text?, business_effect:text?, direction_as_stated:text?); no_gap_known:bool?`

**Why we ask:** Identifies genuine cross-system information needs instead of proposing integrations simply because two products exist. Supports comparison with native connections, simpler working methods or custom development.

**Feeds:** 1, 4, 5, 6, 7, 8, 9, 10.

**Clarify:** Only if an asserted gap cannot be related to any system or information need; a partly known pair is useful.

**Implementation note:** No interface specifications, mappings, triggers or integration design here.


### B17 — IT support, system administration and access control

**Company-wide (voice and form):** Who looks after your technology and business systems, and who controls access to them and their data?

**Department-level (voice and form):** Who supports the systems the department uses, and who is responsible for approving access to those systems and their data?

**Form label:** IT, system ownership and permission responsibility

**Optional selections / prompts:** Internal IT employee; IT team; internal developers; business staff who configure tools; external provider; software vendor; shared arrangement; no designated support; not sure. Optional per previously named system/data source: administrator or accountable role/provider; permission decision owner if known. No credentials or administrator contact needed.

**Captured:** `support_arrangement:text[]; support_roles_or_providers:text[]; app_admin_updates:record[] (app_id:text?, role_or_provider:text?); data_controller_updates:record[] (data_id:text?, role_or_provider:text?); access_approval_roles:text[]; change_delivery_responsibility:text?`

**Why we ask:** Identifies who can verify systems, configure improvements and decide whether future access is permitted. Reveals practical implementation and support constraints.

**Feeds:** 3, 4, 5, 6, 7, 8, 9, 11, 12.

**Clarify:** Only if no support arrangement or responsible role can be understood; “unknown” becomes a verification item.


### B5. AI adoption and implementation capabilities


### B18 — AI tools actually used

**Company-wide (voice and form):** What AI tools, if any, are currently being used in the organization, whether formally provided or adopted independently by staff?

**Department-level (voice and form):** What AI tools, if any, are currently used in the department, whether formally provided or adopted independently by staff?

**Form label:** Current AI use

**Optional selections / prompts:** ChatGPT; Claude; Microsoft Copilot; Google Gemini; Perplexity; AI features within business software; specialist AI tools; custom/internal AI tools; other; no known use. Optional per tool: role or function; broad use; personal/individual account or company-provided account; free / individual paid / team or business / enterprise / bundled / unknown. Independent use can be recorded without naming employees or assuming policy violations.

**Captured:** `ai_apps:app_record[]; ai_use:record[] (app_id:text, roles_or_functions:text[], purpose:text?, arrangement:text?, official_status:approved|independent|unknown, plan_class:text?); no_known_ai_use:bool?`

**Why we ask:** Reveals existing adoption and opportunities to improve what is already used. Plan and permission information may help identify ready-made capabilities; exact compatibility is later verified.

**Feeds:** 2, 3, 4, 5, 6, 9, 11, 12.

**Clarify:** Only if current use is unclear; “not aware of any” is useful.


### B19 — Previous attempts and experience

**Company-wide (voice and form):** What improvements involving new systems, automation or AI have you tried before, and what became of them?

**Department-level (voice and form):** What improvements involving new systems, automation or AI have been tried in the department, and what became of them?

**Form label:** Previous initiatives and their outcomes

**Optional selections / prompts:** System introduced; automation developed; AI trial; external tool purchased; internal change initiative; other. Status per initiative: still in use; partly used; abandoned; bought but not deployed; replaced; trial ended; ongoing; unknown. Optional broad lesson or obstacle. No previous initiative is acceptable.

**Captured:** `initiatives:record[] (description:text, type:text?, status:text?, scope:text?, outcome_or_lesson:text?, broad_obstacle:text?); previous_initiatives_known:bool?`

**Why we ask:** Past behavior is more informative than a readiness score. Helps avoid repeating failed approaches and identify working practices or capabilities that can support delivery.

**Feeds:** 1, 3, 4, 5, 6, 7, 9, 10, 11, 12.

**Clarify:** Only if the initiative or its outcome cannot be understood; no investigation into resistance or named individuals.


### B20 — Skills and practical initiative

**Company-wide (voice and form):** Where have people developed useful ways of working with technology, and where would additional skills make a difference?

**Department-level (voice and form):** Where have people in the department developed useful ways of working with technology, and where would additional skills make a difference?

**Form label:** Technology skills and practical initiative

**Optional selections / prompts:** Examples of areas, if helpful: information analysis; spreadsheets; digital working; use of existing business systems; responsible AI use; reporting; configuring tools; sharing knowledge. Optional roles/teams where examples or learning needs exist. No proficiency rating.

**Captured:** `capability_examples:record[] (role_or_function:text?, practice:text); learning_needs:record[] (role_or_function:text?, capability:text, reason:text?); internal_support_examples:text[]`

**Why we ask:** Identifies existing practices worth extending and situations where training or a simpler method may be preferable to building something new.

**Feeds:** 1, 2, 3, 5, 6, 9, 11, 12.

**Clarify:** Only if an example or skill need is not interpretable. Do not ask the respondent to rate their team.


### B6. Management effectiveness and executive productivity

**Transition:** “I'd also like to understand your own working responsibilities as a leader, so we can consider improvements that might help you directly as well as the wider organization.”

This block is offered in both modes. It concerns professional responsibilities within the agreed engagement scope; a leader can skip it. Capture professional needs, not private calendar content, confidential messages or individual performance data. Do not promise a personal assistant or automated action. Existing personal use is distinguished from company-approved use.


### B21 — Management workload and attention

**Company-wide (voice and form):** What regularly occupies your attention as a leader that you would ideally like to handle more easily or with less involvement?

**Department-level (voice and form):** In overseeing the department, what regularly occupies your attention that you would ideally like to handle more easily or with less involvement?

**Form label:** Your management workload

**Optional selections / prompts:** Keeping track of commitments; following up on work; reviewing correspondence or documents; preparing for meetings; routine approvals; checking progress; coordinating teams; recurring reports or administration; prioritizing requests; other; none identified. Optional example of a recurring responsibility.

**Captured:** `leadership_responsibilities:record[] (activity:text, desired_change:text?, involved_roles_or_functions:text[], current_support:text?); desired_attention_shift:text?`

**Why we ask:** Finds leader-level practical improvements, delegation and management dependencies. A leader may value released attention and better focus even before wider operational changes.

**Feeds:** 1, 2, 3, 4, 5, 6, 9, 10.

**Clarify:** Only if the responsibility is too vague to identify; no time estimates or step-by-step routine.


### B22 — Management information and visibility

**Company-wide (voice and form):** Which information or reports do you rely on, and what would you like to be available without having to ask someone or search for it?

**Department-level (voice and form):** Which information or reports do you rely on to manage the department, and what would you like to be available without having to ask someone or search for it?

**Form label:** Management reports and information access

**Optional selections / prompts:** Optional groups: already receive/use; want but do not receive; must request or assemble; readily available. Thinking prompts: business or departmental performance; operational exceptions; outstanding commitments; progress against objectives; financial/commercial information where relevant; information across departments; other. Optional preferred cadence if relevant: daily/weekly/monthly/event-based/on demand.

**Captured:** `information_needs:record[] (description:text, current_availability:received|requested|not_received|directly_available|unknown, audience_role:text?, current_source:text?, desired_cadence:text?, business_purpose:text?); existing_reports:text[]`

**Why we ask:** Provides direct signals for improved information access, recurring reporting and management visibility; distinguishes an unavailable report from a report that exists but is inconvenient to obtain.

**Feeds:** 2, 3, 4, 5, 6, 7, 8, 9, 10.

**Clarify:** Only if the information needed cannot be identified; “existing reports are sufficient” is valid.

**Implementation note:** Keep report names and broad needs; no report layouts, metrics definitions or data mappings at this stage.


### B23 — Better decisions and earlier awareness

**Company-wide (voice and form):** Which decisions would benefit most from better analysis, more timely information or earlier awareness of emerging issues?

**Department-level (voice and form):** Which decisions about the department would benefit most from better analysis, more timely information or earlier awareness of emerging issues?

**Form label:** Decisions and early warning

**Optional selections / prompts:** Comparing alternatives; resource or capacity planning; investment or commercial decisions; anticipating risk; identifying trends or opportunities; resolving exceptions; prioritizing actions; checking progress; other; none identified. No requirement to choose a commercially oriented example.

**Captured:** `decision_needs:record[] (decision_or_issue:text, missing_or_delayed_evidence:text?, desired_improvement:text?, frequency_as_stated:text?); early_warning_needs:text[]`

**Why we ask:** Distinguishes information delivery from decision support, and identifies where analytical intelligence or proactive monitoring may be worth investigating.

**Feeds:** 2, 3, 4, 5, 8, 9, 12.

**Clarify:** Only if an intended decision or issue cannot be understood; do not ask for decision rules, thresholds or private details.


### B24 — Personal working methods and AI

**Company-wide (voice and form):** How do you use digital or AI tools in your own work today, and what would you like them to help you do better?

**Department-level (voice and form):** How do you use digital or AI tools in your own work overseeing the department, and what would you like them to help you do better?

**Form label:** Your own professional use of technology and AI

**Optional selections / prompts:** Current tools if useful: use tools already named in B18, or enter another tool. Desired improvements as thinking prompts: finding information; interpreting reports/data; communicating clearly; preparing for meetings; organizing work and commitments; research; managing recurring responsibilities; connecting information across functions; other. Not using AI currently / nothing further desired is acceptable.

**Captured:** `leader_tools:app_record[]; leader_use_cases:record[] (tool_or_method:text?, professional_activity:text?, current_use:text?, desired_outcome:text?); leader_account_arrangement:text?; desired_working_method:text?`

**Why we ask:** Identifies practical professional benefits and opportunities to improve the respondent’s existing working methods. Connects executive needs to the systems and policy landscape without promising that any app can be connected.

**Feeds:** 2, 3, 4, 5, 8, 9, 11, 12.

**Clarify:** Only if the desired outcome or current use is entirely unclear; no request for access to personal accounts.

**Implementation note:** If the respondent already provided personal AI use in B18, retain it and invite additional goals; do not ask them to repeat tool names. This is not a separate individual engagement or a menu of Mjadi services.


### B7. Boundaries, planned changes and expectations


### B25 — Data, security and regulatory boundaries

**Company-wide (voice and form):** Are there restrictions or approvals we should respect when examining your systems and using business information, including with new technology or AI?

**Department-level (voice and form):** Are there restrictions or approvals we should respect when examining the department’s systems and information, including with new technology or AI?

**Form label:** Information protection, permissions and compliance

**Optional selections / prompts:** Privacy or personal data; client/contract confidentiality; regulated industry requirements; financial or audit obligations; data residency/cross-border limits; quality/certification requirements; internal IT/security policies; human review/sign-off; restricted external services; approval needed before accessing systems or data; other; no specific restrictions known; not sure. Optional stance on exploring controlled data access: open subject to approval; restricted; not open; decision belongs elsewhere; unknown. These are boundary descriptions, not technical requests.

**Captured:** `constraints:record[] (type:text, description:text?, affected_scope:text?, applicable_system_or_data:text?, approval_role:text?); exploration_stance:open_subject_to_approval|restricted|not_open|other_authority|unknown; known_ai_policy:text?`

**Why we ask:** Establishes where investigation or solution options must be constrained, verified or referred for approval. Helps distinguish feasible exploration from prohibited use.

**Feeds:** 3, 4, 5, 6, 7, 8, 9, 11, 12.

**Clarify:** Only if a specific restriction cannot be interpreted; unknown is recorded and referred to the relevant authority.

**Implementation note:** No consent to connect an app or database is inferred from willingness to explore. No legal conclusions or security self-ratings. Specific technical access authorization belongs to a separate controlled step.


### B26 — Planned changes and timing

**Company-wide (voice and form):** What significant changes are already planned or underway that we should take into account?

**Department-level (voice and form):** What significant changes affecting the department are already planned or underway that we should take into account?

**Form label:** Upcoming business and technology changes

**Optional selections / prompts:** New or replacement systems; expansion/new locations; restructuring; changes to products/services or markets; regulatory or policy changes; infrastructure migration; other; none known. Optional status: exploring / selected or approved / underway; expected date or dependency if known. Desired improvement timing may be volunteered (as soon as practical / within 3, 6 or 12 months / after dependency / no fixed date).

**Captured:** `planned_changes:record[] (description:text, type:text?, status:text?, expected_timing:text?, affected_scope:text?, dependency:text?); engagement_timing_as_stated:text?`

**Why we ask:** Prevents investigation and recommendations from ignoring decisions already taken or investments about to be superseded. Helps sequence practical wins versus longer-term changes.

**Feeds:** 1–12 (sequencing and avoidance).

**Clarify:** Only if a material named change is too unclear to identify; do not chase precise dates.


### B27 — What should remain unchanged

**Company-wide (voice and form):** Is there anything you would deliberately leave as it is or keep outside this assessment, and why?

**Department-level (voice and form):** Is there anything within the department that you would deliberately leave as it is or keep outside this assessment, and why?

**Form label:** Areas to protect or leave unchanged

**Optional selections / prompts:** Existing arrangements that work well; sensitive or regulated activities; contractual commitments; decisions requiring human judgment; systems being replaced; areas outside the agreed scope; other; nothing specific. Optional boundary: exclude from investigation / examine but do not recommend change / retain human control / revisit only with approval.

**Captured:** `boundaries:record[] (area:text, reason:text?, boundary_type:text?, approving_role:text?); retained_practices:text[]`

**Why we ask:** Recognizes that good transformation includes retaining effective practices and protecting human judgment. Differentiates a hard scope exclusion from an area that can be investigated but not changed.

**Feeds:** 1, 6, 9, 10, 12.

**Clarify:** Only if an exclusion is ambiguous in a way that affects scope; do not ask the respondent to defend it.


### B28 — Success of the engagement

**Company-wide (voice and form):** What would make you look back on this engagement and consider it genuinely worthwhile?

**Department-level (voice and form):** What would make you look back on this engagement and consider it genuinely worthwhile for the department?

**Form label:** What would success look like?

**Optional selections / prompts:** Optional outcome prompts: useful, actionable findings; more capacity for valuable work; better service or quality; clearer information and control; fewer errors or delays; better decision-making; effective use of systems and AI; stronger skills; support for growth; practical improvements to management work; other. Respondent can identify up to three main outcomes if helpful, without a compulsory rank.

**Captured:** `success_criteria:record[] (description:text, category:text?, priority_as_stated:int?, evidence_of_success_as_stated:text?); desired_timing:text?`

**Why we ask:** Provides a standard for relevance and eventual evaluation of the engagement. Distinguishes long-term strategic goals from what would make Mjadi’s diagnosis and later work valuable.

**Feeds:** 1–12 (evaluation and prioritization).

**Clarify:** Only if the answer is not interpretable as an expectation; avoid forcing a numerical target.

**Implementation note:** Aspirations are not forecast benefits. Never claim that Mjadi has already established savings, profitability or feasibility.


### B29 — Anything else

**Company-wide (voice and form):** Is there anything else you think we should understand before we begin the next stage of examining your organization?

**Department-level (voice and form):** Is there anything else you think we should understand before we begin the next stage of examining the department?

**Form label:** Anything else you would like to add

**Optional selections / prompts:** No preset selections. Optional free text or voice.

**Captured:** `additional_context:text?; referred_topics:text[]; verification_items:record[]`

**Why we ask:** Gives the respondent control over the closing and captures relevant context the fixed questions did not anticipate.

**Feeds:** 1–12 (as relevant).

**Clarify:** No. Record and continue.


## 5. Part C — Intelligent follow-up (provisional; review required)

Part C is intentionally not finalized. The following defines the candidate purpose and safety boundaries for our later design exercise. Do not treat this as a production prompt or a validated question-generation algorithm. Parts A and B are independently usable without Part C enabled.

### Proposed purpose

1. Resolve important ambiguities or inconsistencies in the answers already provided.
2. Explore a specific business issue, goal, technical environment or planned change already mentioned when an additional management-level fact would materially change the investigation.
3. Connect related answers to identify an opportunity worth exploring at management level, not to propose or design a solution.
4. Route other uncertainties to the best evidence source (another manager, IT, documents, employee interview or task deep dive) instead of asking this respondent everything.

### Candidate generation process

- Freeze the completed A/B snapshot and scope. Analyze answers together, identify open facts and possible opportunity hypotheses; do not assume every missing field matters.
- For each proposed question, require earlier question IDs and supporting answer excerpts, the specific missing information, the decision it would inform, why this respondent is the right source and how it relates to scope. Multiple source answers are encouraged where their relationship matters.
- Reject duplicates, leading questions, questions based on an unverified assumption, technical implementation details, task steps, estimates of effort, named-person performance or sensitive information unrelated to the engagement. Do not solicit permissions or credentials through Part C. Reject inquiries that are better directed to employees or IT.
- Provisional prioritization: prefer questions that could materially change investigation scope, choice of evidence, solution-direction feasibility or alignment with an important goal. Prefer one concise question over several on the same issue. Avoid asking something merely because it is interesting or a field is missing. The exact ranking model, evaluation criteria and diversity requirements remain open for discussion.
- Freeze a single batch after validation. Proposed maximum: 10, with no minimum; zero is legitimate. Platform controls sequence. Each question stands alone; no follow-up-to-follow-up chains. All questions may be skipped without consequence. Provide neutral, evidence-linked context if asked; do not repeat the respondent’s whole earlier answer. Later answers update the profile but do not generate additional questions in the same session.
- Until the generation design is approved, a consultant should review the draft batch before it is presented, or Part C should remain disabled. This is a proposed safeguard, not a finalized operating requirement.

### Illustrative test cases (not fixed questions)

| Earlier answers (fictional) | Candidate question | Why ask / where to stop |
|---|---|---|
| Manufacturing: B08 says production planning remains in spreadsheets; B11 names an ERP. | What is the main reason production planning is handled separately from the ERP? | Distinguish deliberate working arrangement from a system limitation. Do not ask for planning formulas or individual steps. |
| Services: B03 describes growth; B09 describes inconsistent output quality. | Which aspects of your service would be most important to keep consistent as the organization grows? | Connect growth to quality priorities; leave actual review procedures to employees. |
| Trading: B03 describes market expansion; B15 describes historical data; B22 identifies missing commercial information. | What information about your existing business would most help you evaluate expansion into new markets? | Determine management decision needs; no predictive model or reporting design. |
| Finance: B26 mentions replacing the accounting system; B16 identifies a gap with the current one. | Has the replacement system been selected, or are you still evaluating alternatives? | Affects timing and whether to investigate the existing system. |
| Multi-site operations: A05 describes multiple branches; B05 mentions written procedures. | Do the same documented procedures apply across all locations, or are some arrangements specific to particular sites? | Determines discovery coverage and documentation sampling without probing individual performance. |
| Leadership: B21 describes frequent progress follow-ups; B22 says progress reports exist but must be requested. | Which responsibilities would you most like to be able to monitor without requesting updates from others? | Clarifies which leadership responsibilities matter; avoids asking for integration specifications or promising automated monitoring. |

**Example of a candidate to reject:** A CEO does not know the database engine in B15. “Can you tell us your database table structure and connection details?” is inappropriate; create an IT verification item instead. An answer saying Microsoft 365 is in use is not grounds for asking about every possible connector. Verify actual capability and policy internally.

### Topics to finalize together

- How broad Part C may be when identifying opportunities from combined answers versus resolving known uncertainties.
- What evidence and decision-impact standard a generated question must satisfy; how to rank or eliminate candidates and manage the question cap.
- Whether and when a consultant must approve a generated batch, how to surface its rationale, and what happens when multiple managers' perspectives disagree.
- How to test the generator across a factory, a professional services firm, a trading business, a small business and a department-only engagement. Include a well-functioning company, one with little technical knowledge, and a respondent who skips many answers.
- How to measure usefulness, neutrality, repetition, breadth of insight, appropriateness to respondent, time and factual grounding. Define success before choosing a prompt or model.

## 6. Internal output after onboarding

The system should produce a management discovery profile with traceable claims, not just a summary or a generic list of AI opportunities.

| Profile component | Sources | Use in next stage |
|---|---|---|
| Scope and authority | A01–A06 | Set permitted boundaries, sponsor, relevant sites and management perspectives. |
| Business context and objectives | B01–B04, B10, B28 | Understand operating model, staffing structure, intended outcomes and desired capabilities. |
| Operating concerns and dependencies | B05–B09 | Select role groups and functions for broad discovery; identify available procedures and handoff dependencies. |
| Technology landscape | B11–B17 | Maintain actual app and data registry, hosting, system ownership, access methods and existing exchange gaps. |
| Adoption and implementation experience | B18–B20 | Identify actual use, past outcomes, delivery support and training needs without maturity scores. |
| Leadership opportunity profile | B21–B24 | Identify professional needs tied to the respondent’s role: attention, visibility, decisions and current working methods. |
| Constraints and timing | B25–B28 | Protect restricted information, preserve successful arrangements and avoid investing in systems about to be replaced. |
| Open matters | B29 and any provisional Part C answers | Record relevant remaining questions and their best evidence source. |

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
| 6 | Departments present | A04 scope selection and B04 actual organization structure. |
| 7 | Centralization/approvals | B07 observed dependencies and approving roles; B21 leadership involvement. |
| 8 | Locations | A05. |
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

The brief originally targeted 25–35 minutes for conversation and 10–15 minutes for the form. With 34–35 displayed questions, these are ambitious targets, not guarantees. For conversation, allow about 3–5 minutes for A, about 22–30 minutes for B at an average of roughly 45–60 seconds per item including question and answer, and additional time for any clarifications or Part C. A substantial Part C batch could add 5–10 minutes. Form completion may take around 12–20 minutes when selections are used, and longer if the respondent writes detailed answers or enters many app records. Do not enforce a timer. Pilot Parts A/B first with different business sizes and scopes; measure median and slower completion times, skipped fields, repetition and respondent experience. Shorten or consolidate weak questions before expanding Part C.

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
- Part C remains explicitly provisional and may be disabled while A/B are tested. Its final prompt, selection model, evaluation rubric and approval flow must be discussed separately.

**End of proposed v3.1 specification.**
