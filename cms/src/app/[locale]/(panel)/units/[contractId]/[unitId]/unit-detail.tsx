import { PencilIcon, Trash2Icon } from 'lucide-react';
import { getTranslations } from 'next-intl/server';
import { notFound } from 'next/navigation';
import { z } from 'zod';
import { PageHeader } from '@/components/page/page-header';
import { Button } from '@/components/ui/button';
import { ApiError } from '@/lib/api/errors';
import { serverApi, unwrap } from '@/lib/api/server-api';
import { DeleteUnitDialog, UnitFormDialog } from '../../unit-dialogs';
import { MembersSection } from './members-section';

/** Header and members of one unit. Reads the session: render inside <Suspense>. */
export async function UnitDetail({
  contractId,
  unitId,
}: {
  contractId: string;
  unitId: string;
}) {
  const api = await serverApi();
  // Anything that isn't a UUID can't be a unit (and the API would answer 400).
  const uuid = z.uuid();
  if (!uuid.safeParse(contractId).success || !uuid.safeParse(unitId).success) {
    notFound();
  }

  const notFoundOn404 = (error: unknown): never => {
    if (error instanceof ApiError && error.status === 404) notFound();
    throw error;
  };
  // The API has no "get one unit": it comes from the contract's list.
  const [contract, units, members, t] = await Promise.all([
    api
      .GET('/cms/contracts/{contractId}', {
        params: { path: { contractId } },
      })
      .then(unwrap),
    api
      .GET('/cms/contracts/{contractId}/units', {
        params: { path: { contractId } },
      })
      .then(unwrap),
    api
      .GET('/cms/contracts/{contractId}/units/{unitId}/members', {
        params: { path: { contractId, unitId } },
      })
      .then(unwrap),
    getTranslations('units'),
  ]).catch(notFoundOn404);
  const unit = units.find((u) => u.id === unitId);
  if (!unit) notFound();

  return (
    <>
      <PageHeader
        title={unit.label}
        description={contract.name}
        breadcrumbs={[
          { label: t('title'), href: '/units' },
          { label: contract.name, href: `/units?contract=${contract.id}` },
          { label: unit.label },
        ]}
        actions={
          <>
            <UnitFormDialog
              contractId={contract.id}
              unit={unit}
              trigger={
                <Button variant="outline">
                  <PencilIcon />
                  {t('rename')}
                </Button>
              }
            />
            <DeleteUnitDialog
              unit={unit}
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
      <MembersSection contract={contract} unitId={unit.id} members={members} />
    </>
  );
}
