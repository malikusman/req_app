import { useId, useState, type ReactNode } from 'react';
import { Building2, ChevronDown, Layers, Plus, X } from 'lucide-react';
import { Input } from '../../../components/ui';
import { cn } from '../../../lib/cn';
import {
  isVisible,
  type MqChoiceGroup,
  type MqField,
  type MqInput,
  type MqOption,
  type StructuredValues,
} from '../../../lib/managementQuestionnaire';

/**
 * Controls rendered from the configuration: choice groups and structured
 * inputs. Labels come from the configuration, never underscore codes, and
 * nothing is preselected. Native inputs are kept (and visible) so keyboard,
 * screen readers and focus behave as the browser expects.
 */

const FIELD_CLASS =
  'h-10 w-full min-w-0 rounded-button border border-border bg-white px-3 text-sm text-foreground placeholder:text-muted-foreground transition-colors focus:border-accent focus:outline-none focus:ring-2 focus:ring-accent-muted';

/** Focus ring for a card that wraps a native input. */
const CARD_FOCUS = 'focus-within:ring-2 focus-within:ring-ring focus-within:ring-offset-2 focus-within:ring-offset-background';

/** A text button that shows or hides optional fields (progressive disclosure). */
export function DisclosureButton({
  open,
  onToggle,
  controls,
  children,
}: {
  open: boolean;
  onToggle: () => void;
  controls: string;
  children: ReactNode;
}) {
  return (
    <button
      type="button"
      aria-expanded={open}
      aria-controls={controls}
      onClick={onToggle}
      className="inline-flex items-center gap-1.5 rounded-md text-sm font-medium text-primary hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2"
    >
      <ChevronDown className={cn('h-4 w-4 transition-transform', open && 'rotate-180')} aria-hidden />
      {children}
    </button>
  );
}

function OptionalTag({ text = 'Optional' }: { text?: string }) {
  return <span className="ml-2 text-xs font-normal text-muted-foreground">{text}</span>;
}

export function ChoiceGroupView({
  group,
  selected,
  other,
  onToggle,
  onOther,
  notice,
}: {
  group: MqChoiceGroup;
  selected: string[];
  other: Record<string, string>;
  onToggle: (optionId: string) => void;
  onOther: (optionId: string, text: string) => void;
  notice?: string | null;
}) {
  const single = group.selection_mode === 'single';
  const chosen = group.options.filter((o) => selected.includes(o.id)).length;
  const atCap = group.max_selections !== null && chosen >= group.max_selections;
  const helpId = useId();

  return (
    <fieldset className="min-w-0 space-y-2.5" data-group={group.id} aria-describedby={group.help ? helpId : undefined}>
      <legend className="mb-1 text-sm font-semibold text-foreground">
        {group.label}
        <OptionalTag text={group.max_selections ? `Optional · up to ${group.max_selections}` : 'Optional'} />
      </legend>
      {group.help && (
        <p id={helpId} className="m-0 text-xs text-muted-foreground">
          {group.help}
        </p>
      )}
      <div className="grid gap-2">
        {group.options.map((option) => {
          const active = selected.includes(option.id);
          const disabled = !active && atCap && !single;
          return (
            <div key={option.id} className="space-y-1.5">
              <label
                className={cn(
                  'flex min-h-11 cursor-pointer items-center gap-3 rounded-lg border px-3 py-2 text-sm transition-colors',
                  CARD_FOCUS,
                  active
                    ? 'border-primary bg-primary/10 text-foreground'
                    : 'border-border bg-white text-foreground/80 hover:border-primary/40 hover:bg-muted/40',
                  disabled && 'cursor-not-allowed opacity-50'
                )}
              >
                <input
                  type={single ? 'radio' : 'checkbox'}
                  name={group.id}
                  checked={active}
                  disabled={disabled}
                  onChange={() => onToggle(option.id)}
                  className="h-4 w-4 shrink-0 accent-[hsl(var(--primary))]"
                />
                <span>{option.label}</span>
              </label>
              {active && option.allows_other_text && (
                <Input
                  aria-label={`${option.label}: details`}
                  placeholder="Add detail (optional)"
                  value={other[option.id] ?? ''}
                  maxLength={500}
                  onChange={(e) => onOther(option.id, e.target.value)}
                />
              )}
            </div>
          );
        })}
      </div>
      {notice && (
        <p role="status" className="m-0 text-xs text-muted-foreground">
          {notice}
        </p>
      )}
    </fieldset>
  );
}

