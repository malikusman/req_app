import { useCallback, useEffect, useId, useMemo, useRef, useState } from 'react';
import { AlertTriangle, Check, CheckCircle2, Cloud, CloudOff, Loader2, PauseCircle } from 'lucide-react';
import { Button, Card, ConfirmDialog, ErrorNotice, ProgressBar, Skeleton, Textarea } from '../../../components/ui';
import { ApiRequestError } from '../../../lib/api';
import { cn } from '../../../lib/cn';
import {
  AWAITING_REASONS,
  PART_A_IDS,
  hasContent,
  isVisible,
  mqApi,
  visibleOnly,
  type AnswerStatus,
  type MqAnswerInput,
  type MqQuestion,
  type MqSession,
  type MqState,
} from '../../../lib/managementQuestionnaire';
import { ChoiceGroupView, DisclosureButton, ScopeModeCards, StructuredInputView, SuggestionChips } from './QuestionControls';

const EMPTY: MqAnswerInput = { raw_answer: '', selected_option_ids: [], other_text_by_option: {}, structured_input_values: {} };
const SECTION_NAMES: Record<string, string> = { A: 'About you and the scope', B: 'The business' };

function initialAnswer(q: MqQuestion): MqAnswerInput {
  const source = q.draft ?? q.committed ?? {};
  return {
    raw_answer: source.raw_answer ?? '',
    selected_option_ids: source.selected_option_ids ?? [],
    other_text_by_option: source.other_text_by_option ?? {},
    structured_input_values: source.structured_input_values ?? {},
  };
}

const newRequestId = () =>
  typeof crypto !== 'undefined' && 'randomUUID' in crypto
    ? crypto.randomUUID()
    : `${Date.now()}-${Math.random().toString(16).slice(2)}`;

const timeOf = (d: Date) => d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });

function scopeLabel(session: MqSession) {
  return session.scope.mode === 'COMPANY'
    ? 'Company-wide'
    : `Department-level: ${session.scope.departments.map((d) => d.name).join(', ')}`;
}

/**
 * Part A's three questions as steps. Questions already answered (or current)
 * can be reopened; the server refuses anything ahead of its sequence.
 */
function PartAStepper({
  session,
  currentId,
  onOpen,
  busy,
}: {
  session: MqSession;
  currentId: string | null;
  onOpen: (id: string) => void;
  busy: boolean;
}) {
  return (
    <nav aria-label="Part A questions">
      <ol className="m-0 flex list-none items-center gap-2 p-0">
        {PART_A_IDS.map((id, i) => {
          const done = session.answered_question_ids.includes(id);
          const current = id === currentId;
          const reachable = (done || current) && !current;
          return (
            <li key={id} className="flex flex-1 items-center gap-2">
              <button
                type="button"
                disabled={!reachable || busy}
                aria-current={current ? 'step' : undefined}
                aria-label={`Question ${i + 1} of ${PART_A_IDS.length}${done ? ', answered' : ''}${current ? ', current' : ''}`}
                onClick={() => onOpen(id)}
                className={cn(
                  'flex h-8 w-8 shrink-0 items-center justify-center rounded-full border text-sm font-semibold transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2',
                  current && 'border-primary bg-primary text-primary-foreground',
                  !current && done && 'border-primary bg-primary/10 text-primary hover:bg-primary/20',
                  !current && !done && 'border-border bg-white text-muted-foreground',
                  reachable ? 'cursor-pointer' : 'cursor-default'
                )}
              >
                {done && !current ? <Check className="h-4 w-4" aria-hidden /> : i + 1}
              </button>
              {i < PART_A_IDS.length - 1 && (
                <span aria-hidden className={cn('h-0.5 flex-1 rounded-full', done ? 'bg-primary/60' : 'bg-border')} />
              )}
            </li>
          );
        })}
      </ol>
    </nav>
  );
}

/**
 * The key user's Management Discovery v3.2 questionnaire, Part A (A01–A03).
 * The server decides the order and the scope; this screen shows the question
 * the server says is current and commits answers to it.
 */
