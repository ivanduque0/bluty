import { isSuperAdmin } from '@/lib/auth/current-user';
import { TechnicalNavGroup } from './app-sidebar';

/** The technical sections (devices), shown to super admins only. Render inside <Suspense>. */
export async function SuperAdminNav() {
  return (await isSuperAdmin()) ? <TechnicalNavGroup /> : null;
}