/**
 * The scope gate's two modes (A03.mode) as large selection cards. Native radios
 * in one group, so arrow keys move between them. The labels are the configured
 * option labels; the icons only help tell them apart.
 */
export function ScopeModeCards({
  group,
  selected,
  onSelect,
}: {
  group: MqChoiceGroup;
  selected: string[];
  onSelect: (optionId: string) => void;
}) {
  const icons: Record<string, ReactNode> = {
    COMPANY: <Building2 className="h-5 w-5" aria-hidden />,
    DEPARTMENT: <Layers className="h-5 w-5" aria-hidden />,
  };
  return (
    <fieldset className="min-w-0" data-group={group.id}>
      <legend className="mb-3 text-sm font-semibold text-foreground">
        {group.label}
        <span className="ml-2 text-xs font-normal text-muted-foreground">Choose one to continue</span>
      </legend>
      <div className="grid gap-3 sm:grid-cols-2">
        {group.options.map((option: MqOption) => {
          const active = selected.includes(option.id);
          return (
            <label
              key={option.id}
              className={cn(
                'flex min-h-16 cursor-pointer items-center gap-3 rounded-xl border-2 bg-white px-4 py-3 text-base font-medium transition-colors',
                CARD_FOCUS,
                active ? 'border-primary bg-primary/10 text-foreground' : 'border-border text-foreground/85 hover:border-primary/40'
              )}
            >
              <input
                type="radio"
                name={group.id}
                checked={active}
                onChange={() => onSelect(option.id)}
                className="h-4 w-4 shrink-0 accent-[hsl(var(--primary))]"
              />
              <span className={cn('rounded-lg p-2', active ? 'bg-primary text-primary-foreground' : 'bg-muted text-muted-foreground')}>
                {icons[option.routing_value ?? ''] ?? null}
              </span>
              <span>{option.label}</span>
            </label>
          );
        })}
      </div>
    </fieldset>
  );
}

/**
 * Department suggestions as compact chips. Ticking one only fills an editable
 * department name; the respondent still confirms the scope.
 */
export function SuggestionChips({
  group,
  selected,
  other,
  onToggle,
  onOther,
}: {
  group: MqChoiceGroup;
  selected: string[];
  other: Record<string, string>;
  onToggle: (optionId: string) => void;
  onOther: (optionId: string, text: string) => void;
}) {
  const helpId = useId();
  const otherOption = group.options.find((o) => o.allows_other_text && selected.includes(o.id));
  return (
    <fieldset className="min-w-0 space-y-2.5" data-group={group.id} aria-describedby={group.help ? helpId : undefined}>
      <legend className="mb-1 text-sm font-semibold text-foreground">
        {group.label}
        <OptionalTag />
      </legend>
      {group.help && (
        <p id={helpId} className="m-0 text-xs text-muted-foreground">
          {group.help}
        </p>
      )}
      <div className="flex flex-wrap gap-2">
        {group.options.map((option) => {
          const active = selected.includes(option.id);
          return (
            <label
              key={option.id}
              className={cn(
                'inline-flex min-h-9 cursor-pointer items-center gap-2 rounded-full border px-3 py-1.5 text-sm transition-colors',
                CARD_FOCUS,
                active ? 'border-primary bg-primary/10 text-foreground' : 'border-border bg-white text-foreground/80 hover:border-primary/40'
              )}
            >
              <input
                type="checkbox"
                checked={active}
                onChange={() => onToggle(option.id)}
                className="h-3.5 w-3.5 shrink-0 accent-[hsl(var(--primary))]"
              />
              {option.label}
            </label>
          );
        })}
      </div>
      {otherOption && (
        <Input
          aria-label={`${otherOption.label}: details`}
          placeholder="Add detail (optional)"
          value={other[otherOption.id] ?? ''}
          maxLength={500}
          onChange={(e) => onOther(otherOption.id, e.target.value)}
        />
      )}
    </fieldset>
  );
}

