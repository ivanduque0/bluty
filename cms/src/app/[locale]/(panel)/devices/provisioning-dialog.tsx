'use client';

import { useLocale, useTranslations } from 'next-intl';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { getProvisioning, type Provisioning } from './actions';
import {
  BROKER_IP_PLACEHOLDER,
  controllerProvisionCommand,
  CopyValue,
  NetworkValues,
  ProvisionSteps,
} from './copy-value';
import { PasswordGateDialog } from './password-gate-dialog';

/**
 * The controller's current secret, gates, IP, network and pair keys, to provision its
 * board without rotating anything, so no phone has to sync again (ADR-0013, ADR-0014).
 * Asks for the user's password first; closing forgets everything.
 */
export function ProvisioningDialog({
  contractId,
  controller,
  actuatorNames = {},
  open,
  onOpenChange,
}: {
  contractId: string;
  controller: { id: string; name: string };
  /** Actuator id → its gate's name, to label the pair keys. */
  actuatorNames?: Record<string, string>;
  open: boolean;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations('devices.provisioning');
  const locale = useLocale();

  return (
    <PasswordGateDialog
      title={t('title', { name: controller.name })}
      description={t('description')}
      shownDescription={t('shownDescription')}
      submitLabel={t('submit')}
      notFound={t('notFound')}
      request={(password) =>
        getProvisioning(
          { contractId, controllerId: controller.id },
          password,
          locale,
        )
      }
      open={open}
      onOpenChange={onOpenChange}
    >
      {(data) => <ProvisioningData data={data} actuatorNames={actuatorNames} />}
    </PasswordGateDialog>
  );
}

function ProvisioningData({
  data,
  actuatorNames,
}: {
  data: Provisioning;
  actuatorNames: Record<string, string>;
}) {
  const t = useTranslations('devices.provisioning');
  const values = useTranslations('devices.deviceData');

  return (
    <>
      <Value label={t('controllerId')} value={data.controllerId} />
      <Value label={t('secret')} value={data.secret} />
      <div>
        <p className="text-sm font-medium">{t('gates')}</p>
        {data.gateIds.map((gateId) => (
          <code key={gateId} className="block font-mono text-sm">
            {gateId}
          </code>
        ))}
      </div>
      {data.gateIds.length > 0 ? (
        <ProvisionSteps
          data={data}
          folder="firmware/controller"
          command={controllerProvisionCommand(data)}
          before={
            data.connectivity === 'online'
              ? t('onlineSteps', {
                  id: data.controllerId,
                  placeholder: BROKER_IP_PLACEHOLDER,
                })
              : undefined
          }
        />
      ) : (
        <Alert variant="destructive">
          <AlertDescription>{t('noGates')}</AlertDescription>
        </Alert>
      )}
      <CopyValue label={values('ipAddress')} value={data.ipAddress} />
      <NetworkValues network={data.network} />
      {data.actuators.length > 0 && (
        <section className="flex flex-col gap-2">
          <h3 className="text-sm font-semibold">{t('actuators')}</h3>
          {data.actuators.map((actuator) => (
            <div
              key={actuator.actuatorId}
              className="flex flex-col gap-2 rounded-lg border p-3"
            >
              <p className="text-sm font-semibold">
                {actuatorNames[actuator.actuatorId] ?? actuator.actuatorId}
              </p>
              <CopyValue label={t('gateId')} value={actuator.gateId} />
              <CopyValue
                label={values('ipAddress')}
                value={actuator.ipAddress}
              />
              <CopyValue label={values('localKey')} value={actuator.localKey} />
            </div>
          ))}
        </section>
      )}
      <Alert>
        <AlertDescription>{t('warning')}</AlertDescription>
      </Alert>
    </>
  );
}

function Value({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <p className="text-sm font-medium">{label}</p>
      <code className="font-mono text-sm break-all select-all">{value}</code>
    </div>
  );
}
