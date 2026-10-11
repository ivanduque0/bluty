import { getLocale } from 'next-intl/server';
import { redirect } from '@/i18n/navigation';

/** The panel starts at the list of contracts. */
export default async function PanelHome() {
  redirect({ href: '/contracts', locale: await getLocale() });
}
