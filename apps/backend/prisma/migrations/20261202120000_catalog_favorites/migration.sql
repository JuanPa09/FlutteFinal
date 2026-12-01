-- Spec 005: búsqueda sin tildes (RN-5.3). Viene con la imagen oficial de Postgres.
CREATE EXTENSION IF NOT EXISTS unaccent;

-- CreateTable
CREATE TABLE "favorites" (
    "consumerId" TEXT NOT NULL,
    "agentId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "favorites_pkey" PRIMARY KEY ("consumerId","agentId")
);

-- CreateIndex
CREATE INDEX "favorites_consumerId_createdAt_idx" ON "favorites"("consumerId", "createdAt");

-- CreateIndex
CREATE INDEX "agents_status_publishedAt_idx" ON "agents"("status", "publishedAt");

-- AddForeignKey
ALTER TABLE "favorites" ADD CONSTRAINT "favorites_consumerId_fkey" FOREIGN KEY ("consumerId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "favorites" ADD CONSTRAINT "favorites_agentId_fkey" FOREIGN KEY ("agentId") REFERENCES "agents"("id") ON DELETE CASCADE ON UPDATE CASCADE;

