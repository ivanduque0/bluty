/**
 * Text as it's stored for searching: without accents and in lower case, so "maria"
 * finds "María" (ADR-0009). Columns that hold it are filled with this on every write;
 * the migration that created them backfilled old rows with Postgres' unaccent, which
 * agrees with this for Spanish and English names.
 */
export function normalizeText(text: string): string {
  return text
    .normalize('NFD')
    .replace(/\p{Diacritic}/gu, '')
    .toLowerCase();
}
