'use client';

import {
  CarIcon,
  DoorOpenIcon,
  FootprintsIcon,
  PencilIcon,
  PlusIcon,
  Trash2Icon,
} from 'lucide-react';
import { useFormatter, useLocale, useTranslations } from 'next-intl';
import { useState, type ReactNode } from 'react';
import { toast } from 'sonner';
import { ConfirmDialog } from '@/components/page/confirm-dialog';
import { NameFormDialog } from '@/components/page/name-form-dialog';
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
import { FieldLegend, FieldSet } from '@/components/ui/field';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import type { components } from '@/lib/api/schema';
import { deleteGate, saveGate } from './gate-actions';

type Contract = components['schemas']['ContractResponseDto'];
type Gate = components['schemas']['GateResponseDto'];

const TYPE_ICONS = { vehicle: CarIcon, pedestrian: FootprintsIcon };

/** The gates of a contract, on its page: create, edit and delete. */
export function GatesSection({
  contract,
  gates,
}: {
  contract: Contract;
  gates: Gate[];
}) {
  const t = useTranslations('gates');

  return (
    <Card>
      <CardHeader>
        <CardTitle>{t('title')}</CardTitle>
        <CardDescription>{t('description')}</CardDescription>
        <CardAction>
          <GateFormDialog
            contractId={contract.id}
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
        {gates.length === 0 ? (
          <div className="text-muted-foreground flex flex-col items-center gap-2 rounded-lg border border-dashed py-10 text-center text-sm">
            <DoorOpenIcon className="size-5" />
            <p className="text-foreground font-medium">{t('empty')}</p>
            <p className="max-w-sm">{t('emptyDescription')}</p>
          </div>
        ) : (
          <div className="overflow-hidden rounded-lg border">
            <Table>
              <TableHeader>
                <TableRow className="bg-muted/50 hover:bg-muted/50">
                  <TableHead className="pl-4">{t('name')}</TableHead>
                  <TableHead>{t('type')}</TableHead>
                  <TableHead>{t('createdAt')}</TableHead>
                  <TableHead className="w-12 pr-4">
                    <span className="sr-only">{t('actions')}</span>
                  </TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {gates.map((gate) => (
                  <GateRow key={gate.id} gate={gate} contract={contract} />
                ))}
              </TableBody>
            </Table>
          </div>
        )}
      </CardContent>
    </Card>
  );
}

function GateRow({ gate, contract }: { gate: Gate; contract: Contract }) {
  const t = useTranslations('gates');
  const format = useFormatter();
  const [dialog, setDialog] = useState<'edit' | 'delete' | null>(null);
  const onOpenChange = (open: boolean) => !open && setDialog(null);
  const TypeIcon = TYPE_ICONS[gate.type];

  return (
    <TableRow>
      <TableCell className="pl-4">
        <div className="flex items-center gap-3">
          <div className="bg-accent text-accent-foreground flex size-8 shrink-0 items-center justify-center rounded-lg">
            <TypeIcon className="size-4" />
          </div>
          <span className="truncate font-medium">{gate.name}</span>
        </div>
      </TableCell>
      <TableCell>{t(`types.${gate.type}`)}</TableCell>
      <TableCell className="text-muted-foreground">
        {/* In the building's own time zone. */}
        {format.dateTime(new Date(gate.createdAt), {
          dateStyle: 'medium',
          timeZone: contract.timezone,
        })}
      </TableCell>
      <TableCell className="pr-4 text-right">
        <RowActions
          label={t('rowActions', { name: gate.name })}
          actions={[
            {
              label: t('edit'),
              icon: PencilIcon,
              onSelect: () => setDialog('edit'),
            },
            {
              label: t('delete.button'),
              icon: Trash2Icon,
              onSelect: () => setDialog('delete'),
              destructive: true,
            },
          ]}
        />
        <GateFormDialog
          contractId={contract.id}
          gate={gate}
          open={dialog === 'edit'}
          onOpenChange={onOpenChange}
        />
        <DeleteGateDialog
          gate={gate}
          open={dialog === 'delete'}
          onOpenChange={onOpenChange}
        />
      </TableCell>
    </TableRow>
  );
}

function GateFormDialog({
  contractId,
  gate,
  trigger,
  open,
  onOpenChange,
}: {
  contractId: string;
  gate?: Gate;
  trigger?: ReactNode;
  open?: boolean;
  onOpenChange?: (open: boolean) => void;
}) {
  return (
    <NameFormDialog
      namespace="gates.form"
      action={saveGate}
      hidden={gate ? { contractId, gateId: gate.id } : { contractId }}
      current={gate?.name}
      maxLength={80}
      trigger={trigger}
      open={open}
      onOpenChange={onOpenChange}
    >
      <GateTypeField current={gate?.type} />
    </NameFormDialog>
  );
}

/** Mounted only while the dialog is open, so it starts from the current type. */
function GateTypeField({ current = 'vehicle' }: { current?: Gate['type'] }) {
  const t = useTranslations('gates');
  const [type, setType] = useState(current);

  return (
    <FieldSet>
      <FieldLegend variant="label">{t('type')}</FieldLegend>
      <div className="grid gap-2 sm:grid-cols-2">
        {(['vehicle', 'pedestrian'] as const).map((value) => (
          <label
            key={value}
            className="has-checked:border-primary has-checked:bg-primary/5 flex cursor-pointer items-start gap-3 rounded-lg border p-3"
          >
            <input
              type="radio"
              name="type"
              value={value}
              // Not `checked`: React resets the form after each submit, and this is what
              // it resets to, so a failed save keeps the choice.
              defaultChecked={type === value}
              onChange={() => setType(value)}
              className="accent-primary mt-0.5"
            />
            <span className="grid gap-0.5">
              <span className="text-sm font-medium">{t(`types.${value}`)}</span>
              <span className="text-muted-foreground text-xs">
                {t(`typeDescriptions.${value}`)}
              </span>
            </span>
          </label>
        ))}
      </div>
    </FieldSet>
  );
}

function DeleteGateDialog({
  gate,
  open,
  onOpenChange,
}: {
  gate: Gate;
  open: boolean;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations('gates.delete');
  const locale = useLocale();

  return (
    <ConfirmDialog
      title={t('title', { name: gate.name })}
      description={t('description')}
      confirmLabel={t('confirm')}
      pendingLabel={t('deleting')}
      cancelLabel={t('cancel')}
      open={open}
      onOpenChange={onOpenChange}
      onConfirm={async () => {
        const error = await deleteGate(gate.contractId, gate.id, locale);
        if (error) {
          toast.error(t(error));
          return false;
        }
        toast.success(t('done', { name: gate.name }));
        return true;
      }}
    />
  );
}
