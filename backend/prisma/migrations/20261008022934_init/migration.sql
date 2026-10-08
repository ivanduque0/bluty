-- CreateEnum
CREATE TYPE "MembershipRole" AS ENUM ('primary', 'secondary', 'employee');

-- CreateEnum
CREATE TYPE "ScheduleMode" AS ENUM ('always', 'scheduled');

-- CreateEnum
CREATE TYPE "DayOfWeek" AS ENUM ('monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday');

-- CreateEnum
CREATE TYPE "CmsRole" AS ENUM ('super_admin', 'staff');

-- CreateEnum
CREATE TYPE "ActorType" AS ENUM ('cms_user', 'member');

-- CreateEnum
CREATE TYPE "DeviceStatus" AS ENUM ('online', 'offline');

-- CreateEnum
CREATE TYPE "DeviceConnectivity" AS ENUM ('online', 'ble_only');

-- CreateEnum
CREATE TYPE "DevicePlatform" AS ENUM ('ios', 'android');

-- CreateEnum
CREATE TYPE "AccessChannel" AS ENUM ('remote', 'ble');

-- CreateEnum
CREATE TYPE "Service" AS ENUM ('remote_open', 'ble_open');

-- CreateEnum
CREATE TYPE "AccessResult" AS ENUM ('granted', 'denied', 'failed');

