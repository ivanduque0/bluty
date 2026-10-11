'use client';

import { useLocale, useTranslations } from 'next-intl';
import { Suspense, use, useState, useTransition } from 'react';
import { RestrictionsCard } from '@/components/restrictions/restrictions-card';
import { Alert, AlertDescription } from '@/components/ui/alert';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import { Skeleton } from '@/components/ui/skeleton';
import {
  loadMemberRestrictions,
  type MemberRestrictions,
} from '@/lib/restrictions/actions';
import { blockedFromAccess, restrictionRows } from '@/lib/restrictions/rows';

type MemberIds = { contractId: string; unitId: string; membershipId: string };

/**
 * A member's own restrictions, next to what the contract and the unit already block
 * for them. The opener starts loading `data` (see loadMemberRestrictions), so the page
 * doesn't fetch it for every member.
 */
export function MemberRestrictionsDialog({
  ids,
  name,
  data,
  onOpenChange,
}: {
  ids: MemberIds;
  name: string;
  /** Open while set. */
  data: Promise<MemberRestrictions> | null;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations('restrictions.member');

  return (
    <Dialog open={data !== null} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>{t('title', { name })}</DialogTitle>
          <DialogDescription>{t('description')}</DialogDescription>
        </DialogHeader>
        {data && <MemberRestrictionsLoader ids={ids} initial={data} />}
      </DialogContent>
    </Dialog>
  );
}

function MemberRestrictionsLoader({
  ids,
  initial,
}: {
  ids: MemberIds;
  initial: Promise<MemberRestrictions>;
}) {
  const locale = useLocale();
  const [data, setData] = useState(initial);
  const [, startTransition] = useTransition();

  // A transition keeps the switches on screen while the new data loads.
  const reload = async () => {
    const next = loadMemberRestrictions(ids, locale);
    startTransition(() => setData(next));
    await next;
  };

  return (
    <Suspense fallback={<LoadingRows />}>
      <MemberRestrictionsContent ids={ids} data={data} reload={reload} />
    </Suspense>
  );
}

function MemberRestrictionsContent({
  ids,
  data,
  reload,
}: {
  ids: MemberIds;
  data: Promise<MemberRestrictions>;
  reload: () => Promise<void>;
}) {
  const t = useTranslations('restrictions');
  const result = use(data);

  if (result.error) {
    return (
      <Alert variant="destructive">
        <AlertDescription>{t(`errors.${result.error}`)}</AlertDescription>
      </Alert>
    );
  }
  return (
    <div className="max-h-[60vh] space-y-3 overflow-y-auto">
      <RestrictionsCard
        bare
        level={{ scope: 'membership', ...ids }}
        rows={restrictionRows(
          result.gates,
          result.here,
          blockedFromAccess(result.access),
        )}
        onChanged={reload}
      />
      <p className="text-muted-foreground text-xs">{t('member.note')}</p>
    </div>
  );
}

function LoadingRows() {
  return (
    <div className="space-y-2">
      {Array.from({ length: 4 }, (_, i) => (
        <Skeleton key={i} className="h-12 w-full" />
      ))}
    </div>
  );
}
