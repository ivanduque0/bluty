'use client';

import { CheckIcon, CopyIcon } from 'lucide-react';
import { useLocale, useTranslations } from 'next-intl';
import { useState } from 'react';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { Button } from '@/components/ui/button';
import { getProvisioning, type Provisioning } from './actions';
import { CopyValue, NetworkValues } from './copy-value';
import { PasswordGateDialog } from './password-gate-dialog';

/** The command firmware/FLASHING.md runs to build the controller's NVS image. */
function provisionCommand({ controllerId, secret, gateIds }: Provisioning) {
  const gates = gateIds.map((gateId) => ` --gate ${gateId}`).join('');
  // "=": a base64url secret may start with "-", which argparse would read as an option.
  return `python tools/provision.py --controller-id ${controllerId} --secret=${secret}${gates} --output ~/nvs.bin`;
}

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
  const [copied, setCopied] = useState(false);
  const command = data.gateIds.length > 0 ? provisionCommand(data) : null;
  const copy = async () => {
    if (!command) return;
    await navigator.clipboard.writeText(command);
    setCopied(true);
  };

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
      {command ? (
        <div>
          <p className="text-sm font-medium">{t('command')}</p>
          <div className="bg-muted flex items-start gap-2 rounded-lg p-3">
            <code className="min-w-0 flex-1 font-mono text-xs break-all select-all">
              {command}
            </code>
            <Button
              type="button"
              variant="outline"
              size="sm"
              onClick={copy}
              aria-label={t('copyCommand')}
            >
              {copied ? <CheckIcon /> : <CopyIcon />}
              {copied ? t('copied') : t('copy')}
            </Button>
          </div>
        </div>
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
