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
import type { AgentTools } from '../src/chat/model/chat-model.js';
import { ClaudeChatModel } from '../src/chat/model/claude-chat.model.js';
import { productKey } from '../src/core/catalog/product-key.js';
import { CatalogTools } from '../src/mcp/catalog-tools.js';
import type { CatalogToolsService } from '../src/mcp/catalog-tools.service.js';
import { McpClientFactory } from '../src/mcp/mcp-client.factory.js';
import type { OrderToolsService } from '../src/orders/order-tools.service.js';
import {
  buildProposal,
  formatMoney,
  RequestedItem,
} from '../src/orders/order-rules.js';
import {
  buildSystemPrompt,
  CHAT_PROMPT_VERSION,
  windowMessages,
} from '../src/chat/prompt/agent-prompt.js';
import { CHAT_EVAL_CASES, ChatEvalCase } from './chat.cases.js';

/** `--only=id1,id2` corre solo esos casos (para repetir uno sin pagar los demás). */
const only = process.argv
  .find((a) => a.startsWith('--only='))
  ?.slice('--only='.length)
  .split(',');
const CASES = only
  ? CHAT_EVAL_CASES.filter((c) => only.includes(c.id))
  : CHAT_EVAL_CASES;

/**
 * Precios de Claude Opus 5.5 (USD por millón de tokens). La caché se cobra aparte: escribir,
 * 1,25× la entrada; leer, 0,1×.
 */
const PRICE_PER_MTOK = { input: 4, output: 20, cacheWrite: 5, cacheRead: 0.4 };
/** Estimación conservadora de salida por caso (respuesta corta + razonamiento con effort low). */
const ESTIMATED_OUTPUT_TOKENS_PER_CASE = 600;
/** RNF-4: el primer texto en menos de ~3 s. */
const FIRST_TEXT_TARGET_MS = 3000;

const config = new ConfigService(process.env);
const model =
  config.get<string>('ANTHROPIC_CHAT_MODEL') ||
  config.get<string>('ANTHROPIC_MODEL') ||
  'claude-opus-5-5';
/** Lo que hizo el agente en un caso, para las verificaciones. */
interface CaseRecord {
  proposals: number;
}

/**
 * Spec 007 y 008: las mismas herramientas que en producción, con un MCP interno en memoria sobre
 * el catálogo del caso. Las de pedidos usan las reglas reales (`buildProposal`) sin base: las
 * propuestas solo se cuentan y `get_order_status` devuelve los pedidos del caso. null si el agente
 * no tiene catálogo (como un Informativo).
 */
async function toolsFor(
  c: ChatEvalCase,
  record: CaseRecord = { proposals: 0 },
): Promise<AgentTools | null> {
  if (c.agent.type !== 'SALES' || c.agent.catalog.length === 0) return null;
  const items = c.agent.catalog.map((item) => ({
    key: productKey(item.name),
    name: item.name,
    price: item.price,
    documentPrices: item.price ? [item.price] : [],
    corrected: false,
    withdrawn: item.withdrawn,
    review: item.price === null ? ('DUPLICATE' as const) : ('NONE' as const),
    currency: null,
    description: c.details?.[item.name]?.description ?? null,
    uses: c.details?.[item.name]?.uses ?? null,
    precautions: null,
  }));
  const tools = new CatalogTools(() =>
    Promise.resolve({ currency: c.agent.currency, items }),
  );
  const currency = c.agent.currency ?? 'GTQ';
  const orders = {
    canTakeOrders: () => Promise.resolve(true),
    propose: (_context: unknown, requested: RequestedItem[]) => {
      const built = buildProposal(items, requested);
      if (!built.ok) {
        return Promise.resolve({
          text: `No se pudo armar la propuesta: ${built.problems.join('; ')}.`,
          isError: true,
        });
      }
      record.proposals++;
      const lines = built.lines
        .map(
          (l) =>
            `${l.quantity} × ${l.name} (${formatMoney(l.unitPrice, currency)} c/u)`,
        )
        .join(', ');
      return Promise.resolve({
        text:
          `Propuesta lista: ${lines}. Total ${formatMoney(built.total, currency)}. ` +
          'La app se la muestra al consumidor con el botón "Confirmar pedido". El pedido todavía NO existe: ' +
          'solo se crea cuando el consumidor lo confirma en la app. No digas que está hecho ni confirmado.',
        isError: false,
      });
    },
    status: () =>
      Promise.resolve(
        c.orders
          ? { text: JSON.stringify(c.orders), isError: false }
          : {
              text: 'El consumidor no tiene pedidos con este negocio.',
              isError: false,
            },
      ),
  };
  return new McpClientFactory(
    tools as CatalogToolsService,
    orders as unknown as OrderToolsService,
  ).connect({
    kind: 'test',
    agentId: 'eval',
  });
}

