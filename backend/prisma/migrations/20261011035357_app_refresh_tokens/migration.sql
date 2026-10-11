-- CreateTable
CREATE TABLE "app_refresh_token" (
    "id" UUID NOT NULL,
    "user_device_id" UUID NOT NULL,
    "token_hash" TEXT NOT NULL,
    "expires_at" TIMESTAMPTZ NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "revoked_at" TIMESTAMPTZ,
    "replaced_by_id" UUID,

    CONSTRAINT "app_refresh_token_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "app_refresh_token_user_device_id_idx" ON "app_refresh_token"("user_device_id");

-- AddForeignKey
ALTER TABLE "app_refresh_token" ADD CONSTRAINT "app_refresh_token_user_device_id_fkey" FOREIGN KEY ("user_device_id") REFERENCES "user_device"("id") ON DELETE CASCADE ON UPDATE CASCADE;
