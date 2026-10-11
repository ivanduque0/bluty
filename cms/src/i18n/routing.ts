import { defineRouting } from 'next-intl/routing';

/** Spanish for the administrators in Venezuela, English for everyone else. */
export const routing = defineRouting({
  locales: ['es', 'en'],
  defaultLocale: 'es',
  // /contracts in Spanish, /en/contracts in English.
  localePrefix: 'as-needed',
});

export type Locale = (typeof routing.locales)[number];
