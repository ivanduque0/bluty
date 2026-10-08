export const CMS_ROLES = ['super_admin', 'staff'] as const;
export type CmsRole = (typeof CMS_ROLES)[number];
