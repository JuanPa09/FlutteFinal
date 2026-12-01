-- CreateEnum
CREATE TYPE "AgentType" AS ENUM ('INFORMATIVE', 'SALES');

-- CreateEnum
CREATE TYPE "AnalysisStatus" AS ENUM ('PENDING', 'RUNNING', 'FAILED');

-- AlterEnum
-- This migration adds more than one value to an enum.
-- With PostgreSQL versions 11 and earlier, this is not possible
-- in a single migration. This can be worked around by creating
-- multiple migrations, each migration adding only one value to
-- the enum.


ALTER TYPE "SourceStatus" ADD VALUE 'PROCESSING';
ALTER TYPE "SourceStatus" ADD VALUE 'READY';
ALTER TYPE "SourceStatus" ADD VALUE 'FAILED';

-- AlterTable
ALTER TABLE "agents" ADD COLUMN     "analysisAttempts" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN     "analysisFailureCode" TEXT,
ADD COLUMN     "analysisLockedUntil" TIMESTAMP(3),
ADD COLUMN     "analysisRequestedAt" TIMESTAMP(3),
ADD COLUMN     "analysisStartedAt" TIMESTAMP(3),
ADD COLUMN     "analysisStatus" "AnalysisStatus",
ADD COLUMN     "currencyOverride" TEXT,
ADD COLUMN     "currentAnalysisId" TEXT,
ADD COLUMN     "typeOverride" "AgentType";

-- AlterTable
ALTER TABLE "sources" ADD COLUMN     "attempts" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN     "extractedChars" INTEGER,
ADD COLUMN     "extractedText" TEXT,
ADD COLUMN     "failureCode" TEXT,
ADD COLUMN     "lockedUntil" TIMESTAMP(3),
ADD COLUMN     "pageCount" INTEGER,
ADD COLUMN     "processedAt" TIMESTAMP(3);

-- CreateTable
CREATE TABLE "agent_analyses" (
    "id" TEXT NOT NULL,
    "agentId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "summary" TEXT NOT NULL,
    "suggestedType" "AgentType" NOT NULL,
    "detectedCurrency" TEXT,
    "knowledge" TEXT NOT NULL,
    "knowledgeChars" INTEGER NOT NULL,
    "sourceIds" TEXT[],
    "model" TEXT NOT NULL,
    "inputTokens" INTEGER NOT NULL,
    "outputTokens" INTEGER NOT NULL,

    CONSTRAINT "agent_analyses_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "products" (
    "id" TEXT NOT NULL,
    "analysisId" TEXT NOT NULL,
    "position" INTEGER NOT NULL,
    "name" TEXT NOT NULL,
    "price" DECIMAL(12,2) NOT NULL,
    "currency" TEXT,
    "description" TEXT,
    "uses" TEXT,
    "precautions" TEXT,
    "possibleDuplicate" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "products_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "detected_mcp_servers" (
    "id" TEXT NOT NULL,
    "analysisId" TEXT NOT NULL,
    "url" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "allowed" BOOLEAN NOT NULL,
    "rejectionReason" TEXT,

    CONSTRAINT "detected_mcp_servers_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "agent_analyses_agentId_idx" ON "agent_analyses"("agentId");

-- CreateIndex
CREATE INDEX "products_analysisId_position_idx" ON "products"("analysisId", "position");

-- CreateIndex
CREATE INDEX "detected_mcp_servers_analysisId_idx" ON "detected_mcp_servers"("analysisId");

-- CreateIndex
CREATE UNIQUE INDEX "agents_currentAnalysisId_key" ON "agents"("currentAnalysisId");

-- CreateIndex
CREATE INDEX "sources_status_lockedUntil_idx" ON "sources"("status", "lockedUntil");

-- AddForeignKey
ALTER TABLE "agents" ADD CONSTRAINT "agents_currentAnalysisId_fkey" FOREIGN KEY ("currentAnalysisId") REFERENCES "agent_analyses"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "agent_analyses" ADD CONSTRAINT "agent_analyses_agentId_fkey" FOREIGN KEY ("agentId") REFERENCES "agents"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "products" ADD CONSTRAINT "products_analysisId_fkey" FOREIGN KEY ("analysisId") REFERENCES "agent_analyses"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "detected_mcp_servers" ADD CONSTRAINT "detected_mcp_servers_analysisId_fkey" FOREIGN KEY ("analysisId") REFERENCES "agent_analyses"("id") ON DELETE CASCADE ON UPDATE CASCADE;

