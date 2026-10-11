import {
  parsePhoneNumberFromString,
  type CountryCode,
} from 'libphonenumber-js';

/** Numbers written without a country code are read as Venezuelan. */
export const DEFAULT_PHONE_COUNTRY: CountryCode = 'VE';

/**
 * Normalises a phone number to E.164 (e.g. "0412-123 4567" → "+584121234567").
 * Returns null if it isn't a valid number. Phones are the app login, so they are
 * always stored in this single format.
 */
export function normalizePhone(
  input: string,
  defaultCountry: CountryCode = DEFAULT_PHONE_COUNTRY,
): string | null {
  const parsed = parsePhoneNumberFromString(input, defaultCountry);
  return parsed?.isValid() ? parsed.number : null;
}
