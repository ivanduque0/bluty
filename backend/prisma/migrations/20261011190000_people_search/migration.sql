-- People are searched by name and by phone (ADR-0009). Names get a column without
-- accents, in lower case, so "maria" or "GOMEZ" finds "María Gómez"; the backend fills it
-- on every write (shared/domain/normalize-text.ts) and this migration backfills old rows.
-- Phones are already stored in E.164 and only need an index.

-- Trigram indexes make "contains" searches fast; unaccent is only used for the backfill.
CREATE EXTENSION IF NOT EXISTS "pg_trgm";
CREATE EXTENSION IF NOT EXISTS "unaccent";

-- AlterTable: added as nullable, backfilled, then made required.
ALTER TABLE "access_event" ADD COLUMN "user_full_name_normalized" TEXT;
UPDATE "access_event" SET "user_full_name_normalized" = lower(unaccent("user_full_name"));
ALTER TABLE "access_event" ALTER COLUMN "user_full_name_normalized" SET NOT NULL;

ALTER TABLE "app_user" ADD COLUMN "full_name_normalized" TEXT;
UPDATE "app_user" SET "full_name_normalized" = lower(unaccent("full_name"));
ALTER TABLE "app_user" ALTER COLUMN "full_name_normalized" SET NOT NULL;

-- CreateIndex
CREATE INDEX "access_event_user_full_name_normalized_trgm_idx" ON "access_event" USING GIN ("user_full_name_normalized" gin_trgm_ops);

-- CreateIndex
CREATE INDEX "app_user_full_name_normalized_trgm_idx" ON "app_user" USING GIN ("full_name_normalized" gin_trgm_ops);

-- CreateIndex: "phone contains …" (part of a number) on the same rows.
CREATE INDEX "access_event_user_phone_trgm_idx" ON "access_event" USING GIN ("user_phone" gin_trgm_ops);

-- CreateIndex
CREATE INDEX "app_user_phone_trgm_idx" ON "app_user" USING GIN ("phone" gin_trgm_ops);
