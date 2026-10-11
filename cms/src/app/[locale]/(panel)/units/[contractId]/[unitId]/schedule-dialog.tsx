'use client';

import { CopyIcon, Loader2Icon, PlusIcon, XIcon } from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useState, useTransition } from 'react';
import { toast } from 'sonner';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { Button } from '@/components/ui/button';
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import { Input } from '@/components/ui/input';
import {
  crossesMidnight,
  DAYS,
  emptyWeek,
  MAX_RANGES,
  newRange,
  scheduleProblem,
  toWeek,
  toWindows,
  type Day,
  type ScheduleProblem,
  type ScheduleWindow,
  type TimeRange,
  type WeekRanges,
} from '@/lib/schedule';
import { cn } from '@/lib/utils';
import { saveSchedule } from './member-actions';

type MemberIds = { contractId: string; unitId: string; membershipId: string };
type Mode = 'always' | 'scheduled';

/** A member's weekly schedule: access at any time, or only within these ranges. */
export function ScheduleDialog({
  ids,
  name,
  timezone,
  schedule,
  open,
  onOpenChange,
}: {
  ids: MemberIds;
  name: string;
  /** The contract's time zone, in which the times are read. */
  timezone: string;
  /** The current windows; empty for access at any time. */
  schedule: ScheduleWindow[];
  open: boolean;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations('schedule');

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-2xl">
        <DialogHeader>
          <DialogTitle>{t('title', { name })}</DialogTitle>
          <DialogDescription>
            {t('description', { timezone })}
          </DialogDescription>
        </DialogHeader>
        {/* Mounted only while open, so every opening starts from the saved schedule. */}
        <ScheduleEditor
          ids={ids}
          schedule={schedule}
          onSaved={() => onOpenChange(false)}
        />
      </DialogContent>
    </Dialog>
  );
}

function ScheduleEditor({
  ids,
  schedule,
  onSaved,
}: {
  ids: MemberIds;
  schedule: ScheduleWindow[];
  onSaved: () => void;
}) {
  const t = useTranslations('schedule');
  const locale = useLocale();
  const [mode, setMode] = useState<Mode>(
    schedule.length ? 'scheduled' : 'always',
  );
  const [week, setWeek] = useState<WeekRanges>(() =>
    schedule.length ? toWeek(schedule) : weekdayDefaults(),
  );
  // Shown once the user tries to save, not while they are still typing.
  const [problem, setProblem] = useState<ScheduleProblem | 'save' | null>(null);
  const [pending, startTransition] = useTransition();

  const update = (day: Day, ranges: TimeRange[]) => {
    setWeek((current) => ({ ...current, [day]: ranges }));
    setProblem(null);
  };
  const total = DAYS.reduce((sum, day) => sum + week[day].length, 0);

  const save = () => {
    const found = mode === 'scheduled' ? scheduleProblem(week) : null;
    if (found) return setProblem(found);
    startTransition(async () => {
      const error = await saveSchedule(
        ids,
        mode === 'always' ? null : toWindows(week),
        locale,
      );
      if (error) {
        setProblem(error === 'invalid' ? 'save' : null);
        if (error !== 'invalid') toast.error(t(`errors.${error}`));
        return;
      }
      toast.success(t('saved'));
      onSaved();
    });
  };

  return (
    <div className="space-y-4">
      <div role="radiogroup" className="grid gap-2 sm:grid-cols-2">
        {(['always', 'scheduled'] as const).map((value) => (
          <label
            key={value}
            className="has-checked:border-primary has-checked:bg-primary/5 flex cursor-pointer items-start gap-3 rounded-lg border p-3"
          >
            <input
              type="radio"
              name="schedule-mode"
              checked={mode === value}
              onChange={() => {
                setMode(value);
                setProblem(null);
              }}
              className="accent-primary mt-0.5"
            />
            <span className="grid gap-0.5">
              <span className="text-sm font-medium">{t(`modes.${value}`)}</span>
              <span className="text-muted-foreground text-xs">
                {t(`modeDescriptions.${value}`)}
              </span>
            </span>
          </label>
        ))}
      </div>

      {mode === 'scheduled' && (
        <div className="max-h-[50vh] divide-y overflow-y-auto rounded-lg border">
          {DAYS.map((day) => (
            <DayRow
              key={day}
              day={day}
              ranges={week[day]}
              canAdd={total < MAX_RANGES}
              onChange={(ranges) => update(day, ranges)}
              onCopyToAll={() => {
                setWeek(
                  (current) =>
                    Object.fromEntries(
                      DAYS.map((other) => [
                        other,
                        // Fresh ids: each day edits its own copy.
                        current[day].map((r) => newRange(r.start, r.end)),
                      ]),
                    ) as unknown as WeekRanges,
                );
                setProblem(null);
              }}
            />
          ))}
        </div>
      )}

      {problem && (
        <Alert variant="destructive">
          <AlertDescription>{t(`problems.${problem}`)}</AlertDescription>
        </Alert>
      )}

      <DialogFooter>
        <DialogClose asChild>
          <Button type="button" variant="outline" disabled={pending}>
            {t('cancel')}
          </Button>
        </DialogClose>
        <Button type="button" onClick={save} disabled={pending}>
          {pending && <Loader2Icon className="animate-spin" />}
          {pending ? t('saving') : t('save')}
        </Button>
      </DialogFooter>
    </div>
  );
}

