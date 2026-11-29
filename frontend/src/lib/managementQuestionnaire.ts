import { ApiRequestError } from './api';

/**
 * Management Discovery v3.2 (docs/MANAGEMENT_DISCOVERY_V32_ARCHITECTURE.md).
 *
 * The question text, options and controls all come from the server, which
 * serves the client's pinned JSON configuration. Nothing here retypes them.
 */

const API_URL = import.meta.env.VITE_API_URL || '';
const BASE = '/api/v1/company/management_questionnaire';

export type AnswerStatus = 'answered' | 'partial' | 'unknown' | 'not_applicable' | 'skipped';

export type MqOption = {
  id: string;
  label: string;
  exclusive: boolean;
  allows_other_text: boolean;
  routing_value?: string;
};

export type Visibility = { scope_mode?: string; selected?: string } | null;

export type MqChoiceGroup = {
  id: string;
  label: string;
  selection_mode: 'single' | 'multi';
  max_selections: number | null;
  options: MqOption[];
  visibility: Visibility;
  help: string | null;
};

export type MqField = {
  id: string;
  label: string;
  type: string;
  required?: boolean;
  options?: string[];
  option_labels?: Record<string, string>;
};

export type MqInput = {
  id: string;
  label: string;
  type: string;
  visibility: Visibility;
  help?: string | null;
  fields?: MqField[];
  default_rows?: number;
  add_another?: boolean;
  required_for_routing?: boolean;
};

export type MqQuestion = {
  id: string;
  title: string;
  section: string;
  progress: { section: 'A' | 'B'; index: number; total: number };
  variant: string;
  wording: string;
  form_label: string;
  transition_text: string | null;
  choice_groups: MqChoiceGroup[];
  thinking_prompts: string[];
  structured_inputs: MqInput[];
  countries: { id: string; label: string }[] | null;
  allow_skip: boolean;
  routing: {
    undecided_action_label: string;
    department_subquestion: string;
    department_name_required: boolean;
  } | null;
  draft: Partial<MqAnswerInput> | null;
  committed: (MqAnswerInput & { answer_id: string; revision: number; status: AnswerStatus }) | null;
  can_go_back: boolean;
};

export type MqSession = {
  id: number;
  questionnaire_version: string;
  revision: number;
  state: 'A_IN_PROGRESS' | 'AWAITING_SCOPE' | 'B_IN_PROGRESS' | 'AB_COMPLETE' | 'SUPERSEDED';
  paused: boolean;
  cursor_question_id: string | null;
  scope: {
    mode: 'COMPANY' | 'DEPARTMENT' | null;
    status: 'confirmed' | 'unconfirmed';
    variant: string;
    departments: { id: string; name: string }[];
    awaiting_reason: string | null;
    authority_status: string;
  };
  answered_question_ids: string[];
};

export type MqState = {
  engine?: string | null;
  available?: boolean;
  session: MqSession | null;
  question: MqQuestion | null;
  scope_changed?: boolean;
};

export type StructuredValues = Record<string, unknown>;

export type MqAnswerInput = {
  raw_answer: string | null;
  selected_option_ids: string[];
  other_text_by_option: Record<string, string>;
  structured_input_values: StructuredValues;
};

async function call<T>(token: string, path: string, init: RequestInit = {}): Promise<T> {
  const res = await fetch(`${API_URL}${BASE}${path}`, {
    ...init,
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
  });
  if (res.status === 204) return undefined as T;
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const body = data as { error?: string; errors?: string[] };
    throw new ApiRequestError(body.errors?.join(' ') || body.error || res.statusText, res.status, data);
  }
  return data as T;
}

const post = <T>(token: string, path: string, body?: unknown) =>
  call<T>(token, path, { method: 'POST', body: body === undefined ? undefined : JSON.stringify(body) });

export const mqApi = {
  show: (token: string) => call<MqState>(token, ''),
  start: (token: string) => post<MqState>(token, '/start'),
  draft: (token: string, questionId: string, draft: Partial<MqAnswerInput> & { scope_confirmed?: boolean }) =>
    call<void>(token, '/draft', { method: 'PUT', body: JSON.stringify({ question_id: questionId, draft }) }),
  commit: (
    token: string,
    body: MqAnswerInput & {
      client_request_id: string;
      question_id: string;
      status: AnswerStatus;
      scope_confirmed?: boolean;
      confirm_scope_change?: boolean;
    }
  ) => post<MqState & { replayed?: boolean }>(token, '/answers', body),
  back: (token: string) => post<MqState>(token, '/back'),
  /** Go to a question already reached (the server refuses anything ahead of the sequence). */
  navigate: (token: string, questionId: string) => post<MqState>(token, '/navigate', { question_id: questionId }),
  pause: (token: string) => post<MqState>(token, '/pause'),
  resume: (token: string) => post<MqState>(token, '/resume'),
};

