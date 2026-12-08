-- CreateTable
CREATE TABLE "product_corrections" (
    "id" TEXT NOT NULL,
    "agentId" TEXT NOT NULL,
    "nameKey" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "price" DECIMAL(12,2),
    "documentPrices" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "withdrawn" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "product_corrections_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "product_corrections_agentId_nameKey_key" ON "product_corrections"("agentId", "nameKey");

-- AddForeignKey
ALTER TABLE "product_corrections" ADD CONSTRAINT "product_corrections_agentId_fkey" FOREIGN KEY ("agentId") REFERENCES "agents"("id") ON DELETE CASCADE ON UPDATE CASCADE;

