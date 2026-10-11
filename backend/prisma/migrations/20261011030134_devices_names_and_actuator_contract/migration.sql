/*
  Warnings:

  - A unique constraint covering the columns `[gate_id,contract_id]` on the table `actuator` will be added. If there are existing duplicate values, this will fail.
  - A unique constraint covering the columns `[contract_id,ip_address]` on the table `actuator` will be added. If there are existing duplicate values, this will fail.
  - A unique constraint covering the columns `[contract_id,name]` on the table `controller` will be added. If there are existing duplicate values, this will fail.
  - A unique constraint covering the columns `[id,contract_id]` on the table `gate` will be added. If there are existing duplicate values, this will fail.
  - Added the required column `contract_id` to the `actuator` table without a default value. This is not possible if the table is not empty.
  - Added the required column `name` to the `controller` table without a default value. This is not possible if the table is not empty.

*/
-- DropForeignKey
ALTER TABLE "actuator" DROP CONSTRAINT "actuator_gate_id_fkey";

-- DropIndex
DROP INDEX "actuator_gate_id_key";

-- AlterTable
ALTER TABLE "actuator" ADD COLUMN     "contract_id" UUID NOT NULL;

-- AlterTable
ALTER TABLE "controller" ADD COLUMN     "description" TEXT,
ADD COLUMN     "name" TEXT NOT NULL;

-- CreateIndex
CREATE UNIQUE INDEX "actuator_gate_id_contract_id_key" ON "actuator"("gate_id", "contract_id");

-- CreateIndex
CREATE UNIQUE INDEX "actuator_contract_id_ip_address_key" ON "actuator"("contract_id", "ip_address");

-- CreateIndex
CREATE UNIQUE INDEX "controller_contract_id_name_key" ON "controller"("contract_id", "name");

-- CreateIndex
CREATE UNIQUE INDEX "gate_id_contract_id_key" ON "gate"("id", "contract_id");

-- AddForeignKey
ALTER TABLE "actuator" ADD CONSTRAINT "actuator_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "contract"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "actuator" ADD CONSTRAINT "actuator_gate_id_contract_id_fkey" FOREIGN KEY ("gate_id", "contract_id") REFERENCES "gate"("id", "contract_id") ON DELETE RESTRICT ON UPDATE CASCADE;
