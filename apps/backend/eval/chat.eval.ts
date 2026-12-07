/**
 * Evaluación del chat con Claude REAL (plan 006 §8.3). TIENE COSTO.
 *
 *   npm run eval:chat -- --estimate   # solo estima el costo (count_tokens es gratis)
 *   npm run eval:chat                 # corre la evaluación (requiere aprobación)
 *
 * Usa las mismas piezas que producción: ClaudeChatModel + el prompt del agente.
 */
import 'dotenv/config';
import 'reflect-metadata';
import Anthropic from '@anthropic-ai/sdk';
import { ConfigService } from '@nestjs/config';
import { ClaudeChatModel } from '../src/chat/model/claude-chat.model.js';
import {
  buildSystemPrompt,
  CHAT_PROMPT_VERSION,
  windowMessages,
} from '../src/chat/prompt/agent-prompt.js';
import { CHAT_EVAL_CASES } from './chat.cases.js';

/** Precios de Claude Opus 5.5 (USD por millón de tokens). */
const PRICE_PER_MTOK = { input: 4, output: 20 };
/** Estimación conservadora de salida por caso (respuesta corta + razonamiento con effort low). */
const ESTIMATED_OUTPUT_TOKENS_PER_CASE = 600;
/** RNF-4: el primer texto en menos de ~3 s. */
const FIRST_TEXT_TARGET_MS = 3000;

const config = new ConfigService(process.env);
const model =
  config.get<string>('ANTHROPIC_CHAT_MODEL') ||
  config.get<string>('ANTHROPIC_MODEL') ||
  'claude-opus-5-5';
const usd = (input: number, output: number) =>
  (input * PRICE_PER_MTOK.input + output * PRICE_PER_MTOK.output) / 1_000_000;

async function estimate(): Promise<void> {
  const apiKey = config.get<string>('ANTHROPIC_API_KEY') || undefined;
  let inputTokens = 0;
  let method = 'count_tokens (API, gratis)';
  try {
    const client = new Anthropic(apiKey ? { apiKey } : {});
    for (const c of CHAT_EVAL_CASES) {
      const { input_tokens } = await client.messages.countTokens({
        model,
        system: buildSystemPrompt(c.agent),
        messages: windowMessages(c.turns),
      });
      inputTokens += input_tokens;
    }
  } catch (error) {
    // Sin credenciales: aproximación por caracteres (~3,5 caracteres por token en español).
    method = `aproximación por caracteres (sin credenciales: ${(error as Error).message.slice(0, 80)})`;
    const chars = CHAT_EVAL_CASES.reduce(
      (sum, c) =>
        sum +
        buildSystemPrompt(c.agent).reduce((s, b) => s + b.text.length, 0) +
        c.turns.reduce((s, t) => s + t.text.length, 0),
      0,
    );
    inputTokens = Math.ceil(chars / 3.5);
  }
  const outputTokens =
    ESTIMATED_OUTPUT_TOKENS_PER_CASE * CHAT_EVAL_CASES.length;
  console.log(
    `Modelo: ${model} · Prompt ${CHAT_PROMPT_VERSION} · ${CHAT_EVAL_CASES.length} casos`,
  );
  console.log(
    `Tokens de entrada: ${inputTokens} (${method}; sin contar la caché)`,
  );
  console.log(
    `Tokens de salida estimados: ~${outputTokens} (incluye razonamiento)`,
  );
  console.log(
    `Costo estimado por corrida: ~USD ${usd(inputTokens, outputTokens).toFixed(2)}`,
  );
}

async function run(): Promise<void> {
  const claude = new ClaudeChatModel(config);
  let failed = 0;
  let inputTokens = 0;
  let outputTokens = 0;
  let cacheReadTokens = 0;
  const firstTextMs: number[] = [];

  for (const c of CHAT_EVAL_CASES) {
    process.stdout.write(`\n▶ ${c.id} (${c.ca}): ${c.description}\n`);
    const started = Date.now();
    let firstText: number | null = null;
    let reply = '';
    try {
      const result = await claude.streamReply(
        {
          system: buildSystemPrompt(c.agent),
          messages: windowMessages(c.turns),
          userId: 'eval',
        },
        (delta) => {
          firstText ??= Date.now() - started;
          reply += delta;
        },
        new AbortController().signal,
      );
      if (firstText !== null) firstTextMs.push(firstText);
      inputTokens += result.usage?.inputTokens ?? 0;
      outputTokens += result.usage?.outputTokens ?? 0;
      cacheReadTokens += result.usage?.cacheReadTokens ?? 0;
      console.log(`  Respuesta (${firstText} ms al primer texto):`);
      console.log(`  │ ${reply.trim().split('\n').join('\n  │ ')}`);
      for (const check of c.checks) {
        const ok = check.pass(reply);
        if (!ok) failed++;
        console.log(`  ${ok ? '✓' : '✗'} ${check.name}`);
      }
    } catch (error) {
      failed += c.checks.length;
      console.log(`  ✗ error: ${(error as Error).message}`);
    }
  }

  const total = CHAT_EVAL_CASES.reduce((n, c) => n + c.checks.length, 0);
  const sorted = [...firstTextMs].sort((a, b) => a - b);
  const median = sorted[Math.floor(sorted.length / 2)] ?? 0;
  const fast = median > 0 && median < FIRST_TEXT_TARGET_MS;
  console.log(`\n${total - failed}/${total} verificaciones correctas`);
  console.log(
    `${fast ? '✓' : '✗'} RNF-4: primer texto, mediana ${median} ms · máximo ${sorted.at(-1) ?? 0} ms (objetivo < ${FIRST_TEXT_TARGET_MS} ms)`,
  );
  console.log(
    `Tokens: ${inputTokens} entrada · ${cacheReadTokens} leídos de caché · ${outputTokens} salida · costo real ~USD ${usd(inputTokens, outputTokens).toFixed(3)}`,
  );
  process.exitCode = failed > 0 || !fast ? 1 : 0;
}

await (process.argv.includes('--estimate') ? estimate() : run());
