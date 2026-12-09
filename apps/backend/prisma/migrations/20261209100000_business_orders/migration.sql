-- Spec 009 (ADR-0011): estado Cancelado, dueño del pedido y fechas de cada estado.

-- AlterEnum
ALTER TYPE "OrderStatus" ADD VALUE 'CANCELLED';

-- AlterTable
ALTER TABLE "orders" ADD COLUMN     "cancelReason" TEXT,
ADD COLUMN     "cancelledAt" TIMESTAMP(3),
ADD COLUMN     "confirmedAt" TIMESTAMP(3),
ADD COLUMN     "deliveredAt" TIMESTAMP(3),
ADD COLUMN     "ownerId" TEXT,
ADD COLUMN     "shippedAt" TIMESTAMP(3);

-- El dueño de los pedidos existentes es el dueño de su agente.
UPDATE "orders" o SET "ownerId" = a."ownerId" FROM "agents" a WHERE a."id" = o."agentId";

-- Un pedido sin agente no tiene dueño conocido: se falla en lugar de asignarlo a cualquiera.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM "orders" WHERE "ownerId" IS NULL) THEN
    RAISE EXCEPTION 'Hay pedidos sin agente: no se puede saber su dueño (spec 009, ADR-0011)';
  END IF;
END $$;

ALTER TABLE "orders" ALTER COLUMN "ownerId" SET NOT NULL;

-- CreateIndex
CREATE INDEX "orders_ownerId_createdAt_idx" ON "orders"("ownerId", "createdAt");

-- CreateIndex
CREATE INDEX "orders_ownerId_status_createdAt_idx" ON "orders"("ownerId", "status", "createdAt");

-- AddForeignKey
ALTER TABLE "orders" ADD CONSTRAINT "orders_ownerId_fkey" FOREIGN KEY ("ownerId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;
