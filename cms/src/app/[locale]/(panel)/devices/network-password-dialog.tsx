'use client';

import { useLocale, useTranslations } from 'next-intl';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { getNetworkPassword } from './actions';
import { CopyValue } from './copy-value';
import { PasswordGateDialog } from './password-gate-dialog';

/** A network's Wi-Fi password, after the user confirms their own (ADR-0014). */
export function NetworkPasswordDialog({
  contractId,
  network,
  open,
  onOpenChange,
}: {
  contractId: string;
  network: { id: string; name: string; ssid: string };
  open: boolean;
  onOpenChange: (open: boolean) => void;
}) {
  const t = useTranslations('devices.networks.password');
  const data = useTranslations('devices.deviceData');
  const locale = useLocale();

  return (
    <PasswordGateDialog
      title={t('title', { name: network.name })}
      description={t('description')}
      shownDescription={t('shownDescription', { ssid: network.ssid })}
      submitLabel={t('submit')}
      notFound={t('notFound')}
      request={(password) =>
        getNetworkPassword(
          { contractId, networkId: network.id },
          password,
          locale,
        )
      }
      open={open}
      onOpenChange={onOpenChange}
    >
      {({ password }) => (
        <>
          <CopyValue label={data('wifiPassword')} value={password} />
          <Alert>
            <AlertDescription>{t('warning')}</AlertDescription>
          </Alert>
        </>
      )}
    </PasswordGateDialog>
  );
}
