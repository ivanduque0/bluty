-- AlterTable
ALTER TABLE "controller" ADD COLUMN     "network_id" UUID;

-- AlterTable
ALTER TABLE "actuator" ADD COLUMN     "network_id" UUID;

-- CreateTable
CREATE TABLE "device_network" (
    "id" UUID NOT NULL,
    "contract_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "ssid" TEXT NOT NULL,
    "password_encrypted" TEXT NOT NULL,
    "netmask" INET NOT NULL,
    "gateway" INET NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "device_network_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "device_network_contract_id_name_key" ON "device_network"("contract_id", "name");

-- CreateIndex
CREATE UNIQUE INDEX "device_network_id_contract_id_key" ON "device_network"("id", "contract_id");

-- AddForeignKey
ALTER TABLE "device_network" ADD CONSTRAINT "device_network_contract_id_fkey" FOREIGN KEY ("contract_id") REFERENCES "contract"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "controller" ADD CONSTRAINT "controller_network_id_contract_id_fkey" FOREIGN KEY ("network_id", "contract_id") REFERENCES "device_network"("id", "contract_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "actuator" ADD CONSTRAINT "actuator_network_id_contract_id_fkey" FOREIGN KEY ("network_id", "contract_id") REFERENCES "device_network"("id", "contract_id") ON DELETE RESTRICT ON UPDATE CASCADE;
