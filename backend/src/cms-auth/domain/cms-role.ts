export const CMS_ROLES = ['super_admin', 'staff', 'technician'] as const;
export type CmsRole = (typeof CMS_ROLES)[number];

/**
 * Roles that use the CMS. A technician isn't one: they only program boards, with the
 * routes that name the role (docs/architecture.md, section 5).
 */
export const CMS_PANEL_ROLES: readonly CmsRole[] = ['super_admin', 'staff'];
