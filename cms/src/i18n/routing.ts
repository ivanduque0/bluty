import { defineRouting } from 'next-intl/routing';

/**
 * English by default, Spanish for the administrators in Venezuela. A browser set to
 * Spanish is sent to the Spanish pages on its first visit (next-intl's locale detection).
 */
export const routing = defineRouting({
  locales: ['en', 'es'],
  defaultLocale: 'en',
  // /contracts in English, /es/contracts in Spanish.
  localePrefix: 'as-needed',
});

export type Locale = (typeof routing.locales)[number];
