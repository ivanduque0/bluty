import {
  Building2Icon,
  MousePointerClickIcon,
  ShieldAlertIcon,
} from 'lucide-react';
import { getTranslations } from 'next-intl/server';
import { ContractPicker } from '@/components/page/contract-picker';
import { EmptyState } from '@/components/page/empty-state';
import { Button } from '@/components/ui/button';
import { Link } from '@/i18n/navigation';
import { serverApi, unwrap } from '@/lib/api/server-api';
import { isSuperAdmin } from '@/lib/auth/current-user';
import { ActuatorsSection } from './actuators-section';
import { ControllersSection } from './controllers-section';
import { NetworksSection } from './networks-section';

/** The contract picker and, once one is chosen, its devices. Reads the session: render inside <Suspense>. */
export async function DevicesView({ contractId }: { contractId?: string }) {
  const api = await serverApi();
  const [t, superAdmin] = await Promise.all([
    getTranslations('devices'),
    isSuperAdmin(),
  ]);
  // The API refuses staff too; this explains why instead of failing (e.g. an old link).
  if (!superAdmin) {
    return (
      <EmptyState
        icon={ShieldAlertIcon}
        title={t('forbidden')}
        description={t('forbiddenDescription')}
      />
    );
  }
  const contracts = await api.GET('/cms/contracts').then(unwrap);

  if (contracts.length === 0) {
    return (
      <EmptyState
        icon={Building2Icon}
        title={t('noContracts')}
        description={t('noContractsDescription')}
        action={
          <Button asChild>
            <Link href="/contracts">{t('goToContracts')}</Link>
          </Button>
        }
      />
    );
  }

  // With a single contract there is nothing to choose. An unknown id chooses nothing.
  const contract =
    contracts.find((c) => c.id === contractId) ??
    (contracts.length === 1 ? contracts[0] : undefined);

  return (
    <div className="space-y-6">
      <ContractPicker
        pathname="/devices"
        contracts={contracts}
        selectedId={contract?.id}
      />
      {contract ? (
        // Keyed: switching contracts closes anything left open.
        <ContractDevices key={contract.id} contractId={contract.id} />
      ) : (
        <EmptyState
          icon={MousePointerClickIcon}
          title={t('pickContract')}
          description={t('pickContractDescription')}
        />
      )}
    </div>
  );
}

async function ContractDevices({ contractId }: { contractId: string }) {
  const api = await serverApi();
  const path = { params: { path: { contractId } } };
  const [controllers, actuators, gates, networks] = await Promise.all([
    api.GET('/cms/contracts/{contractId}/controllers', path).then(unwrap),
    api.GET('/cms/contracts/{contractId}/actuators', path).then(unwrap),
    api.GET('/cms/contracts/{contractId}/gates', path).then(unwrap),
    api.GET('/cms/contracts/{contractId}/device-networks', path).then(unwrap),
  ]);
  // One call per controller: a building has a handful of them.
  const linkLists = await Promise.all(
    controllers.map((controller) =>
      api
        .GET(
          '/cms/contracts/{contractId}/controllers/{controllerId}/actuators',
          {
            params: { path: { contractId, controllerId: controller.id } },
          },
        )
        .then(unwrap),
    ),
  );
  const links = Object.fromEntries(
    controllers.map((controller, index) => [
      controller.id,
      linkLists[index]!.map((link) => link.actuatorId),
    ]),
  );
  const controllerCount: Record<string, number> = {};
  for (const actuatorIds of Object.values(links)) {
    for (const id of actuatorIds)
      controllerCount[id] = (controllerCount[id] ?? 0) + 1;
  }
  const gateName = (id: string) =>
    gates.find((gate) => gate.id === id)?.name ?? '—';
  const networkOptions = networks.map(({ id, name }) => ({ id, name }));
  const networkName = (id: string | null) =>
    networks.find((network) => network.id === id)?.name ?? null;

  return (
    <div className="space-y-4">
      <NetworksSection
        contractId={contractId}
        networks={networks}
        deviceNetworkIds={[...controllers, ...actuators].map(
          (device) => device.networkId,
        )}
      />
      <ControllersSection
        contractId={contractId}
        controllers={controllers}
        actuators={actuators.map((actuator) => ({
          id: actuator.id,
          gateName: gateName(actuator.gateId),
          ipAddress: actuator.ipAddress,
          networkId: actuator.networkId,
          networkName: networkName(actuator.networkId),
        }))}
        networks={networkOptions}
        links={links}
      />
      <ActuatorsSection
        contractId={contractId}
        actuators={actuators}
        gates={gates}
        networks={networkOptions}
        controllerCount={controllerCount}
        controllerNames={Object.fromEntries(
          controllers.map((controller) => [controller.id, controller.name]),
        )}
      />
    </div>
  );
}