function TextListInput({
  label,
  value,
  onChange,
}: {
  label: string;
  value: string[];
  onChange: (v: string[]) => void;
}) {
  const [entry, setEntry] = useState('');
  const id = useId();
  const add = () => {
    const v = entry.trim();
    if (!v) return;
    onChange([...value, v]);
    setEntry('');
  };
  return (
    <div className="min-w-0 space-y-2">
      <label htmlFor={id} className="text-sm font-medium text-foreground">
        {label}
      </label>
      {value.length > 0 && (
        <ul className="m-0 flex list-none flex-wrap gap-2 p-0" aria-label={`${label}: added`}>
          {value.map((item, i) => (
            <li key={`${item}-${i}`} className="flex items-center gap-1 rounded-full bg-muted px-3 py-1 text-sm">
              {item}
              <button
                type="button"
                aria-label={`Remove ${item}`}
                onClick={() => onChange(value.filter((_, j) => j !== i))}
                className="rounded-full p-0.5 text-muted-foreground hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
              >
                <X className="h-3.5 w-3.5" />
              </button>
            </li>
          ))}
        </ul>
      )}
      <div className="flex gap-2">
        <input
          id={id}
          value={entry}
          onChange={(e) => setEntry(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === 'Enter') {
              e.preventDefault();
              add();
            }
          }}
          placeholder="Type and press Enter"
          className={FIELD_CLASS}
        />
        <button
          type="button"
          onClick={add}
          className="shrink-0 rounded-button border border-border bg-white px-3 text-sm text-foreground hover:bg-muted/50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
        >
          Add
        </button>
      </div>
    </div>
  );
}

function CountrySelect({
  label,
  value,
  countries,
  onChange,
}: {
  label: string;
  value: string;
  countries: { id: string; label: string }[];
  onChange: (v: string | null) => void;
}) {
  const id = useId();
  return (
    <div className="flex min-w-0 flex-col gap-1.5">
      <label htmlFor={id} className="text-sm font-medium text-foreground">
        {label}
      </label>
      <input
        id={id}
        list={`${id}-list`}
        defaultValue={countries.find((c) => c.id === value)?.label ?? ''}
        placeholder="Search for a country, or leave blank"
        onChange={(e) => {
          const match = countries.find((c) => c.label.toLowerCase() === e.target.value.trim().toLowerCase());
          onChange(match ? match.id : null);
        }}
        className={FIELD_CLASS}
      />
      <datalist id={`${id}-list`}>
        {countries.map((c) => (
          <option key={c.id} value={c.label} />
        ))}
      </datalist>
    </div>
  );
}

type Row = Record<string, unknown>;

const filled = (v: unknown) => v !== null && v !== undefined && String(v).trim() !== '';

/**
 * Repeatable records. Required fields are always shown; optional ones sit
 * behind a disclosure per row (opened automatically when they hold a value).
 */
