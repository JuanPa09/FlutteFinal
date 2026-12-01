/**
 * Evaluación del análisis con Claude REAL (plan 003 §10.3). TIENE COSTO.
 *
 *   npm run eval:ingestion -- --estimate   # solo estima el costo (count_tokens es gratis)
 *   npm run eval:ingestion                 # corre la evaluación (requiere aprobación)
 *
 * Usa las mismas piezas que producción: ClaudeKnowledgeModel + AnalysisPostprocessor.
 */
import 'dotenv/config';
import 'reflect-metadata';
import Anthropic from '@anthropic-ai/sdk';
import { ConfigService } from '@nestjs/config';
import { AnalysisPostprocessor } from '../src/ingestion/analysis/analysis.postprocessor.js';
import {
  ANALYSIS_PROMPT_VERSION,
  ANALYSIS_SYSTEM_PROMPT,
} from '../src/ingestion/analysis/analysis.prompt.js';
import { ClaudeKnowledgeModel } from '../src/ingestion/analysis/claude-knowledge.model.js';
import {
  SystemDnsResolver,
  UrlSafetyPolicy,
} from '../src/core/security/url-safety-policy.js';
import { EVAL_CASES } from './ingestion.cases.js';

/** Precios de Claude Opus 5.5 (USD por millón de tokens). */
const PRICE_PER_MTOK = { input: 4, output: 20 };
/** Estimación conservadora de salida por caso (JSON + razonamiento adaptativo con effort high). */
const ESTIMATED_OUTPUT_TOKENS_PER_CASE = 4000;

const config = new ConfigService(process.env);
const model = config.get<string>('ANTHROPIC_MODEL') ?? 'claude-opus-5-5';
const usd = (input: number, output: number) =>
  (input * PRICE_PER_MTOK.input + output * PRICE_PER_MTOK.output) / 1_000_000;

async function estimate(): Promise<void> {
  const apiKey = config.get<string>('ANTHROPIC_API_KEY') || undefined;
  let inputTokens = 0;
  let method = 'count_tokens (API, gratis)';
  try {
    const client = new Anthropic(apiKey ? { apiKey } : {});
    for (const c of EVAL_CASES) {
      const { input_tokens } = await client.messages.countTokens({
        model,
        system: ANALYSIS_SYSTEM_PROMPT,
        messages: [
          {
            role: 'user',
            content: [
              ...c.documents.map((d) => ({
                type: 'document' as const,
                title: d.title,
                source: {
                  type: 'text' as const,
                  media_type: 'text/plain' as const,
                  data: d.text,
                },
              })),
              {
                type: 'text' as const,
                text: 'Analiza la documentación anterior según tus instrucciones.',
              },
            ],
          },
        ],
      });
      inputTokens += input_tokens;
    }
  } catch (error) {
    // Sin credenciales: aproximación por caracteres (~3,5 caracteres por token en español).
    method = `aproximación por caracteres (sin credenciales: ${(error as Error).message.slice(0, 80)})`;
    const chars = EVAL_CASES.reduce(
      (sum, c) =>
        sum +
        ANALYSIS_SYSTEM_PROMPT.length +
        c.documents.reduce((s, d) => s + d.text.length, 0),
      0,
    );
    inputTokens = Math.ceil(chars / 3.5);
  }
  const outputTokens = ESTIMATED_OUTPUT_TOKENS_PER_CASE * EVAL_CASES.length;
  console.log(
    `Modelo: ${model} · Prompt ${ANALYSIS_PROMPT_VERSION} · ${EVAL_CASES.length} casos`,
  );
  console.log(`Tokens de entrada: ${inputTokens} (${method})`);
  console.log(
    `Tokens de salida estimados: ~${outputTokens} (incluye razonamiento)`,
  );
  console.log(
    `Costo estimado por corrida: ~USD ${usd(inputTokens, outputTokens).toFixed(2)}`,
  );
}

async function run(): Promise<void> {
  const claude = new ClaudeKnowledgeModel(config);
  const postprocessor = new AnalysisPostprocessor(
    new UrlSafetyPolicy(new SystemDnsResolver()),
  );
  let failed = 0;
  let inputTokens = 0;
  let outputTokens = 0;

  for (const c of EVAL_CASES) {
    process.stdout.write(`\n▶ ${c.id}: ${c.description}\n`);
    try {
      const { analysis, usage } = await claude.analyze(c.documents);
      inputTokens += usage.inputTokens;
      outputTokens += usage.outputTokens;
      const result = await postprocessor.process(analysis);
      for (const check of c.checks) {
        const ok = check.pass(result);
        if (!ok) failed++;
        console.log(`  ${ok ? '✓' : '✗'} ${check.name}`);
      }
      if (c.checks.some((check) => !check.pass(result))) {
        console.log(
          '  Resultado:',
          JSON.stringify(
            { ...result, summary: result.summary.slice(0, 120) },
            null,
            2,
          ),
        );
      }
    } catch (error) {
      failed += c.checks.length;
      console.log(`  ✗ error: ${(error as Error).message}`);
    }
  }

  const total = EVAL_CASES.reduce((n, c) => n + c.checks.length, 0);
  console.log(`\n${total - failed}/${total} verificaciones correctas`);
  console.log(
    `Tokens: ${inputTokens} entrada · ${outputTokens} salida · costo real ~USD ${usd(inputTokens, outputTokens).toFixed(3)}`,
  );
  process.exitCode = failed > 0 ? 1 : 0;
}

await (process.argv.includes('--estimate') ? estimate() : run());