export function ManagementQuestionnaire({ token }: { token: string }) {
  const [state, setState] = useState<MqState | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [flash, setFlash] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [actionError, setActionError] = useState<string | null>(null);
  // Once the respondent has moved (saved, gone back, resumed), each new question
  // takes the focus; on first load the page keeps its normal focus order.
  const [moved, setMoved] = useState(false);

  const load = useCallback(async () => {
    setLoadError(null);
    try {
      setState(await mqApi.show(token));
    } catch (e) {
      setLoadError(e instanceof Error ? e.message : 'Could not load the questionnaire.');
    }
  }, [token]);

  useEffect(() => {
    void load();
  }, [load]);

  useEffect(() => {
    if (!flash) return;
    const t = window.setTimeout(() => setFlash(null), 4000);
    return () => window.clearTimeout(t);
  }, [flash]);

  if (loadError) return <ErrorNotice message={loadError} onRetry={load} />;
  if (!state) return <Skeleton variant="card" />;

  const run = async (action: () => Promise<MqState>, message?: string) => {
    setBusy(true);
    setActionError(null);
    try {
      setState(await action());
      setMoved(true);
      if (message) setFlash(message);
    } catch (e) {
      setActionError(e instanceof Error ? e.message : 'Something went wrong. Try again.');
    } finally {
      setBusy(false);
    }
  };

  const errorLine = actionError && <ErrorNotice message={actionError} />;

  if (!state.session) {
    return (
      <Card className="space-y-5 p-6 sm:p-8">
        <div className="space-y-2">
          <p className="m-0 text-xs font-semibold uppercase tracking-wide text-primary">Part A · 3 questions</p>
          <h2 className="m-0 text-xl font-semibold text-foreground">Tell us about you and your organization</h2>
          <p className="m-0 max-w-prose text-sm leading-relaxed text-muted-foreground">
            One question at a time: about you, your organization, and what the assessment should cover. Write as much or
            as little as you like; the options beside each question are optional. You can go back, or save and come back
            later.
          </p>
        </div>
        {errorLine}
        {state.available ? (
          <Button loading={busy} onClick={() => run(() => mqApi.start(token))}>
            Start
          </Button>
        ) : (
          <p className="m-0 text-sm text-muted-foreground">This opens once onboarding has been handed over.</p>
        )}
      </Card>
    );
  }

  const { session } = state;
  const cursorIndex = session.cursor_question_id ? PART_A_IDS.indexOf(session.cursor_question_id as (typeof PART_A_IDS)[number]) : -1;

  if (session.paused) {
    return (
      <Card className="space-y-5 p-6 sm:p-8">
        <div className="flex items-center gap-3">
          <PauseCircle className="h-7 w-7 text-primary" aria-hidden />
          <h2 className="m-0 text-xl font-semibold text-foreground">Saved and paused</h2>
        </div>
        <p className="m-0 text-sm text-muted-foreground">
          Everything is saved. Carry on whenever you're ready
          {cursorIndex >= 0 ? ` — you'll pick up at question ${cursorIndex + 1} of ${PART_A_IDS.length}.` : '.'}
        </p>
        {errorLine}
        <Button loading={busy} onClick={() => run(() => mqApi.resume(token))}>
          Resume
        </Button>
      </Card>
    );
  }

  const openQuestion = (id: string) => run(() => mqApi.navigate(token, id));

  // Part B screens aren't built yet: once the cursor is in Part B, say Part A is
  // done. Going Back from here lands on A03 again, which renders as a question.
  if (session.state === 'AB_COMPLETE' || (session.state === 'B_IN_PROGRESS' && state.question?.progress.section === 'B')) {
    return (
      <div className="space-y-4">
        {flash && <SavedFlash text={flash} />}
        <Card className="space-y-6 p-6 sm:p-8">
          <PartAStepper session={session} currentId={null} onOpen={openQuestion} busy={busy} />
          <div className="flex items-center gap-3">
            <CheckCircle2 className="h-7 w-7 text-primary" aria-hidden />
            <h2 className="m-0 text-xl font-semibold text-foreground">Part A is complete</h2>
          </div>
          <dl className="m-0 grid gap-3 rounded-xl border border-border bg-muted/30 p-4 text-sm sm:grid-cols-[auto_1fr] sm:gap-x-6">
            <dt className="font-medium text-muted-foreground">Questions answered</dt>
            <dd className="m-0 text-foreground">
              {PART_A_IDS.filter((id) => session.answered_question_ids.includes(id)).length} of {PART_A_IDS.length}
            </dd>
            <dt className="font-medium text-muted-foreground">Scope</dt>
            <dd className="m-0 text-foreground">
              <span data-testid="mq-confirmed-scope">
                Assessment scope: <strong>{scopeLabel(session)}</strong>
              </span>
            </dd>
          </dl>
          {state.question?.transition_text && (
            <p className="m-0 max-w-prose text-sm leading-relaxed text-foreground">{state.question.transition_text}</p>
          )}
          <p className="m-0 max-w-prose text-sm text-muted-foreground">
            The next part of the questionnaire ({state.question?.progress.total ?? 30} questions) isn't open here yet.
            Your answers are saved.
          </p>
          {errorLine}
          <div className="flex flex-wrap gap-2">
            <Button variant="secondary" disabled={busy} onClick={() => run(() => mqApi.back(token))}>
              Back to the scope
            </Button>
            <Button variant="ghost" disabled={busy} onClick={() => openQuestion('A01')}>
              Review from question 1
            </Button>
          </div>
        </Card>
      </div>
    );
  }

  if (!state.question) return null;
  return (
    <QuestionScreen
      key={`${session.id}-${state.question.id}-${state.question.committed?.revision ?? 0}`}
      token={token}
      state={state}
      flash={flash}
      focusOnMount={moved}
      onState={(s, message) => {
        setState(s);
        setMoved(true);
        if (message) setFlash(message);
      }}
    />
  );
}

