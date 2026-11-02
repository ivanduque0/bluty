'use client';

import {
  CpuIcon,
  FileKeyIcon,
  KeyRoundIcon,
  LinkIcon,
  PencilIcon,
  PlusIcon,
  Trash2Icon,
} from 'lucide-react';
import { useFormatter, useLocale, useNow, useTranslations } from 'next-intl';
import { useState } from 'react';
import { toast } from 'sonner';
import { ConfirmDialog } from '@/components/page/confirm-dialog';
import { RowActions } from '@/components/page/row-actions';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import {
  Card,
  CardAction,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import type { components } from '@/lib/api/schema';
import { cn } from '@/lib/utils';
import { deleteController, rotateSecret } from './actions';
import { ControllerFormDialog } from './controller-form-dialog';
import { LinksDialog, type ActuatorOption } from './links-dialog';
import type { NetworkOption } from './network-field';
import { ProvisioningDialog } from './provisioning-dialog';
import { SecretDialog, type OneTimeSecret } from './secret-dialog';

type Controller = components['schemas']['ControllerResponseDto'];

/**
 * The contract's controllers (the ESP32 boards people open with): register, edit (its
 * network included), link to actuators on its network, see the provisioning data (with
 * the password), rotate the secret and delete. New secrets and pair keys are shown once.
 */
export function ControllersSection({
  contractId,
  controllers,
  actuators,
  networks,
  links,
}: {
  contractId: string;
  controllers: Controller[];
  actuators: ActuatorOption[];
  networks: NetworkOption[];
  /** Actuator ids linked to each controller. */
  links: Record<string, string[]>;
}) {
  const t = useTranslations('devices.controllers');
  const [secret, setSecret] = useState<OneTimeSecret | null>(null);
  const showSecret = (name: string, value: string) =>
    setSecret({
      title: t('secretTitle', { name }),
      description: t('secretDescription'),
      value,
    });

  return (
    <Card>
      <CardHeader>
        <CardTitle>{t('title')}</CardTitle>
        <CardDescription>{t('description')}</CardDescription>
        <CardAction>
          <ControllerFormDialog
            contractId={contractId}
            networks={networks}
            onCreated={showSecret}
            trigger={
              <Button size="sm">
                <PlusIcon />
                {t('new')}
              </Button>
            }
          />
        </CardAction>
      </CardHeader>
      <CardContent>
        {controllers.length === 0 ? (
          <div className="text-muted-foreground flex flex-col items-center gap-2 rounded-lg border border-dashed py-10 text-center text-sm">
            <CpuIcon className="size-5" />
            <p className="text-foreground font-medium">{t('empty')}</p>
            <p className="max-w-sm">{t('emptyDescription')}</p>
          </div>
        ) : (
          <div className="overflow-x-auto rounded-lg border">
            <Table>
              <TableHeader>
                <TableRow className="bg-muted/50 hover:bg-muted/50">
                  <TableHead className="pl-4">{t('name')}</TableHead>
                  <TableHead>{t('ipAddress')}</TableHead>
                  <TableHead>{t('network')}</TableHead>
                  <TableHead>{t('status')}</TableHead>
                  <TableHead>{t('firmware')}</TableHead>
                  <TableHead>{t('actuators')}</TableHead>
                  <TableHead className="w-12 pr-4">
                    <span className="sr-only">{t('actions')}</span>
                  </TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {controllers.map((controller) => (
                  <ControllerRow
                    key={controller.id}
                    contractId={contractId}
                    controller={controller}
                    actuators={actuators}
                    networks={networks}
                    linked={links[controller.id] ?? []}
                    onSecret={setSecret}
                    showSecret={showSecret}
                  />
                ))}
              </TableBody>
            </Table>
          </div>
        )}
      </CardContent>
      <SecretDialog secret={secret} onClose={() => setSecret(null)} />
    </Card>
  );
}

function ControllerRow({
  contractId,
  controller,
  actuators,
  networks,
  linked,
  onSecret,
  showSecret,
}: {
  contractId: string;
  controller: Controller;
  actuators: ActuatorOption[];
  networks: NetworkOption[];
  linked: string[];
  onSecret: (secret: OneTimeSecret) => void;
  showSecret: (name: string, value: string) => void;
}) {
  const t = useTranslations('devices.controllers');
  const locale = useLocale();
  const [dialog, setDialog] = useState<
    'edit' | 'links' | 'provisioning' | 'rotate' | 'delete' | null
  >(null);
  const onOpenChange = (open: boolean) => !open && setDialog(null);
  const ids = { contractId, controllerId: controller.id };
  const networkName = networks.find(
    (network) => network.id === controller.networkId,
  )?.name;

  return (
    <TableRow>
      <TableCell className="pl-4">
        <p className="font-medium">{controller.name}</p>
        <p className="text-muted-foreground max-w-64 truncate text-xs">
          {controller.description ?? controller.bleName}
        </p>
      </TableCell>
      <TableCell className="font-mono text-sm">
        {controller.ipAddress}
      </TableCell>
      <TableCell className={networkName ? undefined : 'text-muted-foreground'}>
        {networkName ?? t('noNetwork')}
      </TableCell>
      <TableCell>
        <Status controller={controller} />
      </TableCell>
      <TableCell className="text-muted-foreground font-mono text-xs">
        {controller.firmwareVersion ?? '—'}
      </TableCell>
      <TableCell className="tabular-nums">{linked.length}</TableCell>
      <TableCell className="pr-4 text-right">
        <RowActions
          label={t('rowActions', { name: controller.name })}
          actions={[
            {
              label: t('edit'),
              icon: PencilIcon,
              onSelect: () => setDialog('edit'),
            },
            {
              label: t('links'),
              icon: LinkIcon,
              onSelect: () => setDialog('links'),
            },
            {
              label: t('provisioning'),
              icon: FileKeyIcon,
              onSelect: () => setDialog('provisioning'),
            },
            {
              label: t('rotateSecret'),
              icon: KeyRoundIcon,
              onSelect: () => setDialog('rotate'),
            },
            {
              label: t('delete'),
              icon: Trash2Icon,
              onSelect: () => setDialog('delete'),
              destructive: true,
            },
          ]}
        />
        <ControllerFormDialog
          contractId={contractId}
          controller={controller}
          networks={networks}
          open={dialog === 'edit'}
          onOpenChange={onOpenChange}
        />
        <LinksDialog
          contractId={contractId}
          controller={controller}
          actuators={actuators}
          linked={linked}
          onKey={onSecret}
          open={dialog === 'links'}
          onOpenChange={onOpenChange}
        />
        <ProvisioningDialog
          contractId={contractId}
          controller={controller}
          actuatorNames={Object.fromEntries(
            actuators.map((actuator) => [actuator.id, actuator.gateName]),
          )}
          open={dialog === 'provisioning'}
          onOpenChange={onOpenChange}
        />
        <ConfirmDialog
          title={t('rotateConfirm.title', { name: controller.name })}
          description={t('rotateConfirm.description')}
          confirmLabel={t('rotateConfirm.confirm')}
          pendingLabel={t('rotateConfirm.pending')}
          cancelLabel={t('cancel')}
          open={dialog === 'rotate'}
          onOpenChange={onOpenChange}
          onConfirm={async () => {
            const result = await rotateSecret(ids, locale);
            if (result.error) {
              toast.error(t(`errors.${result.error}`));
              return false;
            }
            showSecret(controller.name, result.secret);
            return true;
          }}
        />
        <ConfirmDialog
          title={t('deleteConfirm.title', { name: controller.name })}
          description={t('deleteConfirm.description')}
          confirmLabel={t('deleteConfirm.confirm')}
          pendingLabel={t('deleteConfirm.pending')}
          cancelLabel={t('cancel')}
          open={dialog === 'delete'}
          onOpenChange={onOpenChange}
          onConfirm={async () => {
            const error = await deleteController(ids, locale);
            if (error) {
              toast.error(t(`errors.${error}`));
              return false;
            }
            toast.success(t('deleted', { name: controller.name }));
            return true;
          }}
        />
      </TableCell>
    </TableRow>
  );
}

/** Online/offline for internet-connected controllers; BLE-only ones have no link to watch. */
function Status({ controller }: { controller: Controller }) {
  const t = useTranslations('devices.controllers');
  const format = useFormatter();
  const now = useNow();

  if (controller.connectivity === 'ble_only') {
    return <Badge variant="outline">{t('bleOnly')}</Badge>;
  }
  const online = controller.status === 'online';
  return (
    <div>
      <Badge variant="outline">
        <span
          className={cn(
            'size-1.5 rounded-full',
            online ? 'bg-success' : 'bg-muted-foreground',
          )}
        />
        {online ? t('online') : t('offline')}
      </Badge>
      {online && controller.rssi !== null && (
        <p className="text-muted-foreground mt-1 text-xs tabular-nums">
          {t('signal', { rssi: controller.rssi })}
        </p>
      )}
      {!online && (
        <p className="text-muted-foreground mt-1 text-xs">
          {controller.lastSeenAt
            ? t('lastSeen', {
                when: format.relativeTime(new Date(controller.lastSeenAt), now),
              })
            : t('neverSeen')}
        </p>
      )}
    </div>
  );
}
