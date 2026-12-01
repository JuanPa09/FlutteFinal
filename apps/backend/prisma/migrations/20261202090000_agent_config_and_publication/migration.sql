-- CreateEnum
CREATE TYPE "AgentTone" AS ENUM ('PROFESSIONAL', 'FRIENDLY', 'CONCISE');

-- AlterTable
ALTER TABLE "agents" ADD COLUMN     "avatarKey" TEXT,
ADD COLUMN     "avatarVersion" TEXT,
ADD COLUMN     "extraInstructions" TEXT,
ADD COLUMN     "fallbackContact" TEXT,
ADD COLUMN     "publishedAt" TIMESTAMP(3),
ADD COLUMN     "suggestedQuestions" TEXT[] DEFAULT ARRAY[]::TEXT[],
ADD COLUMN     "tone" "AgentTone" NOT NULL DEFAULT 'PROFESSIONAL',
ADD COLUMN     "welcomeMessage" TEXT;