function SavedFlash({ text }: { text: string }) {
  return (
    <p
      role="status"
      className="m-0 inline-flex items-center gap-2 rounded-full bg-primary/10 px-3 py-1.5 text-sm font-medium text-primary"
    >
      <CheckCircle2 className="h-4 w-4" aria-hidden />
      {text}
    </p>
  );
}

type DraftStatus = { kind: 'idle' } | { kind: 'saving' } | { kind: 'saved'; at: Date } | { kind: 'error' };

function DraftIndicator({ status }: { status: DraftStatus }) {
  const content =
    status.kind === 'saving' ? (
      <>
        <Loader2 className="h-3.5 w-3.5 animate-spin" aria-hidden /> Saving draft…
      </>
    ) : status.kind === 'saved' ? (
      <>
        <Cloud className="h-3.5 w-3.5" aria-hidden /> Draft saved {timeOf(status.at)}
      </>
    ) : status.kind === 'error' ? (
      <>
        <CloudOff className="h-3.5 w-3.5" aria-hidden /> Draft not saved — check your connection
      </>
    ) : null;
  return (
    <span
      aria-live="polite"
      className={cn(
        'inline-flex min-h-5 items-center gap-1.5 text-xs',
        status.kind === 'error' ? 'text-status-error' : 'text-muted-foreground'
      )}
    >
      {content}
    </span>
  );
}

