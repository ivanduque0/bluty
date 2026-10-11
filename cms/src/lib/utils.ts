export { cn } from 'cn';

/** For searching: accent- and case-insensitive, so "torres del pár" finds "Torres del Parque". */
export const normalize = (text: string) =>
  text
    .normalize('NFD')
    .replace(/\p{Diacritic}/gu, '')
    .toLowerCase();
