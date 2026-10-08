-- CreateTable
CREATE TABLE "cms_refresh_token" (
    "id" UUID NOT NULL,
    "cms_user_id" UUID NOT NULL,
    "token_hash" TEXT NOT NULL,
    "expires_at" TIMESTAMPTZ NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "revoked_at" TIMESTAMPTZ,
    "replaced_by_id" UUID,

    CONSTRAINT "cms_refresh_token_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "cms_refresh_token_cms_user_id_idx" ON "cms_refresh_token"("cms_user_id");

-- AddForeignKey
ALTER TABLE "cms_refresh_token" ADD CONSTRAINT "cms_refresh_token_cms_user_id_fkey" FOREIGN KEY ("cms_user_id") REFERENCES "cms_user"("id") ON DELETE CASCADE ON UPDATE CASCADE;