function QuestionScreen({
  token,
  state,
  flash,
  focusOnMount,
  onState,
}: {
  token: string;
  state: MqState;
  flash: string | null;
  focusOnMount: boolean;
  onState: (s: MqState, message?: string) => void;
}) {
  const question = state.question!;
  const session = state.session!;
  const isScopeQuestion = question.routing !== null;
  const [answer, setAnswer] = useState<MqAnswerInput>(() => initialAnswer(question));
  const [confirmed, setConfirmed] = useState(false);
  const [errors, setErrors] = useState<string[]>([]);
  const [notice, setNotice] = useState<Record<string, string | null>>({});
  const [busy, setBusy] = useState<string | null>(null);
  // The status whose commit needs a scope-change confirmation, if any.
  const [askScopeChange, setAskScopeChange] = useState<AnswerStatus | null>(null);
  const [draftStatus, setDraftStatus] = useState<DraftStatus>({ kind: 'idle' });
  const [notesOpen, setNotesOpen] = useState(() => Boolean(initialAnswer(question).structured_input_values.scope_notes));
  const requestId = useRef<string | null>(null);
  const dirty = useRef(false);
  // Draft saves go one at a time: two at once for the same question would race
  // on the server. Leaving or committing waits for the last one first.
  const draftTimer = useRef<number | undefined>(undefined);
  const draftChain = useRef<Promise<unknown>>(Promise.resolve());
  const heading = useRef<HTMLHeadingElement>(null);
  const notesId = useId();

  // A new question takes the focus, so keyboard and screen-reader users start
  // from its wording rather than wherever the last button was.
  useEffect(() => {
    if (focusOnMount) heading.current?.focus();
    // Only when this question first appears.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const modeGroup = question.choice_groups.find((g) => g.options.some((o) => o.routing_value));
  const departmentGroup = isScopeQuestion ? question.choice_groups.find((g) => g !== modeGroup) : undefined;
  const scopeMode = useMemo(() => {
    if (!isScopeQuestion) return session.scope.mode;
    const chosen = modeGroup?.options.find((o) => answer.selected_option_ids.includes(o.id));
    return chosen?.routing_value ?? null;
  }, [isScopeQuestion, modeGroup, answer.selected_option_ids, session.scope.mode]);

  const current = useMemo(() => visibleOnly(question, answer, scopeMode), [question, answer, scopeMode]);

  const saveDraft = useCallback(
    (payload: MqAnswerInput) => {
      const next = draftChain.current.then(() => mqApi.draft(token, question.id, payload));
      draftChain.current = next.catch(() => undefined);
      return next;
    },
    [token, question.id]
  );

  // Autosave a draft shortly after each change. A draft is never an answer.
  useEffect(() => {
    if (!dirty.current) return;
    draftTimer.current = window.setTimeout(() => {
      draftTimer.current = undefined;
      setDraftStatus({ kind: 'saving' });
      saveDraft(current)
        .then(() => setDraftStatus({ kind: 'saved', at: new Date() }))
        .catch(() => setDraftStatus({ kind: 'error' }));
    }, 800);
    return () => window.clearTimeout(draftTimer.current);
  }, [current, saveDraft]);

  /** Cancels a pending autosave and waits for any draft already on its way. */
  const settleDrafts = async () => {
    window.clearTimeout(draftTimer.current);
    draftTimer.current = undefined;
    await draftChain.current;
  };

  const change = (next: MqAnswerInput) => {
    dirty.current = true;
    requestId.current = null;
    setErrors([]);
    setAnswer(next);
  };

  const toggle = (groupId: string, optionId: string) => {
    const group = question.choice_groups.find((g) => g.id === groupId)!;
    const option = group.options.find((o) => o.id === optionId)!;
    const inGroup = new Set(group.options.map((o) => o.id));
    let selected = [...answer.selected_option_ids];
    let message: string | null = null;
    const removing = selected.includes(optionId);
    if (removing) {
      selected = selected.filter((id) => id !== optionId);
    } else if (group.selection_mode === 'single') {
      selected = [...selected.filter((id) => !inGroup.has(id)), optionId];
    } else if (option.exclusive) {
      const others = selected.filter((id) => inGroup.has(id));
      if (others.length) message = `“${option.label}” can't be combined with other choices here, so they were cleared.`;
      selected = [...selected.filter((id) => !inGroup.has(id)), optionId];
    } else {
      const exclusive = group.options.filter((o) => o.exclusive && selected.includes(o.id));
      if (exclusive.length) message = `“${exclusive[0].label}” was cleared.`;
      selected = [...selected.filter((id) => !exclusive.some((o) => o.id === id)), optionId];
    }
    setNotice({ ...notice, [groupId]: message });

    // A department suggestion only fills an editable name; it never confirms one.
    // Unticking it removes the name only if it was left exactly as suggested.
    let structured = answer.structured_input_values;
    if (isScopeQuestion && groupId === departmentGroup?.id && !option.allows_other_text) {
      const rows = ((structured.selected_functions as Record<string, unknown>[]) ?? []).filter((r) =>
        Object.values(r).some((v) => String(v ?? '').trim())
      );
      if (!removing && !rows.some((r) => String(r.name ?? '').toLowerCase() === option.label.toLowerCase())) {
        structured = { ...structured, selected_functions: [...rows, { name: option.label }] };
      } else if (removing) {
        const kept = rows.filter((r) => !(r.name === option.label && !r.parent_unit && !r.boundary_note));
        structured = { ...structured, selected_functions: kept };
      }
      setConfirmed(false);
    }
    if (isScopeQuestion && groupId === modeGroup?.id) setConfirmed(false);
    change({ ...answer, selected_option_ids: selected, structured_input_values: structured });
  };

  const handle = async (label: string, action: () => Promise<MqState>, message?: string, status?: AnswerStatus) => {
    setBusy(label);
    setErrors([]);
    try {
      onState(await action(), message);
    } catch (e) {
      if (e instanceof ApiRequestError && (e.body as { code?: string })?.code === 'scope_change_requires_confirmation') {
        setAskScopeChange(status ?? 'answered');
      } else if (e instanceof ApiRequestError && e.status === 422) {
        setErrors((e.body as { errors?: string[] }).errors ?? [e.message]);
        requestId.current = null;
      } else {
        // Network or server trouble: keep the same request ID, so trying again can't save twice.
        setErrors([e instanceof Error ? e.message : 'Something went wrong. Try again.']);
      }
    } finally {
      setBusy(null);
    }
  };

  const commit = (status: AnswerStatus, extra: { confirm_scope_change?: boolean } = {}) => {
    requestId.current ??= newRequestId();
    const body =
      status === 'skipped'
        ? { ...EMPTY, raw_answer: null }
        : { ...current, raw_answer: current.raw_answer?.trim() ? current.raw_answer : null };
    const message = status === 'skipped' ? 'Question skipped' : 'Answer saved';
    return handle(
      status,
      async () => {
        await settleDrafts();
        return mqApi.commit(token, {
          ...body,
          client_request_id: requestId.current!,
          question_id: question.id,
          status,
          scope_confirmed: isScopeQuestion ? confirmed : undefined,
          ...extra,
        });
      },
      message,
      status
    );
  };

  const saveAndNext = () => {
    if (!hasContent(current)) {
      setErrors(['Write an answer or choose an option, or use Skip.']);
      return;
    }
    void commit('answered');
  };

  const skip = () => {
    if (hasContent(current)) {
      setErrors(['Clear your answer to skip this question, or use Save & next to keep it.']);
      return;
    }
    void commit('skipped');
  };

  // Leaving the question saves what's typed as a draft first, so nothing is lost.
  const leave = (label: string, action: () => Promise<MqState>) =>
    handle(label, async () => {
      await settleDrafts();
      if (dirty.current) await saveDraft(current);
      return action();
    });

  const departmentNames = ((current.structured_input_values.selected_functions as { name?: string }[]) ?? [])
    .map((r) => (r.name ?? '').trim())
    .filter(Boolean);
  const scopeSummary =
    scopeMode === 'COMPANY'
      ? 'Company-wide assessment'
      : scopeMode === 'DEPARTMENT' && departmentNames.length
        ? `Department-level assessment: ${departmentNames.join(', ')}`
        : null;

  const visibleGroups = question.choice_groups.filter((g) => isVisible(g.visibility, scopeMode, answer.selected_option_ids));
  const visibleInputs = question.structured_inputs.filter((i) => isVisible(i.visibility, scopeMode, answer.selected_option_ids));
  const pct = Math.round(((question.progress.index - 1) / question.progress.total) * 100);
  const isPartA = question.progress.section === 'A';
  const setStructured = (id: string, value: unknown) =>
    change({ ...answer, structured_input_values: { ...answer.structured_input_values, [id]: value } });

  const answerBox = (
    <Textarea
      label="Your answer"
      aria-describedby="mq-question"
      placeholder={isScopeQuestion ? 'Optional — anything about the scope, in your own words.' : 'Type freely — as much or as little as you like.'}
      value={answer.raw_answer ?? ''}
      maxLength={8000}
      className={isScopeQuestion ? 'min-h-[88px]' : 'min-h-[160px]'}
      onChange={(e) => change({ ...answer, raw_answer: e.target.value })}
    />
  );

  return (
    <div className="space-y-4">
      {flash && <SavedFlash text={flash} />}
      <Card padding={false} className="overflow-hidden">
        <header className="space-y-4 border-b border-border px-5 py-5 sm:px-8">
          {isPartA && (
            <PartAStepper
              session={session}
              currentId={question.id}
              busy={!!busy}
              onOpen={(id) => void leave('navigate', () => mqApi.navigate(token, id))}
            />
          )}
          <div className="space-y-2">
            <div className="flex flex-wrap items-center justify-between gap-2 text-xs font-semibold uppercase tracking-wide text-muted-foreground">
              <span>
                Part {question.progress.section} · {SECTION_NAMES[question.progress.section]}
              </span>
              <span data-testid="mq-progress">
                Question {question.progress.index} of {question.progress.total}
              </span>
            </div>
            {!isPartA && <ProgressBar value={pct} size="sm" />}
          </div>
        </header>

        <div className="space-y-7 px-5 py-6 sm:px-8 sm:py-8">
          {session.state === 'AWAITING_SCOPE' && session.scope.awaiting_reason && (
            <div
              role="status"
              className="flex items-start gap-3 rounded-lg border border-amber-300 bg-amber-50 p-3 text-sm text-amber-900"
            >
              <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden />
              <span>{AWAITING_REASONS[session.scope.awaiting_reason] ?? 'The scope needs settling before we continue.'}</span>
            </div>
          )}

          <div className="space-y-2">
            <p className="m-0 text-sm font-medium text-primary">{question.form_label}</p>
            <h2
              ref={heading}
              tabIndex={-1}
              id="mq-question"
              className="m-0 max-w-3xl text-xl font-semibold leading-snug text-foreground focus:outline-none sm:text-2xl"
            >
              {question.wording}
            </h2>
          </div>

          {isScopeQuestion ? (
            <div className="space-y-7">
              {modeGroup && (
                <ScopeModeCards group={modeGroup} selected={answer.selected_option_ids} onSelect={(id) => toggle(modeGroup.id, id)} />
              )}

              {scopeMode === 'DEPARTMENT' && (
                <section aria-labelledby="mq-dept-q" className="space-y-5 rounded-xl border border-border bg-muted/30 p-4 sm:p-5">
                  <h3 id="mq-dept-q" className="m-0 text-base font-semibold text-foreground">
                    {question.routing!.department_subquestion}
                  </h3>
                  {departmentGroup && isVisible(departmentGroup.visibility, scopeMode, answer.selected_option_ids) && (
                    <SuggestionChips
                      group={departmentGroup}
                      selected={answer.selected_option_ids}
                      other={answer.other_text_by_option}
                      onToggle={(id) => toggle(departmentGroup.id, id)}
                      onOther={(id, text) =>
                        change({ ...answer, other_text_by_option: { ...answer.other_text_by_option, [id]: text } })
                      }
                    />
                  )}
                  {visibleInputs
                    .filter((i) => i.type === 'record_list')
                    .map((input) => (
                      <StructuredInputView
                        key={input.id}
                        input={input}
                        values={answer.structured_input_values}
                        countries={question.countries}
                        addLabel="Add another department"
                        onChange={(id, value) => {
                          setConfirmed(false);
                          setStructured(id, value);
                        }}
                      />
                    ))}
                  {departmentNames.length === 0 && (
                    <p className="m-0 text-sm text-muted-foreground">Enter the actual name of the department to continue.</p>
                  )}
                </section>
              )}

              {answerBox}

              {visibleInputs
                .filter((i) => i.type !== 'record_list')
                .map((input) => {
                  const open = notesOpen || Boolean(answer.structured_input_values[input.id]);
                  return (
                    <div key={input.id} className="space-y-3">
                      <DisclosureButton open={open} controls={notesId} onToggle={() => setNotesOpen(!open)}>
                        {open ? `Hide ${input.label.toLowerCase()}` : `Add ${input.label.toLowerCase()} (optional)`}
                      </DisclosureButton>
                      <div id={notesId} hidden={!open}>
                        <StructuredInputView
                          input={input}
                          values={answer.structured_input_values}
                          countries={question.countries}
                          onChange={setStructured}
                        />
                      </div>
                    </div>
                  );
                })}

              {scopeSummary && (
                <div className="space-y-2 rounded-xl border-2 border-primary/30 bg-primary/5 p-4">
                  <p className="m-0 text-sm font-semibold text-foreground">Review your scope</p>
                  <label className="flex cursor-pointer items-start gap-3 rounded-md text-sm text-foreground focus-within:ring-2 focus-within:ring-ring focus-within:ring-offset-2">
                    <input
                      type="checkbox"
                      className="mt-0.5 h-4 w-4 shrink-0 accent-[hsl(var(--primary))]"
                      checked={confirmed}
                      onChange={(e) => {
                        requestId.current = null;
                        setConfirmed(e.target.checked);
                      }}
                    />
                    <span>
                      I confirm the scope: <strong>{scopeSummary}</strong>
                    </span>
                  </label>
                </div>
              )}
            </div>
          ) : (
            <div
              className={cn(
                'grid gap-8',
                visibleGroups.length > 0 && 'lg:grid-cols-[minmax(0,1fr)_minmax(260px,340px)]'
              )}
            >
              <div className="min-w-0 space-y-6">
                {answerBox}
                {visibleInputs.length > 0 && (
                  <section aria-labelledby="mq-details" className="space-y-4 border-t border-border pt-5">
                    <div>
                      <h3 id="mq-details" className="m-0 text-sm font-semibold text-foreground">
                        Optional details
                      </h3>
                      <p className="m-0 mt-1 text-xs text-muted-foreground">Fill in any that help. Leave the rest blank.</p>
                    </div>
                    <div className="grid gap-4 sm:grid-cols-2">
                      {visibleInputs.map((input) => (
                        <div
                          key={input.id}
                          className={cn(['text_list', 'record_list'].includes(input.type) && 'sm:col-span-2')}
                        >
                          <StructuredInputView
                            input={input}
                            values={answer.structured_input_values}
                            countries={question.countries}
                            onChange={setStructured}
                          />
                        </div>
                      ))}
                    </div>
                  </section>
                )}
              </div>

              {visibleGroups.length > 0 && (
                <aside
                  className="min-w-0 space-y-5 rounded-xl bg-muted/30 p-4 lg:sticky lg:top-4 lg:self-start"
                  aria-label="Optional selections"
                >
                  {visibleGroups.map((group) => (
                    <ChoiceGroupView
                      key={group.id}
                      group={group}
                      selected={answer.selected_option_ids}
                      other={answer.other_text_by_option}
                      notice={notice[group.id]}
                      onToggle={(optionId) => toggle(group.id, optionId)}
                      onOther={(optionId, text) =>
                        change({ ...answer, other_text_by_option: { ...answer.other_text_by_option, [optionId]: text } })
                      }
                    />
                  ))}
                </aside>
              )}
            </div>
          )}

          {errors.length > 0 && (
            <ul role="alert" className="m-0 list-disc space-y-1 rounded-lg bg-status-errorBg/40 py-3 pl-8 pr-3 text-sm text-status-error">
              {errors.map((e) => (
                <li key={e}>{e}</li>
              ))}
            </ul>
          )}
        </div>

        <footer className="flex flex-col gap-3 border-t border-border bg-muted/20 px-5 py-4 sm:flex-row sm:items-center sm:justify-between sm:px-8">
          <div className="flex flex-wrap items-center gap-2">
            {question.can_go_back && (
              <Button variant="ghost" disabled={!!busy} onClick={() => void leave('back', () => mqApi.back(token))}>
                Back
              </Button>
            )}
            <Button
              variant="secondary"
              loading={busy === 'pause'}
              disabled={!!busy}
              onClick={() => void leave('pause', () => mqApi.pause(token))}
            >
              Save &amp; pause
            </Button>
            <DraftIndicator status={draftStatus} />
          </div>
          <div className="flex flex-col-reverse gap-2 sm:flex-row sm:flex-wrap sm:items-center sm:justify-end">
            {question.allow_skip && (
              <Button variant="ghost" loading={busy === 'skipped'} disabled={!!busy} onClick={skip}>
                Skip
              </Button>
            )}
            {isScopeQuestion && (
              <Button variant="ghost" loading={busy === 'unknown'} disabled={!!busy} onClick={() => void commit('unknown')}>
                {question.routing!.undecided_action_label}
              </Button>
            )}
            <Button
              className="w-full sm:w-auto"
              loading={busy === 'answered'}
              disabled={!!busy || (isScopeQuestion && !!scopeSummary && !confirmed)}
              onClick={saveAndNext}
            >
              Save &amp; next
            </Button>
          </div>
        </footer>
      </Card>

      <ConfirmDialog
        open={askScopeChange !== null}
        title="Change the assessment scope?"
        description="Part B has started with the earlier scope. Changing it starts a new set of answers for the new scope; the earlier answers are kept, not copied."
        confirmLabel="Change scope"
        onClose={() => setAskScopeChange(null)}
        onConfirm={() => {
          const status = askScopeChange ?? 'answered';
          setAskScopeChange(null);
          void commit(status, { confirm_scope_change: true });
        }}
      />
    </div>
  );
}