/** A starting point when switching to a schedule: weekdays, 08:00–17:00. */
function weekdayDefaults(): WeekRanges {
  const week = emptyWeek();
  for (const day of DAYS.slice(0, 5)) week[day] = [newRange()];
  return week;
}

function DayRow({
  day,
  ranges,
  canAdd,
  onChange,
  onCopyToAll,
}: {
  day: Day;
  ranges: TimeRange[];
  canAdd: boolean;
  onChange: (ranges: TimeRange[]) => void;
  onCopyToAll: () => void;
}) {
  const t = useTranslations('schedule');
  const dayName = t(`days.${day}`);
  const set = (id: string, field: 'start' | 'end', value: string) =>
    onChange(ranges.map((r) => (r.id === id ? { ...r, [field]: value } : r)));

  return (
    <div className="flex flex-wrap items-start gap-x-4 gap-y-2 px-3 py-2.5">
      <p
        className={cn(
          'w-24 shrink-0 pt-1.5 text-sm font-medium',
          ranges.length === 0 && 'text-muted-foreground',
        )}
      >
        {dayName}
      </p>
      <div className="min-w-0 flex-1 space-y-2">
        {ranges.length === 0 && (
          <p className="text-muted-foreground pt-1.5 text-sm">
            {t('noAccess')}
          </p>
        )}
        {ranges.map((range, index) => (
          <div key={range.id} className="flex flex-wrap items-center gap-2">
            <Input
              type="time"
              value={range.start}
              onChange={(event) => set(range.id, 'start', event.target.value)}
              aria-label={t('from', { day: dayName, n: index + 1 })}
              className="h-8 w-28"
            />
            <span className="text-muted-foreground text-sm">–</span>
            <Input
              type="time"
              value={range.end}
              onChange={(event) => set(range.id, 'end', event.target.value)}
              aria-label={t('to', { day: dayName, n: index + 1 })}
              className="h-8 w-28"
            />
            <Button
              type="button"
              variant="ghost"
              size="icon-sm"
              onClick={() => onChange(ranges.filter((r) => r.id !== range.id))}
              aria-label={t('removeRange', { day: dayName, n: index + 1 })}
            >
              <XIcon />
            </Button>
            {crossesMidnight(range) && (
              <span className="text-muted-foreground text-xs">
                {t('nextDay')}
              </span>
            )}
            {range.end === '00:00' && range.start !== '00:00' && (
              <span className="text-muted-foreground text-xs">
                {t('untilMidnight')}
              </span>
            )}
            {range.start === '00:00' && range.end === '00:00' && (
              <span className="text-muted-foreground text-xs">
                {t('allDay')}
              </span>
            )}
          </div>
        ))}
      </div>
      <div className="flex shrink-0 gap-1">
        <Button
          type="button"
          variant="ghost"
          size="sm"
          onClick={() => onChange([...ranges, newRange()])}
          disabled={!canAdd}
        >
          <PlusIcon />
          {t('addRange')}
        </Button>
        <Button
          type="button"
          variant="ghost"
          size="icon-sm"
          onClick={onCopyToAll}
          aria-label={t('copyToAll', { day: dayName })}
          title={t('copyToAll', { day: dayName })}
        >
          <CopyIcon />
        </Button>
      </div>
    </div>
  );
}