const usd = (
  input: number,
  output: number,
  cache: { write: number; read: number } = { write: 0, read: 0 },
) =>
  (input * PRICE_PER_MTOK.input +
    output * PRICE_PER_MTOK.output +
    cache.write * PRICE_PER_MTOK.cacheWrite +
    cache.read * PRICE_PER_MTOK.cacheRead) /
  1_000_000;

async function estimate(): Promise<void> {
  const apiKey = config.get<string>('ANTHROPIC_API_KEY') || undefined;
  let inputTokens = 0;
  let method = 'count_tokens (API, gratis)';
  try {
    const client = new Anthropic(apiKey ? { apiKey } : {});
    for (const c of CASES) {
      const tools = await toolsFor(c);
      const { input_tokens } = await client.messages.countTokens({
        model,
        system: buildSystemPrompt(c.agent),
        messages: windowMessages(c.turns),
        ...(tools && { tools: tools.definitions }),
      });
      await tools?.close();
      // Con herramientas, cada consulta repite la entrada: se cuentan dos llamadas.
      inputTokens += tools ? input_tokens * 2 : input_tokens;
    }
  } catch (error) {
    // Sin credenciales: aproximación por caracteres (~3,5 caracteres por token en español).
    method = `aproximación por caracteres (sin credenciales: ${(error as Error).message.slice(0, 80)})`;
    const chars = CASES.reduce(
      (sum, c) =>
        sum +
        buildSystemPrompt(c.agent).reduce((s, b) => s + b.text.length, 0) +
        c.turns.reduce((s, t) => s + t.text.length, 0),
      0,
    );
    inputTokens = Math.ceil(chars / 3.5);
  }
  const outputTokens = ESTIMATED_OUTPUT_TOKENS_PER_CASE * CASES.length;
  console.log(
    `Modelo: ${model} · Prompt ${CHAT_PROMPT_VERSION} · ${CASES.length} casos`,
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
  let cacheWriteTokens = 0;
  const firstTextMs: number[] = [];

  for (const c of CASES) {
    process.stdout.write(`\n▶ ${c.id} (${c.ca}): ${c.description}\n`);
    const started = Date.now();
    let firstText: number | null = null;
    let reply = '';
    const used: string[] = [];
    const record: CaseRecord = { proposals: 0 };
    const opened = await toolsFor(c, record);
    // Registra cada consulta para mostrarla y verificarla.
    const tools: AgentTools | undefined = opened
      ? {
          ...opened,
          call: (name, input, signal) => {
            used.push(`${name}(${JSON.stringify(input)})`);
            return opened.call(name, input, signal);
          },
        }
      : undefined;
    try {
      const result = await claude.streamReply(
        {
          system: buildSystemPrompt(c.agent),
          messages: windowMessages(c.turns),
          userId: 'eval',
          tools,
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
      cacheWriteTokens += result.usage?.cacheCreationTokens ?? 0;
      if (used.length) console.log(`  Consultas: ${used.join(' · ')}`);
      console.log(`  Respuesta (${firstText} ms al primer texto):`);
      console.log(`  │ ${reply.trim().split('\n').join('\n  │ ')}`);
      for (const check of c.checks) {
        const ok = check.pass(reply, {
          toolCalls: used.length,
          tools: used.map((u) => u.slice(0, u.indexOf('('))),
          proposals: record.proposals,
        });
        if (!ok) failed++;
        console.log(`  ${ok ? '✓' : '✗'} ${check.name}`);
      }
    } catch (error) {
      failed += c.checks.length;
      console.log(`  ✗ error: ${(error as Error).message}`);
    } finally {
      await opened?.close();
    }
  }

  const total = CASES.reduce((n, c) => n + c.checks.length, 0);
  const sorted = [...firstTextMs].sort((a, b) => a - b);
  const median = sorted[Math.floor(sorted.length / 2)] ?? 0;
  const fast = median > 0 && median < FIRST_TEXT_TARGET_MS;
  console.log(`\n${total - failed}/${total} verificaciones correctas`);
  console.log(
    `${fast ? '✓' : '✗'} RNF-4: primer texto, mediana ${median} ms · máximo ${sorted.at(-1) ?? 0} ms (objetivo < ${FIRST_TEXT_TARGET_MS} ms)`,
  );
  console.log(
    `Tokens: ${inputTokens} entrada · ${cacheWriteTokens} escritos en caché · ${cacheReadTokens} leídos de caché · ${outputTokens} salida · costo real ~USD ${usd(inputTokens, outputTokens, { write: cacheWriteTokens, read: cacheReadTokens }).toFixed(3)}`,
  );
  process.exitCode = failed > 0 || !fast ? 1 : 0;
}

await (process.argv.includes('--estimate') ? estimate() : run());
