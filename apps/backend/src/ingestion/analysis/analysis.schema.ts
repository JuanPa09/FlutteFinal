import { z } from 'zod';

/**
 * Salida estructurada que se le pide a Claude (plan 003 §7.2).
 * El tipo de agente NO está aquí: lo decide el servidor (§7.4).
 * Solo tipos simples: las validaciones finas las hace AnalysisPostprocessor.
 */
export const AnalysisSchema = z.object({
  summary: z.string(),
  language: z.string(),
  currency: z.string().nullable(),
  products: z.array(
    z.object({
      name: z.string(),
      price: z.number(),
      currency: z.string().nullable(),
      description: z.string().nullable(),
      uses: z.string().nullable(),
      precautions: z.string().nullable(),
    }),
  ),
  mcpServers: z.array(z.object({ url: z.string(), description: z.string() })),
});

export type RawAnalysis = z.infer<typeof AnalysisSchema>;
