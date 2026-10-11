'use client';

import { CheckIcon, ChevronsUpDownIcon, SearchIcon } from 'lucide-react';
import { Popover } from 'radix-ui';
import {
  useEffect,
  useMemo,
  useState,
  type KeyboardEvent,
  type ReactNode,
} from 'react';
import { Button } from '@/components/ui/button';
import { cn, normalize } from '@/lib/utils';

export interface SelectOption {
  value: string;
  label: string;
  /** Muted text after the label (an offset, an address…); also searchable. */
  hint?: string;
  /** Options with the same group are listed under a heading. Keep them adjacent. */
  group?: string;
  /** Extra text the search matches, not shown. */
  keywords?: string;
}

/**
 * A dropdown with a search box, for lists too long for a plain select (time zones,
 * contracts). Controlled; with `name` it also submits its value like a native field.
 */
export function SearchableSelect({
  id,
  name,
  value,
  onChange,
  options,
  placeholder,
  searchPlaceholder,
  emptyText,
  invalid,
  disabled,
  renderValue,
  className,
}: {
  id: string;
  name?: string;
  value: string | undefined;
  onChange: (value: string) => void;
  options: SelectOption[];
  placeholder?: string;
  searchPlaceholder: string;
  emptyText: string;
  invalid?: boolean;
  disabled?: boolean;
  /** How the chosen option shows on the closed dropdown; its label by default. */
  renderValue?: (option: SelectOption) => ReactNode;
  className?: string;
}) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState('');
  const [active, setActive] = useState(0);

  const haystacks = useMemo(
    () =>
      options.map((option) =>
        normalize(
          [option.label, option.hint, option.group, option.keywords].join(' '),
        ),
      ),
    [options],
  );
  const needle = normalize(query.trim());
  const visible = needle
    ? options.filter((_, index) => haystacks[index]!.includes(needle))
    : options;
  const selected = options.find((option) => option.value === value);
  const listboxId = `${id}-listbox`;
  const optionId = (index: number) => `${id}-option-${index}`;

  // Keep the highlighted option in view while moving with the keyboard.
  const activeId = optionId(active);
  useEffect(() => {
    if (open) {
      document.getElementById(activeId)?.scrollIntoView({ block: 'nearest' });
    }
  }, [open, activeId]);

  const onOpenChange = (next: boolean) => {
    if (next) {
      // Start from the full list, on the current choice.
      setQuery('');
      setActive(
        Math.max(
          0,
          options.findIndex((option) => option.value === value),
        ),
      );
    }
    setOpen(next);
  };

  const choose = (option: SelectOption | undefined) => {
    if (!option) return;
    onChange(option.value);
    setOpen(false);
  };

  const onKeyDown = (event: KeyboardEvent) => {
    const last = visible.length - 1;
    const moves: Record<string, number> = {
      ArrowDown: Math.min(active + 1, last),
      ArrowUp: Math.max(active - 1, 0),
      Home: 0,
      End: last,
    };
    if (event.key in moves) {
      event.preventDefault();
      setActive(moves[event.key]!);
    } else if (event.key === 'Enter') {
      // Never submit the surrounding form from the search box.
      event.preventDefault();
      choose(visible[active]);
    }
  };

  return (
    <Popover.Root open={open} onOpenChange={onOpenChange}>
      {name && <input type="hidden" name={name} value={value ?? ''} />}
      <Popover.Trigger asChild>
        <Button
          id={id}
          type="button"
          variant="outline"
          role="combobox"
          aria-expanded={open}
          aria-controls={listboxId}
          aria-invalid={invalid}
          disabled={disabled}
          className={cn(
            'aria-invalid:border-destructive w-full justify-between font-normal',
            className,
          )}
        >
          <span className="flex min-w-0 items-center gap-2">
            {selected ? (
              (renderValue?.(selected) ?? (
                <span className="truncate">{selected.label}</span>
              ))
            ) : (
              <span className="text-muted-foreground truncate">
                {placeholder}
              </span>
            )}
          </span>
          <ChevronsUpDownIcon className="text-muted-foreground" />
        </Button>
      </Popover.Trigger>
      {/* Not portaled: inside a dialog, the dialog's scroll lock would block the list. */}
      <Popover.Content
        align="start"
        sideOffset={4}
        className="bg-popover text-popover-foreground ring-foreground/10 z-50 w-(--radix-popover-trigger-width) min-w-64 overflow-hidden rounded-lg shadow-md ring-1"
      >
        <div className="flex items-center gap-2 border-b px-3">
          <SearchIcon className="text-muted-foreground size-4 shrink-0" />
          <input
            value={query}
            onChange={(event) => {
              setQuery(event.target.value);
              setActive(0);
            }}
            onKeyDown={onKeyDown}
            placeholder={searchPlaceholder}
            aria-label={searchPlaceholder}
            aria-controls={listboxId}
            aria-activedescendant={visible.length ? activeId : undefined}
            autoComplete="off"
            className="placeholder:text-muted-foreground h-9 w-full bg-transparent text-sm outline-none"
          />
        </div>
        <div
          id={listboxId}
          role="listbox"
          className="max-h-64 overflow-y-auto p-1"
        >
          {visible.length === 0 && (
            <p className="text-muted-foreground py-6 text-center text-sm">
              {emptyText}
            </p>
          )}
          {visible.map((option, index) => (
            <div key={option.value} role="presentation">
              {option.group && option.group !== visible[index - 1]?.group && (
                <p
                  role="presentation"
                  className="text-muted-foreground px-2 pt-2 pb-1 text-xs"
                >
                  {option.group}
                </p>
              )}
              <div
                id={optionId(index)}
                role="option"
                aria-selected={option.value === value}
                onMouseMove={() => setActive(index)}
                onClick={() => choose(option)}
                className={cn(
                  'flex cursor-default items-center gap-2 rounded-md px-2 py-1.5 text-sm',
                  index === active && 'bg-accent text-accent-foreground',
                )}
              >
                <span className="truncate">{option.label}</span>
                {option.hint && (
                  <span className="text-muted-foreground truncate text-xs tabular-nums">
                    {option.hint}
                  </span>
                )}
                {option.value === value && (
                  <CheckIcon className="ml-auto size-4 shrink-0" />
                )}
              </div>
            </div>
          ))}
        </div>
      </Popover.Content>
    </Popover.Root>
  );
}