function RecordListInput({
  input,
  rows,
  onChange,
  addLabel,
}: {
  input: MqInput;
  rows: Row[];
  onChange: (rows: Row[]) => void;
  addLabel?: string;
}) {
  const fields = (input.fields ?? []).filter((f) => ['text', 'integer'].includes(f.type));
  const required = fields.filter((f) => f.required);
  const optional = required.length ? fields.filter((f) => !f.required) : [];
  const always = required.length ? required : fields;
  const shown: Row[] = rows.length ? rows : Array.from({ length: input.default_rows ?? 0 }, (): Row => ({}));
  const [opened, setOpened] = useState<Record<number, boolean>>({});
  const baseId = useId();

  const update = (i: number, field: MqField, v: string) => {
    const typed = field.type === 'integer' ? (v.trim() === '' || Number.isNaN(Number(v)) ? null : Math.trunc(Number(v))) : v;
    onChange(shown.map((r, j) => (j === i ? { ...r, [field.id]: typed } : r)));
  };

  const fieldInput = (row: Row, i: number, field: MqField) => (
    <Input
      key={field.id}
      // "Parent unit (if relevant)" already says it's optional; don't say it twice.
      label={field.required || /\(.*\)/.test(field.label) ? field.label : `${field.label} (optional)`}
      value={String(row[field.id] ?? '')}
      inputMode={field.type === 'integer' ? 'numeric' : undefined}
      required={field.required}
      aria-required={field.required || undefined}
      maxLength={120}
      onChange={(e) => update(i, field, e.target.value)}
    />
  );

  return (
    <fieldset className="min-w-0 space-y-3">
      <legend className="mb-1 text-sm font-semibold text-foreground">{input.label}</legend>
      {shown.map((row, i) => {
        const panelId = `${baseId}-more-${i}`;
        const isOpen = opened[i] ?? optional.some((f) => filled(row[f.id]));
        return (
          <div key={i} className="space-y-3 rounded-lg border border-border bg-white p-3 sm:p-4">
            <div className="flex items-start gap-2">
              <div className="min-w-0 flex-1 space-y-3">{always.map((field) => fieldInput(row, i, field))}</div>
              {shown.length > 1 && (
                <button
                  type="button"
                  aria-label={`Remove ${String(row[always[0]?.id ?? ''] ?? '').trim() || `entry ${i + 1}`}`}
                  onClick={() => onChange(shown.filter((_, j) => j !== i))}
                  className="mt-7 rounded-md p-1.5 text-muted-foreground hover:bg-muted hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                >
                  <X className="h-4 w-4" />
                </button>
              )}
            </div>
            {optional.length > 0 && (
              <>
                <DisclosureButton open={isOpen} controls={panelId} onToggle={() => setOpened({ ...opened, [i]: !isOpen })}>
                  {isOpen ? 'Hide extra details' : `Add ${optional.map((f) => f.label.replace(/\s*\(.*\)\s*$/, '').toLowerCase()).join(' or ')}`}
                </DisclosureButton>
                {/* A class, not only `hidden`: Tailwind's `grid` would override the attribute. */}
                <div id={panelId} hidden={!isOpen} className={cn('grid gap-3 sm:grid-cols-2', !isOpen && 'hidden')}>
                  {optional.map((field) => fieldInput(row, i, field))}
                </div>
              </>
            )}
          </div>
        );
      })}
      {input.add_another && (
        <button
          type="button"
          onClick={() => onChange([...shown, {}])}
          className="flex items-center gap-1 rounded-md text-sm font-medium text-primary hover:underline focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2"
        >
          <Plus className="h-4 w-4" aria-hidden /> {addLabel ?? 'Add another'}
        </button>
      )}
    </fieldset>
  );
}

/** Text, URL, number, list, country and record inputs, as configured. */
export function StructuredInputView({
  input,
  values,
  countries,
  onChange,
  addLabel,
}: {
  input: MqInput;
  values: StructuredValues;
  countries: { id: string; label: string }[] | null;
  onChange: (id: string, value: unknown) => void;
  addLabel?: string;
}) {
  const value = values[input.id];
  switch (input.type) {
    case 'text':
    case 'url':
      return (
        <Input
          label={input.label}
          type={input.type === 'url' ? 'url' : 'text'}
          value={typeof value === 'string' ? value : ''}
          maxLength={300}
          onChange={(e) => onChange(input.id, e.target.value)}
        />
      );
    case 'integer':
      return (
        <Input
          label={input.label}
          inputMode="numeric"
          value={typeof value === 'number' ? String(value) : ''}
          onChange={(e) => {
            const n = e.target.value.trim();
            onChange(input.id, n === '' || Number.isNaN(Number(n)) ? null : Math.max(0, Math.trunc(Number(n))));
          }}
        />
      );
    case 'text_list':
      return (
        <TextListInput
          label={input.label}
          value={Array.isArray(value) ? (value as string[]) : []}
          onChange={(v) => onChange(input.id, v)}
        />
      );
    case 'country_select':
      return (
        <CountrySelect
          label={input.label}
          value={typeof value === 'string' ? value : ''}
          countries={countries ?? []}
          onChange={(v) => onChange(input.id, v)}
        />
      );
    case 'record_list':
      return (
        <RecordListInput
          input={input}
          rows={Array.isArray(value) ? (value as Row[]) : []}
          onChange={(rows) => onChange(input.id, rows)}
          addLabel={addLabel}
        />
      );
    default:
      return null;
  }
}

export { isVisible };
