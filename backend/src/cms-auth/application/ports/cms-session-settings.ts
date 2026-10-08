export interface CmsSessionSettings {
  refreshTokenTtlDays: number;
}

/** DI token for the CMS session settings. */
export const CMS_SESSION_SETTINGS = Symbol('CMS_SESSION_SETTINGS');
