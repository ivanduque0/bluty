export interface AppSessionSettings {
  refreshTokenTtlDays: number;
}

/** DI token for the app session settings. */
export const APP_SESSION_SETTINGS = Symbol('APP_SESSION_SETTINGS');
