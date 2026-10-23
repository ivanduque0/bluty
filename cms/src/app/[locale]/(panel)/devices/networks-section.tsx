'use client';

import {
  KeyRoundIcon,
  PencilIcon,
  PlusIcon,
  Trash2Icon,
  WifiIcon,
} from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useState } from 'react';
import { toast } from 'sonner';
import { ConfirmDialog } from '@/components/page/confirm-dialog';
import { RowActions } from '@/components/page/row-actions';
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
import { deleteNetwork } from './actions';
import { NetworkFormDialog } from './network-form-dialog';
import { NetworkPasswordDialog } from './network-password-dialog';

type Network = components['schemas']['DeviceNetworkResponseDto'];

/**
 * The contract's device networks (ADR-0014): the Wi-Fi each controller and actuator
 * joins. Add, edit, see a password (with the user's own) and delete an unused one.
 */
export function NetworksSection({
  contractId,
  networks,
  deviceNetworkIds,
}: {
  contractId: string;
  networks: Network[];
  /** The network of every controller and actuator, to count them. */
  deviceNetworkIds: (string | null)[];
}) {
  const t = useTranslations('devices.networks');
  const devices = (id: string) =>
    deviceNetworkIds.filter((networkId) => networkId === id).length;

  return (
    <Card>
      <CardHeader>
        <CardTitle>{t('title')}</CardTitle>
        <CardDescription>{t('description')}</CardDescription>
        <CardAction>
          <NetworkFormDialog
            contractId={contractId}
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
        {networks.length === 0 ? (
          <div className="text-muted-foreground flex flex-col items-center gap-2 rounded-lg border border-dashed py-10 text-center text-sm">
            <WifiIcon className="size-5" />
            <p className="text-foreground font-medium">{t('empty')}</p>
            <p className="max-w-sm">{t('emptyDescription')}</p>
          </div>
        ) : (
          <div className="overflow-x-auto rounded-lg border">
            <Table>
              <TableHeader>
                <TableRow className="bg-muted/50 hover:bg-muted/50">
                  <TableHead className="pl-4">{t('name')}</TableHead>
                  <TableHead>{t('ssid')}</TableHead>
                  <TableHead>{t('netmask')}</TableHead>
                  <TableHead>{t('gateway')}</TableHead>
                  <TableHead>{t('devices')}</TableHead>
                  <TableHead className="w-12 pr-4">
                    <span className="sr-only">{t('actions')}</span>
                  </TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {networks.map((network) => (
                  <NetworkRow
                    key={network.id}
                    contractId={contractId}
                    network={network}
                    devices={devices(network.id)}
                  />
                ))}
              </TableBody>
            </Table>
          </div>
        )}
      </CardContent>
    </Card>
  );
}

function NetworkRow({
  contractId,
  network,
  devices,
}: {
  contractId: string;
  network: Network;
  devices: number;
}) {
  const t = useTranslations('devices.networks');
  const locale = useLocale();
  const [dialog, setDialog] = useState<'edit' | 'password' | 'delete' | null>(
    null,
  );
  const onOpenChange = (open: boolean) => !open && setDialog(null);

  return (
    <TableRow>
      <TableCell className="pl-4 font-medium">{network.name}</TableCell>
      <TableCell>{network.ssid}</TableCell>
      <TableCell className="font-mono text-sm">{network.netmask}</TableCell>
      <TableCell className="font-mono text-sm">{network.gateway}</TableCell>
      <TableCell className="tabular-nums">{devices}</TableCell>
      <TableCell className="pr-4 text-right">
        <RowActions
          label={t('rowActions', { name: network.name })}
          actions={[
            {
              label: t('edit'),
              icon: PencilIcon,
              onSelect: () => setDialog('edit'),
            },
            {
              label: t('viewPassword'),
              icon: KeyRoundIcon,
              onSelect: () => setDialog('password'),
            },
            {
              label: t('delete'),
              icon: Trash2Icon,
              onSelect: () => setDialog('delete'),
              destructive: true,
            },
          ]}
        />
        <NetworkFormDialog
          contractId={contractId}
          network={network}
          open={dialog === 'edit'}
          onOpenChange={onOpenChange}
        />
        <NetworkPasswordDialog
          contractId={contractId}
          network={network}
          open={dialog === 'password'}
          onOpenChange={onOpenChange}
        />
        <ConfirmDialog
          title={t('deleteConfirm.title', { name: network.name })}
          description={t('deleteConfirm.description')}
          confirmLabel={t('deleteConfirm.confirm')}
          pendingLabel={t('deleteConfirm.pending')}
          cancelLabel={t('cancel')}
          open={dialog === 'delete'}
          onOpenChange={onOpenChange}
          onConfirm={async () => {
            const error = await deleteNetwork(
              { contractId, networkId: network.id },
              locale,
            );
            if (error) {
              toast.error(t(`errors.${error}`));
              return false;
            }
            toast.success(t('deleted', { name: network.name }));
            return true;
          }}
        />
      </TableCell>
    </TableRow>
  );
}
