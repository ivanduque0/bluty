'use client';

import {
  BluetoothIcon,
  DoorOpenIcon,
  GlobeIcon,
  type LucideIcon,
} from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useOptimistic, useTransition } from 'react';
import { toast } from 'sonner';
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card';
import { Switch } from '@/components/ui/switch';
import {
  setRestriction,
  type RestrictionLevel,
} from '@/lib/restrictions/actions';
import type { RestrictionRow } from '@/lib/restrictions/rows';
import { cn } from '@/lib/utils';

const SERVICE_ICONS: Record<string, LucideIcon> = {
  remote_open: GlobeIcon,
  ble_open: BluetoothIcon,
};

/**
 * Switches for what a contract, unit or member may use: on means allowed at this level.
 * Something a higher level blocks can't be allowed here, so its switch is off and
 * disabled. With `bare` it renders without its card (inside a dialog).
 */
export function RestrictionsCard({
  level,
  rows,
  onChanged,
  bare,
}: {
  level: RestrictionLevel;
  rows: RestrictionRow[];
  /** Reloads `rows` after a change, when the page doesn't (a dialog's own data). */
  onChanged?: () => Promise<void>;
  bare?: boolean;
}) {
  const t = useTranslations('restrictions');
  const services = rows.filter((row) => row.target.kind === 'service');
  const gates = rows.filter((row) => row.target.kind === 'gate');

  const content = (
    <div className="space-y-5">
      <Group title={t('services')}>
        {services.map((row) => (
          <Row key={row.key} level={level} row={row} onChanged={onChanged} />
        ))}
      </Group>
      <Group title={t('gates')}>
        {gates.length === 0 ? (
          <p className="text-muted-foreground px-3 py-2 text-sm">
            {t('noGates')}
          </p>
        ) : (
          gates.map((row) => (
            <Row key={row.key} level={level} row={row} onChanged={onChanged} />
          ))
        )}
      </Group>
    </div>
  );

  if (bare) return content;
  return (
    <Card>
      <CardHeader>
        <CardTitle>{t('title')}</CardTitle>
        <CardDescription>{t(`description.${level.scope}`)}</CardDescription>
      </CardHeader>
      <CardContent>{content}</CardContent>
    </Card>
  );
}

function Group({
  title,
  children,
}: {
  title: string;
  children: React.ReactNode;
}) {
  return (
    <section>
      <h3 className="text-muted-foreground mb-1.5 text-xs font-medium tracking-wide uppercase">
        {title}
      </h3>
      <div className="divide-y rounded-lg border">{children}</div>
    </section>
  );
}

function Row({
  level,
  row: saved,
  onChanged,
}: {
  level: RestrictionLevel;
  row: RestrictionRow;
  onChanged?: () => Promise<void>;
}) {
  const t = useTranslations('restrictions');
  const locale = useLocale();
  const [pending, startTransition] = useTransition();
  // Flips at once; the saved value takes over when the page (or dialog) reloads.
  const [row, setOptimistic] = useOptimistic(
    saved,
    (current, restrictedHere: boolean) => ({
      ...current,
      restrictedHere,
      setByMember: false,
    }),
  );

  const { target } = row;
  const label =
    target.kind === 'service' ? t(`serviceNames.${target.service}`) : row.name!;
  const Icon =
    target.kind === 'service' ? SERVICE_ICONS[target.service]! : DoorOpenIcon;
  // A level can always lift its own restriction, even under a higher one.
  const locked = row.blockedAbove !== null && !row.restrictedHere;
  const allowed = !row.restrictedHere && row.blockedAbove === null;

  const toggle = (allow: boolean) =>
    startTransition(async () => {
      setOptimistic(!allow);
      const error = await setRestriction(level, target, !allow, locale);
      if (error) {
        toast.error(t(`errors.${error}`));
        return;
      }
      await onChanged?.();
    });

  const status = row.blockedAbove
    ? t(`blockedAt.${row.blockedAbove}`)
    : row.restrictedHere
      ? row.setByMember
        ? t('blockedByMember')
        : t('blocked')
      : t('allowed');
  const switchId = `restriction-${level.scope}-${row.key}`;

  return (
    <div className="flex items-center gap-3 px-3 py-2.5">
      <Icon className="text-muted-foreground size-4 shrink-0" />
      <div className="min-w-0 flex-1">
        <label
          htmlFor={switchId}
          className="block truncate text-sm font-medium"
        >
          {label}
        </label>
        <p
          className={cn(
            'flex items-center gap-1.5 text-xs',
            allowed ? 'text-muted-foreground' : 'text-foreground',
          )}
        >
          <span
            className={cn(
              'size-1.5 shrink-0 rounded-full',
              allowed ? 'bg-success' : 'bg-warning',
            )}
          />
          {status}
        </p>
      </div>
      <Switch
        id={switchId}
        checked={!row.restrictedHere && !locked}
        onCheckedChange={toggle}
        disabled={locked || pending}
        aria-describedby={locked ? undefined : `${switchId}-hint`}
      />
      {!locked && (
        <span id={`${switchId}-hint`} className="sr-only">
          {t('switchHint')}
        </span>
      )}
    </div>
  );
}
