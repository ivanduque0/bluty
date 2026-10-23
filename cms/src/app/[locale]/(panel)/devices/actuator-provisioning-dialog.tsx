'use client';

import { useLocale, useTranslations } from 'next-intl';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { getActuatorProvisioning } from './actions';
import { CopyValue, NetworkValues, ProvisionSteps } from './copy-value';
import { PasswordGateDialog } from './password-gate-dialog';

/**
 * The actuator's IP, network and the keys of the controllers that drive it, to provision
 * its board without rotating anything (ADR-0014). Password first, like the controller's.
 */
export function ActuatorProvisioningDialog({
  contractId,
  actuator,
  controllerNames,
  open,
  onOpenChange,
}: {
  contractId: string;
  actuator: { id: string; gateName: string };
  /** Controller id → name, to label its pair keys. */
  controllerNames: Record<string, string>;
  open: boolean;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations('devices.actuatorProvisioning');
  const values = useTranslations('devices.deviceData');
  const locale = useLocale();

  return (
    <PasswordGateDialog
      title={t('title', { gate: actuator.gateName })}
      description={t('description')}
      shownDescription={t('shownDescription')}
      submitLabel={t('submit')}
      notFound={t('notFound')}
      request={(password) =>
        getActuatorProvisioning(
          { contractId, actuatorId: actuator.id },
          password,
          locale,
        )
      }
      open={open}
      onOpenChange={onOpenChange}
    >
      {(data) => (
        <>
          <CopyValue label={t('actuatorId')} value={data.actuatorId} />
          {data.controllers.length > 0 && (
            <ProvisionSteps data={data} folder="firmware/actuator" />
          )}
          <CopyValue label={values('ipAddress')} value={data.ipAddress} />
          <NetworkValues network={data.network} />
          <section className="flex flex-col gap-2">
            <h3 className="text-sm font-semibold">{t('controllers')}</h3>
            {data.controllers.length === 0 && (
              <p className="text-muted-foreground text-sm">
                {t('noControllers')}
              </p>
            )}
            {data.controllers.map((controller) => (
              <div
                key={controller.controllerId}
                className="flex flex-col gap-2 rounded-lg border p-3"
              >
                <p className="text-sm font-semibold">
                  {controllerNames[controller.controllerId] ??
                    controller.controllerId}
                </p>
                <CopyValue
                  label={t('controllerId')}
                  value={controller.controllerId}
                />
                <CopyValue
                  label={values('ipAddress')}
                  value={controller.ipAddress}
                />
                <CopyValue
                  label={values('localKey')}
                  value={controller.localKey}
                />
              </div>
            ))}
          </section>
          <Alert>
            <AlertDescription>{t('warning')}</AlertDescription>
          </Alert>
        </>
      )}
    </PasswordGateDialog>
  );
}
