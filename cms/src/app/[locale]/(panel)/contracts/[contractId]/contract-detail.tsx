import {
  CalendarIcon,
  ClockIcon,
  MapPinIcon,
  PencilIcon,
  Trash2Icon,
} from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { getFormatter, getTranslations } from 'next-intl/server';
import { notFound } from 'next/navigation';
import type { ReactNode } from 'react';
import { z } from 'zod';
import { PageHeader } from '@/components/page/page-header';
import { RestrictionsCard } from '@/components/restrictions/restrictions-card';
import { Button } from '@/components/ui/button';
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card';
import { ApiError } from '@/lib/api/errors';
import { serverApi, unwrap } from '@/lib/api/server-api';
import { restrictionRows } from '@/lib/restrictions/rows';
import { ContractFormDialog } from '../contract-form-dialog';
import { DeleteContractDialog } from '../delete-contract-dialog';
import { GatesSection } from './gates-section';

/** Header, details, member limits, gates and restrictions of one contract. Reads the session: render inside <Suspense>. */
export async function ContractDetail({ contractId }: { contractId: string }) {
  const api = await serverApi();
  // Anything that isn't a UUID can't be a contract (and the API would answer 400).
  if (!z.uuid().safeParse(contractId).success) notFound();

  const notFoundOn404 = (error: unknown): never => {
    if (error instanceof ApiError && error.status === 404) notFound();
    throw error;
  };
  const params = { params: { path: { contractId } } };
  const [contract, gates, restrictions] = await Promise.all([
    api.GET('/cms/contracts/{contractId}', params).then(unwrap),
    api.GET('/cms/contracts/{contractId}/gates', params).then(unwrap),
    api.GET('/cms/contracts/{contractId}/restrictions', params).then(unwrap),
  ]).catch(notFoundOn404);

  const [t, format] = await Promise.all([
    getTranslations('contracts'),
    getFormatter(),
  ]);
  const date = (value: string) =>
    format.dateTime(new Date(value), { dateStyle: 'long' });

  return (
    <>
      <PageHeader
        title={contract.name}
        description={contract.address ?? t('noAddress')}
        breadcrumbs={[
          { label: t('title'), href: '/contracts' },
          { label: contract.name },
        ]}
        actions={
          <>
            <ContractFormDialog
              contract={contract}
              trigger={
                <Button variant="outline">
                  <PencilIcon />
                  {t('detail.edit')}
                </Button>
              }
            />
            <DeleteContractDialog
              contractId={contract.id}
              name={contract.name}
              backToList
              trigger={
                <Button variant="outline" className="text-destructive">
                  <Trash2Icon />
                  {t('delete.button')}
                </Button>
              }
            />
          </>
        }
      />

      <div className="grid gap-4 lg:grid-cols-2">
        <Card>
          <CardHeader>
            <CardTitle>{t('detail.details')}</CardTitle>
          </CardHeader>
          <CardContent>
            <dl className="divide-y">
              <DetailRow icon={MapPinIcon} label={t('detail.address')}>
                {contract.address ?? (
                  <span className="text-muted-foreground">
                    {t('noAddress')}
                  </span>
                )}
              </DetailRow>
              <DetailRow icon={ClockIcon} label={t('timezone')}>
                {contract.timezone}
              </DetailRow>
              <DetailRow icon={CalendarIcon} label={t('detail.createdAt')}>
                {date(contract.createdAt)}
              </DetailRow>
              <DetailRow icon={CalendarIcon} label={t('detail.updatedAt')}>
                {date(contract.updatedAt)}
              </DetailRow>
            </dl>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle>{t('limits')}</CardTitle>
            <CardDescription>{t('detail.limitsDescription')}</CardDescription>
          </CardHeader>
          <CardContent>
            <dl className="grid grid-cols-3 gap-3">
              <Limit
                value={contract.maxPrimaryPerUnit}
                label={t('form.primary')}
              />
              <Limit
                value={contract.maxSecondaryPerUnit}
                label={t('form.secondary')}
              />
              <Limit
                value={contract.maxEmployeePerUnit}
                label={t('form.employee')}
              />
            </dl>
          </CardContent>
        </Card>
      </div>

      <div className="mt-4 grid items-start gap-4 lg:grid-cols-2">
        <GatesSection contract={contract} gates={gates} />
        <RestrictionsCard
          level={{ scope: 'contract', contractId: contract.id }}
          rows={restrictionRows(gates, restrictions)}
        />
      </div>
    </>
  );
}

function DetailRow({
  icon: Icon,
  label,
  children,
}: {
  icon: LucideIcon;
  label: string;
  children: ReactNode;
}) {
  return (
    <div className="flex items-start gap-3 py-3 first:pt-0 last:pb-0">
      <Icon className="text-muted-foreground mt-0.5 size-4 shrink-0" />
      <dt className="text-muted-foreground w-36 shrink-0">{label}</dt>
      <dd className="min-w-0 break-words">{children}</dd>
    </div>
  );
}

function Limit({ value, label }: { value: number; label: string }) {
  return (
    // Label first in the markup (as <dl> requires), number first on screen.
    <div className="bg-muted/50 flex flex-col-reverse gap-1 rounded-lg p-4">
      <dt className="text-muted-foreground text-xs">{label}</dt>
      <dd className="text-3xl font-semibold tabular-nums">{value}</dd>
    </div>
  );
}
