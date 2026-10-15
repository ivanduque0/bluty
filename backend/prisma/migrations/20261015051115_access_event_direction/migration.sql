-- CreateEnum
CREATE TYPE "AccessDirection" AS ENUM ('entry', 'exit');

-- AlterTable
ALTER TABLE "access_event" ADD COLUMN     "direction" "AccessDirection";
