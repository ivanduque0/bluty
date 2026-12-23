-- Who a gate is for. Existing gates become vehicle ones; the CMS corrects the pedestrian ones.
CREATE TYPE "GateType" AS ENUM ('vehicle', 'pedestrian');

ALTER TABLE "gate" ADD COLUMN "type" "GateType" NOT NULL DEFAULT 'vehicle';
