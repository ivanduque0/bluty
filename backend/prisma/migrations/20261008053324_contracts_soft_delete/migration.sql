/*
  Warnings:

  - Added the required column `updated_at` to the `gate` table without a default value. This is not possible if the table is not empty.
  - Added the required column `updated_at` to the `unit` table without a default value. This is not possible if the table is not empty.

*/
-- DropIndex
DROP INDEX "gate_contract_id_name_key";

-- DropIndex
DROP INDEX "unit_contract_id_label_key";

-- AlterTable
ALTER TABLE "contract" ADD COLUMN     "deleted_at" TIMESTAMPTZ,
ALTER COLUMN "max_primary_per_unit" SET DEFAULT 2,
ALTER COLUMN "max_secondary_per_unit" SET DEFAULT 2,
ALTER COLUMN "max_employee_per_unit" SET DEFAULT 2;

-- AlterTable
ALTER TABLE "gate" ADD COLUMN     "deleted_at" TIMESTAMPTZ,
ADD COLUMN     "updated_at" TIMESTAMPTZ NOT NULL;

-- AlterTable
ALTER TABLE "unit" ADD COLUMN     "deleted_at" TIMESTAMPTZ,
ADD COLUMN     "updated_at" TIMESTAMPTZ NOT NULL;

-- CreateIndex
CREATE INDEX "gate_contract_id_idx" ON "gate"("contract_id");

-- CreateIndex
CREATE INDEX "unit_contract_id_idx" ON "unit"("contract_id");

-- Unit labels and gate names are unique among the contract's active rows only,
-- so a soft-deleted unit or gate doesn't block reusing its name.
CREATE UNIQUE INDEX "unit_contract_id_label_active_key"
  ON "unit" ("contract_id", "label")
  WHERE "deleted_at" IS NULL;

CREATE UNIQUE INDEX "gate_contract_id_name_active_key"
  ON "gate" ("contract_id", "name")
  WHERE "deleted_at" IS NULL;