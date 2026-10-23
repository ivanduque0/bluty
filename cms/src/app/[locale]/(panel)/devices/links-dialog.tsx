'use client';

import { DoorOpenIcon, KeyRoundIcon, LinkIcon, UnlinkIcon } from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useState, useTransition } from 'react';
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
import {
  linkActuator,
  rotateLinkKey,
  unlinkActuator,
  type KeyResult,
} from './actions';
import type { OneTimeSecret } from './secret-dialog';

export interface ActuatorOption {
  id: string;
  gateName: string;
  ipAddress: string;
  networkId: string | null;
  networkName: string | null;
}

/**
 * Which actuators a controller may drive. Linking (or rotating) returns the pair's key,
 * shown once through `onKey`. Only actuators on the controller's network can be linked
 * (ADR-0014); the others show why.
 */
export function LinksDialog({
  contractId,
  controller,
  actuators,
  linked,
  onKey,
  open,
  onOpenChange,
}: {
  contractId: string;
  controller: { id: string; name: string; networkId: string | null };
  actuators: ActuatorOption[];
  /** Ids of the actuators already linked, from the page (reloaded after each change). */
  linked: string[];
  onKey: (secret: OneTimeSecret) => void;
  open: boolean;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations('devices.links');

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>{t('title', { name: controller.name })}</DialogTitle>
          <DialogDescription>{t('description')}</DialogDescription>
        </DialogHeader>
        {!controller.networkId && (
          <Alert>
            <AlertDescription>{t('noNetwork')}</AlertDescription>
          </Alert>
        )}
        {actuators.length === 0 ? (
          <p className="text-muted-foreground rounded-lg border border-dashed py-8 text-center text-sm">
            {t('noActuators')}
          </p>
        ) : (
          <div className="max-h-[60vh] divide-y overflow-y-auto rounded-lg border">
            {actuators.map((actuator) => (
              <LinkRow
                key={actuator.id}
                ids={{
                  contractId,
                  controllerId: controller.id,
                  actuatorId: actuator.id,
                }}
                actuator={actuator}
                linked={linked.includes(actuator.id)}
                controllerNetworkId={controller.networkId}
                onKey={onKey}
              />
            ))}
          </div>
        )}
      </DialogContent>
    </Dialog>
  );
}

function LinkRow({
  ids,
  actuator,
  linked,
  controllerNetworkId,
  onKey,
}: {
  ids: { contractId: string; controllerId: string; actuatorId: string };
  actuator: ActuatorOption;
  linked: boolean;
  controllerNetworkId: string | null;
  onKey: (secret: OneTimeSecret) => void;
}) {
  const t = useTranslations('devices.links');
  const locale = useLocale();
  const [pending, startTransition] = useTransition();
  const [confirmUnlink, setConfirmUnlink] = useState(false);

  /** Links or rotates; either way the new key is shown once. */
  const withKey = (request: () => Promise<KeyResult>, title: string) =>
    startTransition(async () => {
      const result = await request();
      if (result.error) {
        toast.error(t(`errors.${result.error}`));
        return;
      }
      onKey({
        title,
        description: t('keyDescription', { gate: actuator.gateName }),
        value: result.localKey,
      });
    });

  const linkable =
    controllerNetworkId !== null && actuator.networkId === controllerNetworkId;
  // Why it can't be linked; a controller without a network is explained above the list.
  const reason =
    linked || linkable || controllerNetworkId === null
      ? null
      : actuator.networkId === null
        ? t('withoutNetwork')
        : t('otherNetwork', { network: actuator.networkName ?? '—' });

  return (
    <div className="flex flex-wrap items-center gap-3 px-3 py-2.5">
      <DoorOpenIcon className="text-muted-foreground size-4 shrink-0" />
      <div className="min-w-0 flex-1">
        <p className="truncate text-sm font-medium">{actuator.gateName}</p>
        <p className="text-muted-foreground font-mono text-xs">
          {actuator.ipAddress}
        </p>
        {reason && <p className="text-muted-foreground text-xs">{reason}</p>}
      </div>
      {linked ? (
        <>
          <Badge variant="secondary">{t('linked')}</Badge>
          <Button
            type="button"
            variant="ghost"
            size="sm"
            disabled={pending}
            onClick={() =>
              withKey(() => rotateLinkKey(ids, locale), t('rotatedTitle'))
            }
          >
            <KeyRoundIcon />
            {t('rotate')}
          </Button>
          <Button
            type="button"
            variant="ghost"
            size="sm"
            className="text-destructive"
            disabled={pending}
            onClick={() => setConfirmUnlink(true)}
          >
            <UnlinkIcon />
            {t('unlink')}
          </Button>
          <ConfirmDialog
            title={t('unlinkConfirm.title', { gate: actuator.gateName })}
            description={t('unlinkConfirm.description')}
            confirmLabel={t('unlink')}
            pendingLabel={t('unlinking')}
            cancelLabel={t('cancel')}
            open={confirmUnlink}
            onOpenChange={setConfirmUnlink}
            onConfirm={async () => {
              const error = await unlinkActuator(ids, locale);
              if (error) {
                toast.error(t(`errors.${error}`));
                return false;
              }
              toast.success(t('unlinked', { gate: actuator.gateName }));
              return true;
            }}
          />
        </>
      ) : (
        <Button
          type="button"
          variant="outline"
          size="sm"
          disabled={pending || !linkable}
          onClick={() =>
            withKey(() => linkActuator(ids, locale), t('linkedTitle'))
          }
        >
          <LinkIcon />
          {t('link')}
        </Button>
      )}
    </div>
  );
}
