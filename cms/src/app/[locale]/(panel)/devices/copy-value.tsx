'use client';

import { CheckIcon, CopyIcon } from 'lucide-react';
import { useTranslations } from 'next-intl';
import { useState } from 'react';
import { Button } from '@/components/ui/button';

/** A labelled value (an IP, a password, a key) with a button that copies it. */
export function CopyValue({ label, value }: { label: string; value: string }) {
  const t = useTranslations('devices.deviceData');
  const [copied, setCopied] = useState(false);

  const copy = async () => {
    await navigator.clipboard.writeText(value);
    setCopied(true);
  };

  return (
    <div className="flex items-end gap-2">
      <div className="min-w-0 flex-1">
        <p className="text-sm font-medium">{label}</p>
        <code className="font-mono text-sm break-all select-all">{value}</code>
      </div>
      <Button
        type="button"
        variant="ghost"
        size="icon-sm"
        onClick={copy}
        aria-label={t('copyValue', { label })}
        title={copied ? t('copied') : t('copy')}
      >
        {copied ? <CheckIcon /> : <CopyIcon />}
      </Button>
    </div>
  );
}

/** The Wi-Fi settings a device gets when provisioned (ADR-0014), each one copyable. */
export function NetworkValues({
  network,
}: {
  network: { ssid: string; password: string; netmask: string; gateway: string };
}) {
  const t = useTranslations('devices.deviceData');

  return (
    <section className="flex flex-col gap-2 rounded-lg border p-3">
      <h3 className="text-sm font-semibold">{t('network')}</h3>
      <CopyValue label={t('ssid')} value={network.ssid} />
      <CopyValue label={t('wifiPassword')} value={network.password} />
      <CopyValue label={t('netmask')} value={network.netmask} />
      <CopyValue label={t('gateway')} value={network.gateway} />
    </section>
  );
}
