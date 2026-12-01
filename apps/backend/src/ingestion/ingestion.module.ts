import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AnalysisPostprocessor } from './analysis/analysis.postprocessor.js';
import { ClaudeKnowledgeModel } from './analysis/claude-knowledge.model.js';
import { FakeKnowledgeModel } from './analysis/fake-knowledge.model.js';
import { KnowledgeModel } from './analysis/knowledge-model.js';
import { PdfTranscriber } from './extraction/extraction.types.js';
import { PdfExtractor } from './extraction/pdf.extractor.js';
import { FETCH_POLICY, SafeHttpClient } from './extraction/safe-http.client.js';
import { SourceExtractor } from './extraction/source-extractor.js';
import { WebPageExtractor } from './extraction/web-page.extractor.js';
import { IngestionSettings } from './ingestion.settings.js';
import { IngestionWorker } from './ingestion.worker.js';

@Module({
  providers: [
    IngestionSettings,
    IngestionWorker,
    AnalysisPostprocessor,
    SourceExtractor,
    PdfExtractor,
    WebPageExtractor,
    SafeHttpClient,
    // null = política real del ADR-0005; los tests la reemplazan para usar un servidor local.
    { provide: FETCH_POLICY, useValue: null },
    {
      provide: KnowledgeModel,
      inject: [ConfigService],
      useFactory: (config: ConfigService) =>
        config.get<string>('AI_PROVIDER') === 'fake'
          ? new FakeKnowledgeModel()
          : new ClaudeKnowledgeModel(config),
    },
    { provide: PdfTranscriber, useExisting: KnowledgeModel },
  ],
  exports: [IngestionWorker],
})
export class IngestionModule {}