-- CreateTable
CREATE TABLE "contract" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "address" TEXT,
    "timezone" TEXT NOT NULL,
    "max_primary_per_unit" SMALLINT NOT NULL,
    "max_secondary_per_unit" SMALLINT NOT NULL,
    "max_employee_per_unit" SMALLINT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "contract_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "unit" (
    "id" UUID NOT NULL,
    "contract_id" UUID NOT NULL,
    "label" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "unit_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "gate" (
    "id" UUID NOT NULL,
    "contract_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "gate_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "controller" (
    "id" UUID NOT NULL,
    "contract_id" UUID NOT NULL,
    "ip_address" INET NOT NULL,
    "firmware_version" TEXT,
    "ble_name" TEXT NOT NULL,
    "connectivity" "DeviceConnectivity" NOT NULL,
    "secret_encrypted" TEXT NOT NULL,
    "thing_name" TEXT,
    "status" "DeviceStatus" NOT NULL DEFAULT 'offline',
    "last_seen_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "controller_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "actuator" (
    "id" UUID NOT NULL,
    "gate_id" UUID NOT NULL,
    "ip_address" INET NOT NULL,
    "firmware_version" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "actuator_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "controller_actuator" (
    "controller_id" UUID NOT NULL,
    "actuator_id" UUID NOT NULL,
    "local_key_encrypted" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "controller_actuator_pkey" PRIMARY KEY ("controller_id","actuator_id")
);

-- CreateTable
CREATE TABLE "app_user" (
    "id" UUID NOT NULL,
    "full_name" TEXT NOT NULL,
    "email" TEXT,
    "phone" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "app_user_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_device" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "device_identifier" TEXT NOT NULL,
    "device_name" TEXT,
    "platform" "DevicePlatform" NOT NULL,
    "bound_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "last_sync_at" TIMESTAMPTZ,
    "released_at" TIMESTAMPTZ,
    "released_by_id" UUID,

    CONSTRAINT "user_device_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "membership" (
    "id" UUID NOT NULL,
    "unit_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "role" "MembershipRole" NOT NULL,
    "schedule_mode" "ScheduleMode" NOT NULL DEFAULT 'always',
    "suspended_at" TIMESTAMPTZ,
    "suspended_by_type" "ActorType",
    "suspended_by_id" UUID,
    "valid_from" TIMESTAMPTZ,
    "valid_until" TIMESTAMPTZ,
    "created_by_type" "ActorType" NOT NULL,
    "created_by_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMPTZ,

    CONSTRAINT "membership_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "schedule_rule" (
    "id" UUID NOT NULL,
    "membership_id" UUID NOT NULL,
    "day_of_week" "DayOfWeek" NOT NULL,
    "start_minute" SMALLINT NOT NULL,
    "end_minute" SMALLINT NOT NULL,

    CONSTRAINT "schedule_rule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "gate_restriction" (
    "id" UUID NOT NULL,
    "contract_id" UUID,
    "unit_id" UUID,
    "membership_id" UUID,
    "gate_id" UUID NOT NULL,
    "created_by_type" "ActorType" NOT NULL,
    "created_by_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "gate_restriction_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "service_restriction" (
    "id" UUID NOT NULL,
    "contract_id" UUID,
    "unit_id" UUID,
    "membership_id" UUID,
    "service" "Service" NOT NULL,
    "created_by_type" "ActorType" NOT NULL,
    "created_by_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "service_restriction_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "access_event" (
    "id" UUID NOT NULL,
    "gate_id" UUID NOT NULL,
    "membership_id" UUID NOT NULL,
    "channel" "AccessChannel" NOT NULL,
    "result" "AccessResult" NOT NULL,
    "reason" TEXT,
    "occurred_at" TIMESTAMPTZ NOT NULL,
    "received_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "reported_by_app" BOOLEAN NOT NULL DEFAULT false,
    "reported_by_device" BOOLEAN NOT NULL DEFAULT false,
    "snapshot_from_app" BOOLEAN NOT NULL DEFAULT false,
    "user_full_name" TEXT NOT NULL,
    "user_phone" TEXT NOT NULL,
    "device_identifier" TEXT NOT NULL,
    "unit_label" TEXT NOT NULL,
    "contract_name" TEXT NOT NULL,
    "gate_name" TEXT NOT NULL,

    CONSTRAINT "access_event_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cms_user" (
    "id" UUID NOT NULL,
    "email" TEXT NOT NULL,
    "full_name" TEXT NOT NULL,
    "password_hash" TEXT NOT NULL,
    "role" "CmsRole" NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMPTZ,

    CONSTRAINT "cms_user_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_log" (
    "id" UUID NOT NULL,
    "actor_type" "ActorType" NOT NULL,
    "actor_id" UUID NOT NULL,
    "action" TEXT NOT NULL,
    "entity_type" TEXT NOT NULL,
    "entity_id" UUID NOT NULL,
    "before" JSONB,
    "after" JSONB,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_log_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "unit_contract_id_label_key" ON "unit"("contract_id", "label");

-- CreateIndex
CREATE UNIQUE INDEX "gate_contract_id_name_key" ON "gate"("contract_id", "name");

-- CreateIndex
CREATE UNIQUE INDEX "controller_ble_name_key" ON "controller"("ble_name");

-- CreateIndex
CREATE UNIQUE INDEX "controller_thing_name_key" ON "controller"("thing_name");

-- CreateIndex
CREATE UNIQUE INDEX "controller_contract_id_ip_address_key" ON "controller"("contract_id", "ip_address");

-- CreateIndex
CREATE UNIQUE INDEX "actuator_gate_id_key" ON "actuator"("gate_id");

-- CreateIndex
CREATE INDEX "controller_actuator_actuator_id_idx" ON "controller_actuator"("actuator_id");

-- CreateIndex
CREATE UNIQUE INDEX "app_user_email_key" ON "app_user"("email");

-- CreateIndex
CREATE UNIQUE INDEX "app_user_phone_key" ON "app_user"("phone");

-- CreateIndex
CREATE INDEX "user_device_user_id_idx" ON "user_device"("user_id");

-- CreateIndex
CREATE INDEX "user_device_device_identifier_idx" ON "user_device"("device_identifier");

-- CreateIndex
CREATE INDEX "membership_unit_id_role_idx" ON "membership"("unit_id", "role");

-- CreateIndex
CREATE INDEX "membership_user_id_idx" ON "membership"("user_id");

-- CreateIndex
CREATE INDEX "schedule_rule_membership_id_idx" ON "schedule_rule"("membership_id");

-- CreateIndex
CREATE UNIQUE INDEX "gate_restriction_contract_id_gate_id_key" ON "gate_restriction"("contract_id", "gate_id");

-- CreateIndex
CREATE UNIQUE INDEX "gate_restriction_unit_id_gate_id_key" ON "gate_restriction"("unit_id", "gate_id");

-- CreateIndex
CREATE UNIQUE INDEX "gate_restriction_membership_id_gate_id_key" ON "gate_restriction"("membership_id", "gate_id");

-- CreateIndex
CREATE UNIQUE INDEX "service_restriction_contract_id_service_key" ON "service_restriction"("contract_id", "service");

-- CreateIndex
CREATE UNIQUE INDEX "service_restriction_unit_id_service_key" ON "service_restriction"("unit_id", "service");

-- CreateIndex
CREATE UNIQUE INDEX "service_restriction_membership_id_service_key" ON "service_restriction"("membership_id", "service");

-- CreateIndex
CREATE INDEX "access_event_gate_id_occurred_at_idx" ON "access_event"("gate_id", "occurred_at");

-- CreateIndex
CREATE INDEX "access_event_membership_id_occurred_at_idx" ON "access_event"("membership_id", "occurred_at");

-- CreateIndex
CREATE UNIQUE INDEX "cms_user_email_key" ON "cms_user"("email");

-- CreateIndex
CREATE INDEX "audit_log_entity_type_entity_id_idx" ON "audit_log"("entity_type", "entity_id");

-- CreateIndex
CREATE INDEX "audit_log_actor_type_actor_id_idx" ON "audit_log"("actor_type", "actor_id");

-- AddForeignKey
ALTER TABLE "unit" ADD CONSTRAINT "unit_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "contract"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gate" ADD CONSTRAINT "gate_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "contract"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "controller" ADD CONSTRAINT "controller_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "contract"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "actuator" ADD CONSTRAINT "actuator_gate_id_fkey" FOREIGN KEY ("gate_id") REFERENCES "gate"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "controller_actuator" ADD CONSTRAINT "controller_actuator_controller_id_fkey" FOREIGN KEY ("controller_id") REFERENCES "controller"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "controller_actuator" ADD CONSTRAINT "controller_actuator_actuator_id_fkey" FOREIGN KEY ("actuator_id") REFERENCES "actuator"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_device" ADD CONSTRAINT "user_device_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "app_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_device" ADD CONSTRAINT "user_device_released_by_id_fkey" FOREIGN KEY ("released_by_id") REFERENCES "cms_user"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "membership" ADD CONSTRAINT "membership_unit_id_fkey" FOREIGN KEY ("unit_id") REFERENCES "unit"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "membership" ADD CONSTRAINT "membership_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "app_user"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "schedule_rule" ADD CONSTRAINT "schedule_rule_membership_id_fkey" FOREIGN KEY ("membership_id") REFERENCES "membership"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gate_restriction" ADD CONSTRAINT "gate_restriction_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "contract"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gate_restriction" ADD CONSTRAINT "gate_restriction_unit_id_fkey" FOREIGN KEY ("unit_id") REFERENCES "unit"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gate_restriction" ADD CONSTRAINT "gate_restriction_membership_id_fkey" FOREIGN KEY ("membership_id") REFERENCES "membership"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "gate_restriction" ADD CONSTRAINT "gate_restriction_gate_id_fkey" FOREIGN KEY ("gate_id") REFERENCES "gate"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service_restriction" ADD CONSTRAINT "service_restriction_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "contract"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service_restriction" ADD CONSTRAINT "service_restriction_unit_id_fkey" FOREIGN KEY ("unit_id") REFERENCES "unit"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "service_restriction" ADD CONSTRAINT "service_restriction_membership_id_fkey" FOREIGN KEY ("membership_id") REFERENCES "membership"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "access_event" ADD CONSTRAINT "access_event_gate_id_fkey" FOREIGN KEY ("gate_id") REFERENCES "gate"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "access_event" ADD CONSTRAINT "access_event_membership_id_fkey" FOREIGN KEY ("membership_id") REFERENCES "membership"("id") ON DELETE RESTRICT ON UPDATE CASCADE;


-- ===== Custom constraints (not expressible in the Prisma schema) =====

-- Schedule rules: minutes since local midnight, end after start (ADR-0005)
ALTER TABLE "schedule_rule"
  ADD CONSTRAINT "schedule_rule_start_minute_range" CHECK ("start_minute" BETWEEN 0 AND 1439),
  ADD CONSTRAINT "schedule_rule_end_minute_range"   CHECK ("end_minute" BETWEEN 1 AND 1440),
  ADD CONSTRAINT "schedule_rule_end_after_start"    CHECK ("end_minute" > "start_minute");

-- Contract member limits can't be negative
ALTER TABLE "contract"
  ADD CONSTRAINT "contract_member_limits_non_negative" CHECK (
    "max_primary_per_unit" >= 0
    AND "max_secondary_per_unit" >= 0
    AND "max_employee_per_unit" >= 0
  );

-- Restrictions: exactly one scope (contract, unit or membership)
ALTER TABLE "gate_restriction"
  ADD CONSTRAINT "gate_restriction_exactly_one_scope"
  CHECK (num_nonnulls("contract_id", "unit_id", "membership_id") = 1);

ALTER TABLE "service_restriction"
  ADD CONSTRAINT "service_restriction_exactly_one_scope"
  CHECK (num_nonnulls("contract_id", "unit_id", "membership_id") = 1);

-- Controllers: MQTT thing name only for online controllers
ALTER TABLE "controller"
  ADD CONSTRAINT "controller_thing_name_only_online"
  CHECK ("connectivity" = 'online' OR "thing_name" IS NULL);

-- One active membership per user and unit (soft-deleted ones don't count)
CREATE UNIQUE INDEX "membership_unit_user_active_key"
  ON "membership" ("unit_id", "user_id")
  WHERE "deleted_at" IS NULL;

-- One active (not released) device per user (ADR-0007)
CREATE UNIQUE INDEX "user_device_user_active_key"
  ON "user_device" ("user_id")
  WHERE "released_at" IS NULL;
