'use client';

import { SmartphoneIcon } from 'lucide-react';
import { useFormatter, useLocale, useNow, useTranslations } from 'next-intl';
import { Suspense, use, useState, useTransition } from 'react';
import { toast } from 'sonner';
import { ConfirmDialog } from '@/components/page/confirm-dialog';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import { Skeleton } from '@/components/ui/skeleton';
import {
  loadUserDevices,
  releaseUserDevice,
  type UserDevice,
} from './member-actions';

type Devices = Awaited<ReturnType<typeof loadUserDevices>>;

/**
 * The phones a member's app account has been bound to, and releasing the current one
 * when they change phones. The account is the person's, so it applies to all their units.
 * The opener starts loading `data`, so the page doesn't fetch it for every member.
 */
export function AppDeviceDialog({
  userId,
  name,
  data,
  onOpenChange,
}: {
  userId: string;
  name: string;
  /** Open while set. */
  data: Promise<Devices> | null;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations('appDevices');

  return (
    <Dialog open={data !== null} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>{t('title', { name })}</DialogTitle>
          <DialogDescription>{t('description')}</DialogDescription>
        </DialogHeader>
        {data && <DevicesLoader userId={userId} name={name} initial={data} />}
      </DialogContent>
    </Dialog>
  );
}

function DevicesLoader({
  userId,
  name,
  initial,
}: {
  userId: string;
  name: string;
  initial: Promise<Devices>;
}) {
  const locale = useLocale();
  const [data, setData] = useState(initial);
  const [, startTransition] = useTransition();

  // A transition keeps the list on screen while the new one loads.
  const reload = async () => {
    const next = loadUserDevices(userId, locale);
    startTransition(() => setData(next));
    await next;
  };

  return (
    <Suspense
      fallback={
        <div className="space-y-2">
          <Skeleton className="h-16 w-full" />
          <Skeleton className="h-12 w-full" />
        </div>
      }
    >
      <DevicesContent userId={userId} name={name} data={data} reload={reload} />
    </Suspense>
  );
}

function DevicesContent({
  userId,
  name,
  data,
  reload,
}: {
  userId: string;
  name: string;
  data: Promise<Devices>;
  reload: () => Promise<void>;
}) {
  const t = useTranslations('appDevices');
  const locale = useLocale();
  const result = use(data);
  const [confirming, setConfirming] = useState(false);

  if (result.error) {
    return (
      <Alert variant="destructive">
        <AlertDescription>{t(`errors.${result.error}`)}</AlertDescription>
      </Alert>
    );
  }
  const current = result.devices.find((device) => !device.releasedAt);
  const previous = result.devices.filter((device) => device.releasedAt);

  return (
    <div className="space-y-4">
      {current ? (
        <div className="rounded-lg border p-3">
          <DeviceRow device={current} />
          <div className="mt-3 flex justify-end">
            <Button
              type="button"
              variant="outline"
              className="text-destructive"
              onClick={() => setConfirming(true)}
            >
              {t('release')}
            </Button>
          </div>
          <ConfirmDialog
            title={t('releaseConfirm.title', { name })}
            description={t('releaseConfirm.description')}
            confirmLabel={t('releaseConfirm.confirm')}
            pendingLabel={t('releaseConfirm.pending')}
            cancelLabel={t('cancel')}
            open={confirming}
            onOpenChange={setConfirming}
            onConfirm={async () => {
              const error = await releaseUserDevice(userId, locale);
              if (error) {
                toast.error(t(`errors.${error}`));
                return false;
              }
              toast.success(t('released'));
              await reload();
              return true;
            }}
          />
        </div>
      ) : (
        <p className="text-muted-foreground rounded-lg border border-dashed p-4 text-center text-sm">
          {t('noCurrent')}
        </p>
      )}

      {previous.length > 0 && (
        <section>
          <h3 className="text-muted-foreground mb-1.5 text-xs font-medium tracking-wide uppercase">
            {t('previous')}
          </h3>
          <div className="divide-y rounded-lg border">
            {previous.map((device) => (
              <div key={device.id} className="p-3">
                <DeviceRow device={device} />
              </div>
            ))}
          </div>
        </section>
      )}
    </div>
  );
}

function DeviceRow({ device }: { device: UserDevice }) {
  const t = useTranslations('appDevices');
  const format = useFormatter();
  const now = useNow();
  const date = (value: string) =>
    format.dateTime(new Date(value), { dateStyle: 'medium' });

  return (
    <div className="flex items-start gap-3">
      <SmartphoneIcon className="text-muted-foreground mt-0.5 size-4 shrink-0" />
      <div className="min-w-0 flex-1 text-sm">
        <p className="flex flex-wrap items-center gap-2 font-medium">
          {device.name ?? t(`platforms.${device.platform}`)}
          {!device.releasedAt && (
            <Badge variant="secondary">{t('current')}</Badge>
          )}
        </p>
        <p className="text-muted-foreground text-xs">
          {t(`platforms.${device.platform}`)} ·{' '}
          {t('boundAt', { date: date(device.boundAt) })}
          {device.releasedAt &&
            ` · ${t('releasedAt', { date: date(device.releasedAt) })}`}
        </p>
        {!device.releasedAt && (
          <p className="text-muted-foreground text-xs">
            {device.lastSyncAt
              ? t('lastSync', {
                  when: format.relativeTime(new Date(device.lastSyncAt), now),
                })
              : t('neverSynced')}
          </p>
        )}
      </div>
    </div>
  );
}
