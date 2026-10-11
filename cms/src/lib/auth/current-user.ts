import 'server-only';
import { cache } from 'react';
import { serverApi, unwrap } from '@/lib/api/server-api';

/**
 * The logged-in CMS user, fetched once per request however many components ask (the
 * user menu, the super-admin navigation, pages that check the role). Like serverApi(),
 * it reads the session: call it inside <Suspense>.
 */
export const currentUser = cache(async () => {
  const api = await serverApi();
  return api.GET('/cms/auth/me').then(unwrap);
});

export const isSuperAdmin = async () =>
  (await currentUser()).role === 'super_admin';
