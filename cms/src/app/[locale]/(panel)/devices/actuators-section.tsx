'use client';

import {
  DoorOpenIcon,
  FileKeyIcon,
  Loader2Icon,
  PencilIcon,
  PlusIcon,
  RadioReceiverIcon,
  Trash2Icon,
} from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useActionState, useState, type ReactNode } from 'react';
import { toast } from 'sonner';
import { ConfirmDialog } from '@/components/page/confirm-dialog';
import { RowActions } from '@/components/page/row-actions';
import { SearchableSelect } from '@/components/page/searchable-select';
import { Alert, AlertDescription } from '@/components/ui/alert';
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
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from '@/components/ui/dialog';
import {
  Field,
  FieldDescription,
  FieldError,
  FieldGroup,
  FieldLabel,
} from '@/components/ui/field';
import { Input } from '@/components/ui/input';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import type { components } from '@/lib/api/schema';
import {
  deleteActuator,
  saveActuator,
  type ActuatorFormState,
} from './actions';
import { ActuatorProvisioningDialog } from './actuator-provisioning-dialog';
import {
  NetworkField,
  networkError,
  type NetworkOption,
} from './network-field';

type Actuator = components['schemas']['ActuatorResponseDto'];
type Gate = components['schemas']['GateResponseDto'];

/**
 * The contract's actuators, one per gate: install, change the IP and network, see the
 * provisioning data (with the password), remove.
 */