/** Part A's fixed question IDs (A01–A03), in order; the server still decides the cursor. */
export const PART_A_IDS = ['A01', 'A02', 'A03'] as const;

export type DiscoveryEngine = 'loading' | 'questionnaire' | 'conversation';

const engineCache = new Map<string, Promise<Exclude<DiscoveryEngine, 'loading'>>>();

/**
 * Which leadership-discovery engine this company's engagement uses. Anything
 * unexpected (not the key user, an error) counts as the conversation, so legacy
 * KeyPerson screens and labels stay exactly as they were.
 */
export function discoveryEngine(token: string): Promise<Exclude<DiscoveryEngine, 'loading'>> {
  let pending = engineCache.get(token);
  if (!pending) {
    pending = mqApi
      .show(token)
      .then((s) => (s.engine ? ('questionnaire' as const) : ('conversation' as const)))
      .catch(() => 'conversation' as const);
    engineCache.set(token, pending);
  }
  return pending;
}

/** What v3.2 engagements call this stage, everywhere the client sees it. */
export const MANAGEMENT_DISCOVERY_LABEL = 'Management discovery';

/** Evaluates a configuration visibility predicate against the answer on screen. */
export function isVisible(predicate: Visibility, scopeMode: string | null, selected: string[]): boolean {
  if (!predicate) return true;
  if (predicate.scope_mode !== undefined && predicate.scope_mode !== scopeMode) return false;
  if (predicate.selected !== undefined && !selected.includes(predicate.selected)) return false;
  return true;
}

/** Drops values for controls that are hidden now, so they're never submitted as current. */
export function visibleOnly(question: MqQuestion, answer: MqAnswerInput, scopeMode: string | null): MqAnswerInput {
  const selected = answer.selected_option_ids;
  const hiddenOptions = new Set(
    question.choice_groups
      .filter((g) => !isVisible(g.visibility, scopeMode, selected))
      .flatMap((g) => g.options.map((o) => o.id))
  );
  const keptSelected = selected.filter((id) => !hiddenOptions.has(id));
  const structured: StructuredValues = {};
  for (const input of question.structured_inputs) {
    if (input.id in answer.structured_input_values && isVisible(input.visibility, scopeMode, keptSelected)) {
      structured[input.id] = answer.structured_input_values[input.id];
    }
  }
  const other: Record<string, string> = {};
  for (const [id, text] of Object.entries(answer.other_text_by_option)) {
    if (keptSelected.includes(id) && text.trim()) other[id] = text;
  }
  return { ...answer, selected_option_ids: keptSelected, other_text_by_option: other, structured_input_values: structured };
}

/** Whether the respondent gave anything at all: text, a choice, or a detail. */
export function hasContent(answer: MqAnswerInput): boolean {
  const meaningful = (v: unknown): boolean => {
    if (v === null || v === undefined) return false;
    if (typeof v === 'string') return v.trim().length > 0;
    if (Array.isArray(v)) return v.some(meaningful);
    if (typeof v === 'object') return Object.values(v as object).some(meaningful);
    return true;
  };
  return Boolean(answer.raw_answer?.trim()) || answer.selected_option_ids.length > 0 ||
    meaningful(answer.structured_input_values);
}

export const AWAITING_REASONS: Record<string, string> = {
  skipped: 'You skipped the scope question, so Part B is on hold until the scope is settled.',
  undecided: "You'd like to discuss the scope with Mjadi. Your consultant will be in touch; you can also choose it here.",
  no_mode: 'Choose company-wide or department-level to continue.',
  no_department_name: 'Give the actual name of the department we should assess.',
  duplicate_department: 'The same department is listed twice.',
  unconfirmed: 'Please confirm the scope to continue.',
  authority_pending:
    'This scope goes beyond what was agreed for this engagement, so it needs approval first. Your answers are saved.',
  authority_rejected: "This scope wasn't approved for this engagement. Choose a scope within what was agreed.",
};
