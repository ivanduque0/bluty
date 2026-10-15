'use client';

import {
  BluetoothIcon,
  GlobeIcon,
  HistoryIcon,
  Loader2Icon,
  LogInIcon,
  LogOutIcon,
} from 'lucide-react';
import { useFormatter, useLocale, useTranslations } from 'next-intl';
import { useState, useTransition } from 'react';
import { toast } from 'sonner';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import { cn } from '@/lib/utils';
import { loadMoreEvents, type EventPage } from './actions';
import type { EventFilters } from './filters';

type AccessEvent = EventPage['items'][number];

const RESULT_DOT: Record<AccessEvent['result'], string> = {
  granted: 'bg-success',
  denied: 'bg-warning',
  failed: 'bg-muted-foreground',
};

const DIRECTION_ICON = { entry: LogInIcon, exit: LogOutIcon } as const;

/**
 * The access log, newest first, with "Load more" following the API's cursor. Times are
 * shown in the building's time zone, wherever the viewer is.
 */
export function EventsTable({
  contract,
  filters,
  firstPage,
}: {
  contract: { id: string; timezone: string };
  filters: EventFilters;
  firstPage: EventPage;
}) {
  const t = useTranslations('events');
  const locale = useLocale();
  const [items, setItems] = useState(firstPage.items);
  const [cursor, setCursor] = useState(firstPage.nextCursor);
  const [pending, startTransition] = useTransition();

  const loadMore = () =>
    startTransition(async () => {
      if (!cursor) return;
      const result = await loadMoreEvents(contract, filters, cursor, locale);
      if (result.error) {
        toast.error(t('loadFailed'));
        return;
      }
      setItems((current) => [...current, ...result.page.items]);
      setCursor(result.page.nextCursor);
    });

  if (items.length === 0) {
    return (
      <div className="text-muted-foreground flex flex-col items-center gap-2 rounded-xl border border-dashed py-14 text-center text-sm">
        <HistoryIcon className="size-5" />
        <p className="text-foreground font-medium">{t('empty')}</p>
        <p className="max-w-sm">{t('emptyDescription')}</p>
      </div>
    );
  }

  return (
    <div className="space-y-4">
      <div className="bg-card overflow-x-auto rounded-xl border shadow-xs">
        <Table>
          <TableHeader>
            <TableRow className="bg-muted/50 hover:bg-muted/50">
              <TableHead className="pl-4">{t('when')}</TableHead>
              <TableHead>{t('person')}</TableHead>
              <TableHead>{t('gate')}</TableHead>
              <TableHead>{t('channel')}</TableHead>
              <TableHead>{t('direction')}</TableHead>
              <TableHead className="pr-4">{t('result')}</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {items.map((event) => (
              <EventRow
                key={event.id}
                event={event}
                timezone={contract.timezone}
              />
            ))}
          </TableBody>
        </Table>
      </div>
      <div className="flex items-center justify-between gap-3">
        <p className="text-muted-foreground text-sm">
          {t('shown', { count: items.length })}
        </p>
        {cursor && (
          <Button variant="outline" onClick={loadMore} disabled={pending}>
            {pending && <Loader2Icon className="animate-spin" />}
            {pending ? t('loading') : t('loadMore')}
          </Button>
        )}
      </div>
    </div>
  );
}

function EventRow({
  event,
  timezone,
}: {
  event: AccessEvent;
  timezone: string;
}) {
  const t = useTranslations('events');
  const format = useFormatter();
  const ChannelIcon = event.channel === 'ble' ? BluetoothIcon : GlobeIcon;
  const DirectionIcon = event.direction && DIRECTION_ICON[event.direction];

  return (
    <TableRow>
      <TableCell className="pl-4 whitespace-nowrap tabular-nums">
        {format.dateTime(new Date(event.occurredAt), {
          dateStyle: 'medium',
          timeStyle: 'short',
          timeZone: timezone,
        })}
      </TableCell>
      <TableCell>
        <p className="font-medium">{event.snapshot.userFullName}</p>
        <p className="text-muted-foreground text-xs">
          {event.snapshot.unitLabel}
        </p>
      </TableCell>
      <TableCell>{event.snapshot.gateName}</TableCell>
      <TableCell>
        <span className="text-muted-foreground inline-flex items-center gap-1.5 text-sm">
          <ChannelIcon className="size-3.5" />
          {t(`channels.${event.channel}`)}
        </span>
      </TableCell>
      <TableCell>
        {/* Older events were logged before the app asked for it. */}
        {event.direction && DirectionIcon ? (
          <span className="inline-flex items-center gap-1.5 text-sm">
            <DirectionIcon className="text-muted-foreground size-3.5" />
            {t(`directions.${event.direction}`)}
          </span>
        ) : (
          <span className="text-muted-foreground">—</span>
        )}
      </TableCell>
      <TableCell className="pr-4">
        <Badge variant="outline">
          <span
            className={cn('size-1.5 rounded-full', RESULT_DOT[event.result])}
          />
          {t(`results.${event.result}`)}
        </Badge>
        {event.reason && (
          <p className="text-muted-foreground mt-1 text-xs">
            {/* Unknown codes (a newer app or API) show as they come. */}
            {t.has(`reasons.${event.reason}`)
              ? t(`reasons.${event.reason}`)
              : event.reason}
          </p>
        )}
      </TableCell>
    </TableRow>
  );
}