export function ActuatorsSection({
  contractId,
  actuators,
  gates,
  networks,
  controllerCount,
  controllerNames,
}: {
  contractId: string;
  actuators: Actuator[];
  gates: Gate[];
  networks: NetworkOption[];
  /** How many controllers drive each actuator. */
  controllerCount: Record<string, number>;
  /** Controller id → name, to label pair keys in the provisioning data. */
  controllerNames: Record<string, string>;
}) {
  const t = useTranslations('devices.actuators');
  const gateName = (id: string) =>
    gates.find((gate) => gate.id === id)?.name ?? '—';
  const networkName = (id: string | null) =>
    networks.find((network) => network.id === id)?.name ?? t('noNetwork');
  // A gate takes one actuator.
  const freeGates = gates.filter(
    (gate) => !actuators.some((actuator) => actuator.gateId === gate.id),
  );

  return (
    <Card>
      <CardHeader>
        <CardTitle>{t('title')}</CardTitle>
        <CardDescription>{t('description')}</CardDescription>
        <CardAction>
          <ActuatorFormDialog
            contractId={contractId}
            freeGates={freeGates}
            networks={networks}
            trigger={
              <Button size="sm" disabled={freeGates.length === 0}>
                <PlusIcon />
                {t('new')}
              </Button>
            }
          />
        </CardAction>
      </CardHeader>
      <CardContent>
        {actuators.length === 0 ? (
          <div className="text-muted-foreground flex flex-col items-center gap-2 rounded-lg border border-dashed py-10 text-center text-sm">
            <RadioReceiverIcon className="size-5" />
            <p className="text-foreground font-medium">{t('empty')}</p>
            <p className="max-w-sm">
              {gates.length === 0 ? t('noGates') : t('emptyDescription')}
            </p>
          </div>
        ) : (
          <div className="overflow-x-auto rounded-lg border">
            <Table>
              <TableHeader>
                <TableRow className="bg-muted/50 hover:bg-muted/50">
                  <TableHead className="pl-4">{t('gate')}</TableHead>
                  <TableHead>{t('ipAddress')}</TableHead>
                  <TableHead>{t('network')}</TableHead>
                  <TableHead>{t('firmware')}</TableHead>
                  <TableHead>{t('controllers')}</TableHead>
                  <TableHead className="w-12 pr-4">
                    <span className="sr-only">{t('actions')}</span>
                  </TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {actuators.map((actuator) => (
                  <ActuatorRow
                    key={actuator.id}
                    actuator={actuator}
                    gateName={gateName(actuator.gateId)}
                    networkName={networkName(actuator.networkId)}
                    networks={networks}
                    controllers={controllerCount[actuator.id] ?? 0}
                    controllerNames={controllerNames}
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

function ActuatorRow({
  actuator,
  gateName,
  networkName,
  networks,
  controllers,
  controllerNames,
}: {
  actuator: Actuator;
  gateName: string;
  networkName: string;
  networks: NetworkOption[];
  controllers: number;
  controllerNames: Record<string, string>;
}) {
  const t = useTranslations('devices.actuators');
  const locale = useLocale();
  const [dialog, setDialog] = useState<
    'edit' | 'provisioning' | 'delete' | null
  >(null);
  const onOpenChange = (open: boolean) => !open && setDialog(null);

  return (
    <TableRow>
      <TableCell className="pl-4">
        <div className="flex items-center gap-2">
          <DoorOpenIcon className="text-muted-foreground size-4" />
          <span className="font-medium">{gateName}</span>
        </div>
      </TableCell>
      <TableCell className="font-mono text-sm">{actuator.ipAddress}</TableCell>
      <TableCell
        className={actuator.networkId ? undefined : 'text-muted-foreground'}
      >
        {networkName}
      </TableCell>
      <TableCell className="text-muted-foreground font-mono text-xs">
        {actuator.firmwareVersion ?? '—'}
      </TableCell>
      <TableCell className="tabular-nums">{controllers}</TableCell>
      <TableCell className="pr-4 text-right">
        <RowActions
          label={t('rowActions', { gate: gateName })}
          actions={[
            {
              label: t('edit'),
              icon: PencilIcon,
              onSelect: () => setDialog('edit'),
            },
            {
              label: t('provisioning'),
              icon: FileKeyIcon,
              onSelect: () => setDialog('provisioning'),
            },
            {
              label: t('delete'),
              icon: Trash2Icon,
              onSelect: () => setDialog('delete'),
              destructive: true,
            },
          ]}
        />
        <ActuatorFormDialog
          contractId={actuator.contractId}
          actuator={actuator}
          gateName={gateName}
          networks={networks}
          open={dialog === 'edit'}
          onOpenChange={onOpenChange}
        />
        <ActuatorProvisioningDialog
          contractId={actuator.contractId}
          actuator={{ id: actuator.id, gateName }}
          controllerNames={controllerNames}
          open={dialog === 'provisioning'}
          onOpenChange={onOpenChange}
        />
        <ConfirmDialog
          title={t('deleteConfirm.title', { gate: gateName })}
          description={t('deleteConfirm.description')}
          confirmLabel={t('deleteConfirm.confirm')}
          pendingLabel={t('deleteConfirm.pending')}
          cancelLabel={t('cancel')}
          open={dialog === 'delete'}
          onOpenChange={onOpenChange}
          onConfirm={async () => {
            const error = await deleteActuator(
              { contractId: actuator.contractId, actuatorId: actuator.id },
              locale,
            );
            if (error) {
              toast.error(t(`errors.${error}`));
              return false;
            }
            toast.success(t('deleted', { gate: gateName }));
            return true;
          }}
        />
      </TableCell>
    </TableRow>
  );
}

/**
 * Install an actuator on a free gate, or change an installed one's IP and network. To
 * move one to another gate, delete it and install it again (the API has no move).
 */
export function ActuatorFormDialog({
  contractId,
  actuator,
  gateName,
  freeGates = [],
  networks = [],
  trigger,
  open: openProp,
  onOpenChange,
}: {
  contractId: string;
  actuator?: Actuator;
  gateName?: string;
  freeGates?: Gate[];
  networks?: NetworkOption[];
  trigger?: ReactNode;
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
}) {
  const t = useTranslations('devices.actuators.form');
  const [openState, setOpenState] = useState(false);
  const open = openProp ?? openState;
  const setOpen = onOpenChange ?? setOpenState;

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      {trigger && <DialogTrigger asChild>{trigger}</DialogTrigger>}
      <DialogContent>
        <DialogHeader>
          <DialogTitle>
            {actuator
              ? t('editTitle', { gate: gateName ?? '' })
              : t('createTitle')}
          </DialogTitle>
          <DialogDescription>
            {actuator ? t('editDescription') : t('createDescription')}
          </DialogDescription>
        </DialogHeader>
        <ActuatorForm
          contractId={contractId}
          actuator={actuator}
          freeGates={freeGates}
          networks={networks}
          onSaved={() => setOpen(false)}
        />
      </DialogContent>
    </Dialog>
  );
}

function ActuatorForm({
  contractId,
  actuator,
  freeGates,
  networks,
  onSaved,
}: {
  contractId: string;
  actuator?: Actuator;
  freeGates: Gate[];
  networks: NetworkOption[];
  onSaved: () => void;
}) {
  const t = useTranslations('devices.actuators.form');
  const network = useTranslations('devices.networkField');
  const locale = useLocale();
  const [gateId, setGateId] = useState(freeGates[0]?.id);
  const [ipAddress, setIpAddress] = useState(actuator?.ipAddress ?? '');
  // A new actuator starts on the contract's network when there is only one.
  const [networkId, setNetworkId] = useState(
    (actuator
      ? actuator.networkId
      : networks.length === 1
        ? networks[0]!.id
        : null) ?? '',
  );
  const [state, action, pending] = useActionState<ActuatorFormState, FormData>(
    async (previous, form) => {
      const next = await saveActuator(previous, form);
      if (next.saved) {
        toast.success(actuator ? t('saved') : t('created'));
        onSaved();
      }
      return next;
    },
    {},
  );
  const invalid = (name: 'gateId' | 'ipAddress') =>
    !!state.invalid?.includes(name) ||
    !!state.taken?.includes(name) ||
    (name === 'ipAddress' && !!state.outside);
  const error = (name: 'gateId' | 'ipAddress') =>
    name === 'ipAddress' && state.outside && !state.taken?.includes(name)
      ? network('ipOutside')
      : t(`errors.${name}${state.taken?.includes(name) ? 'Taken' : ''}`);

  return (
    <form action={action}>
      <input type="hidden" name="locale" value={locale} />
      <input type="hidden" name="contractId" value={contractId} />
      {actuator && (
        <input type="hidden" name="actuatorId" value={actuator.id} />
      )}
      <FieldGroup>
        {state.error && (
          <Alert variant="destructive">
            <AlertDescription>{t(`errors.${state.error}`)}</AlertDescription>
          </Alert>
        )}
        {!actuator && (
          <Field data-invalid={invalid('gateId')}>
            <FieldLabel htmlFor="actuator-gate">{t('gate')}</FieldLabel>
            <SearchableSelect
              id="actuator-gate"
              name="gateId"
              value={gateId}
              onChange={setGateId}
              options={freeGates.map((gate) => ({
                value: gate.id,
                label: gate.name,
              }))}
              placeholder={t('gatePlaceholder')}
              searchPlaceholder={t('gateSearch')}
              emptyText={t('gateNoResults')}
              invalid={invalid('gateId')}
            />
            {invalid('gateId') ? (
              <FieldError>{error('gateId')}</FieldError>
            ) : (
              <FieldDescription>{t('gateHint')}</FieldDescription>
            )}
          </Field>
        )}
        <Field data-invalid={invalid('ipAddress')}>
          <FieldLabel htmlFor="actuator-ip">{t('ipAddress')}</FieldLabel>
          <Input
            id="actuator-ip"
            name="ipAddress"
            value={ipAddress}
            onChange={(event) => setIpAddress(event.target.value)}
            placeholder="192.168.1.20"
            inputMode="decimal"
            autoComplete="off"
            required
            autoFocus={!!actuator}
            className="font-mono"
            aria-invalid={invalid('ipAddress')}
          />
          {invalid('ipAddress') ? (
            <FieldError>{error('ipAddress')}</FieldError>
          ) : (
            <FieldDescription>{t('ipHint')}</FieldDescription>
          )}
        </Field>
        <NetworkField
          id="actuator-network"
          networks={networks}
          value={networkId}
          onChange={setNetworkId}
          error={networkError(state)}
        />
      </FieldGroup>
      <DialogFooter className="mt-6">
        <DialogClose asChild>
          <Button type="button" variant="outline" disabled={pending}>
            {t('cancel')}
          </Button>
        </DialogClose>
        <Button type="submit" disabled={pending}>
          {pending && <Loader2Icon className="animate-spin" />}
          {actuator
            ? pending
              ? t('saving')
              : t('save')
            : pending
              ? t('creating')
              : t('create')}
        </Button>
      </DialogFooter>
    </form>
  );
}
