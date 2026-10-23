'use client';

import { Loader2Icon } from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useActionState, useState, type ReactNode } from 'react';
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
  DialogTrigger,
} from '@/components/ui/dialog';
import {
  Field,
  FieldDescription,
  FieldError,
  FieldGroup,
  FieldLabel,
  FieldLegend,
  FieldSet,
} from '@/components/ui/field';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import type { components } from '@/lib/api/schema';
import { saveController, type ControllerFormState } from './actions';
import {
  NetworkField,
  networkError,
  type NetworkOption,
} from './network-field';

type Controller = components['schemas']['ControllerResponseDto'];
type Connectivity = Controller['connectivity'];

/**
 * Register a controller (no `controller`) or edit one. A new controller's secret goes
 * to `onCreated`, which shows it once.
 */
export function ControllerFormDialog({
  contractId,
  controller,
  networks = [],
  onCreated,
  trigger,
  open: openProp,
  onOpenChange,
}: {
  contractId: string;
  controller?: Controller;
  /** The contract's device networks, to anchor it to one. */
  networks?: NetworkOption[];
  onCreated?: (name: string, secret: string) => void;
  trigger?: ReactNode;
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
}) {
  const t = useTranslations('devices.controllerForm');
  const [openState, setOpenState] = useState(false);
  const open = openProp ?? openState;
  const setOpen = onOpenChange ?? setOpenState;

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      {trigger && <DialogTrigger asChild>{trigger}</DialogTrigger>}
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle>
            {controller ? t('editTitle') : t('createTitle')}
          </DialogTitle>
          <DialogDescription>
            {controller ? t('editDescription') : t('createDescription')}
          </DialogDescription>
        </DialogHeader>
        {/* Mounted only while open, so every opening starts from a clean form. */}
        <ControllerForm
          contractId={contractId}
          controller={controller}
          networks={networks}
          onSaved={(name, secret) => {
            setOpen(false);
            if (secret) onCreated?.(name, secret);
          }}
        />
      </DialogContent>
    </Dialog>
  );
}

function ControllerForm({
  contractId,
  controller,
  networks,
  onSaved,
}: {
  contractId: string;
  controller?: Controller;
  networks: NetworkOption[];
  onSaved: (name: string, secret?: string) => void;
}) {
  const t = useTranslations('devices.controllerForm');
  const locale = useLocale();
  // Controlled: React resets the form after a failed submit.
  const [values, setValues] = useState({
    name: controller?.name ?? '',
    description: controller?.description ?? '',
    ipAddress: controller?.ipAddress ?? '',
    connectivity: controller?.connectivity ?? ('online' as Connectivity),
    // A new controller starts on the contract's network when there is only one.
    networkId:
      (controller
        ? controller.networkId
        : networks.length === 1
          ? networks[0]!.id
          : null) ?? '',
  });
  const set = (name: keyof typeof values) => (value: string) =>
    setValues((current) => ({ ...current, [name]: value }));
  const [state, action, pending] = useActionState<
    ControllerFormState,
    FormData
  >(async (previous, form) => {
    const next = await saveController(previous, form);
    if (next.saved) {
      if (controller) toast.success(t('saved'));
      onSaved(values.name.trim(), next.secret);
    }
    return next;
  }, {});
  const network = useTranslations('devices.networkField');
  const invalid = (name: 'name' | 'description' | 'ipAddress') =>
    !!state.invalid?.includes(name) ||
    !!state.taken?.includes(name as 'name' | 'ipAddress') ||
    (name === 'ipAddress' && !!state.outside);
  const error = (name: 'name' | 'description' | 'ipAddress') =>
    state.taken?.includes(name as 'name' | 'ipAddress')
      ? t(`errors.${name}Taken`)
      : name === 'ipAddress' && state.outside
        ? network('ipOutside')
        : t(`errors.${name}`);

  return (
    <form action={action}>
      <input type="hidden" name="locale" value={locale} />
      <input type="hidden" name="contractId" value={contractId} />
      {controller && (
        <input type="hidden" name="controllerId" value={controller.id} />
      )}
      <FieldGroup>
        {state.error && (
          <Alert variant="destructive">
            <AlertDescription>{t(`errors.${state.error}`)}</AlertDescription>
          </Alert>
        )}
        <Field data-invalid={invalid('name')}>
          <FieldLabel htmlFor="controller-name">{t('name')}</FieldLabel>
          <Input
            id="controller-name"
            name="name"
            value={values.name}
            onChange={(event) => set('name')(event.target.value)}
            placeholder={t('namePlaceholder')}
            minLength={2}
            maxLength={60}
            required
            autoFocus
            aria-invalid={invalid('name')}
          />
          {invalid('name') && <FieldError>{error('name')}</FieldError>}
        </Field>
        <Field data-invalid={invalid('ipAddress')}>
          <FieldLabel htmlFor="controller-ip">{t('ipAddress')}</FieldLabel>
          <Input
            id="controller-ip"
            name="ipAddress"
            value={values.ipAddress}
            onChange={(event) => set('ipAddress')(event.target.value)}
            placeholder="192.168.1.10"
            inputMode="decimal"
            autoComplete="off"
            required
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
          id="controller-network"
          networks={networks}
          value={values.networkId}
          onChange={set('networkId')}
          error={networkError(state)}
        />
        <FieldSet>
          <FieldLegend variant="label">{t('connectivity')}</FieldLegend>
          <div className="grid gap-2 sm:grid-cols-2">
            {(['online', 'ble_only'] as const).map((value) => (
              <label
                key={value}
                className="has-checked:border-primary has-checked:bg-primary/5 flex cursor-pointer items-start gap-3 rounded-lg border p-3"
              >
                <input
                  type="radio"
                  name="connectivity"
                  value={value}
                  checked={values.connectivity === value}
                  onChange={() => set('connectivity')(value)}
                  className="accent-primary mt-0.5"
                />
                <span className="grid gap-0.5">
                  <span className="text-sm font-medium">
                    {t(`connectivities.${value}`)}
                  </span>
                  <span className="text-muted-foreground text-xs">
                    {t(`connectivityDescriptions.${value}`)}
                  </span>
                </span>
              </label>
            ))}
          </div>
        </FieldSet>
        <Field data-invalid={invalid('description')}>
          <FieldLabel htmlFor="controller-description">
            {t('description')}
            <span className="text-muted-foreground font-normal">
              {t('optional')}
            </span>
          </FieldLabel>
          <Textarea
            id="controller-description"
            name="description"
            value={values.description}
            onChange={(event) => set('description')(event.target.value)}
            placeholder={t('descriptionPlaceholder')}
            maxLength={500}
            rows={2}
            aria-invalid={invalid('description')}
          />
        </Field>
      </FieldGroup>

      <DialogFooter className="mt-6">
        <DialogClose asChild>
          <Button type="button" variant="outline" disabled={pending}>
            {t('cancel')}
          </Button>
        </DialogClose>
        <Button type="submit" disabled={pending}>
          {pending && <Loader2Icon className="animate-spin" />}
          {controller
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
