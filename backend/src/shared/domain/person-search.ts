import { normalizePhone } from './phone.js';

/**
 * What a CMS search for a person looks for, from what the admin typed: their name or
 * their phone (the access log and the people search use it alike; ADR-0009).
 */
export interface PersonSearch {
  /** Matched within the person's name, ignoring accents and case. */
  name: string;
  /**
   * Digits matched within the stored E.164 phone ("+584121234567"), or null when the
   * text doesn't look like (part of) a phone number.
   */
  phoneDigits: string | null;
}

const PHONE_LIKE = /^[\d\s()+.-]+$/;
const MIN_PHONE_DIGITS = 3;

/**
 * "María" searches names; "0412-123-4567", "4121234567" or "+58 412 123" search phones.
 * A full number is matched in E.164; a partial one by its digits, without the national
 * "0" prefix that stored numbers don't have.
 */
export function personSearch(input: string): PersonSearch {
  const name = input.trim();
  if (!PHONE_LIKE.test(name)) return { name, phoneDigits: null };

  const full = normalizePhone(name);
  const digits = full
    ? full.slice(1)
    : name.replace(/\D/g, '').replace(/^0/, '');
  return {
    name,
    phoneDigits: digits.length >= MIN_PHONE_DIGITS ? digits : null,
  };
}
