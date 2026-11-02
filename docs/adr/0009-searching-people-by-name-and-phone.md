# ADR-0009: Searching people by name and phone

- **Status:** Accepted
- **Date:** 2026-10-11
- **Updated:** 2026-11-02 (the people search is implemented)

## Context

The CMS searches the access log by a person's **name or phone**, and a people search (app users) across all buildings is planned with the same two criteria. Admins type names the way they remember them ("maria" for "María", "PEREZ" for "Pérez") and phones in any format, often only part of the number ("0412-98…"). The access log grows with every opening, so the search runs on the server, page by page, and must stay fast as the table grows.

**Update, 2026-11-02:** the people search is implemented with the same rules (`backend/src/memberships/infrastructure/prisma-app-user-directory.ts`, sharing `backend/src/shared/domain/person-search.ts` with the access log).

A plain `ILIKE '%term%'` ignores case but not accents, and can't use a regular B-tree index for "contains".

Options considered:

| Option | Accents | Fast "contains" | Fits Prisma |
|---|---|---|---|
| `ILIKE` on the name | ❌ | ❌ (sequential scan) | ✅ |
| View with the normalized name | ✅ | ❌ (a view stores nothing to index) | — |
| Generated column `lower(unaccent(name))` | ✅ | ✅ with a trigram index | ❌ Prisma doesn't model generated columns: a later `migrate dev` would try to drop it |
| **Normalized column filled by the backend + trigram index** | ✅ | ✅ | ✅ (a regular column and a GIN index Prisma declares) |

## Decision

- `access_event.user_full_name_normalized` and `app_user.full_name_normalized` hold the name **without accents and in lower case**, written by the backend on every insert or update with `normalizeText()` (`shared/domain/normalize-text.ts`).
- Both are `NOT NULL`: code that writes a row without them fails at once instead of producing rows search can't find.
- A **GIN trigram index** (`pg_trgm`) on each makes `LIKE '%term%'` searches use the index.
- Searches normalize the typed term the same way and compare against these columns.
- **Phones** need no extra column: they are already stored in a single format (E.164, `+584121234567`). A full number typed in any format is converted to it; a partial one is matched by its digits, without the national `0`. A **GIN trigram index** on `access_event.user_phone` and `app_user.phone` makes "phone contains …" fast too (the existing unique index on `app_user.phone` only serves exact matches). Searches need at least 3 digits, which is also what a trigram index needs.
- The migration backfills existing rows with Postgres' `unaccent`, which agrees with `normalizeText()` for Spanish and English names.

Only tables searched by text **on the server** and that **grow without bound** get such a column. Contracts and units are few and filtered in the browser; they don't need one.

## Consequences

- "maria", "MARÍA" and "gomez" all find "María Gómez"; "0412-987", "+58 412 9876543" and "98765" find the same phone; both searches stay fast on a large log.
- The normalization lives in one function: any new code path that writes these rows (e.g. events reported by controllers, M2) must fill the column. `NOT NULL` makes forgetting it fail loudly.
- Four GIN indexes (name and phone on both tables) make writes slightly slower; negligible next to how often these rows are written.
- The `pg_trgm` and `unaccent` extensions must be available (both ship with PostgreSQL and are supported on AWS RDS).
- Names with characters `unaccent` and Unicode decomposition treat differently (e.g. "ß", "ø") may not match in rows written before the migration. Acceptable for the names this product handles.
