# Tareas 003 — Ingesta y clasificación

- **Plan:** [plan.md](./plan.md) (Aprobado)

> Reglas: cada tarea es pequeña, deja el proyecto compilando y referencia los CA que cubre. Al terminarla se marca `[x]`
> y se hace un commit `feat|test|chore(ingestion): … [spec-003]`. Nada de esta lista llama a la API real de Claude,
> salvo la evaluación de la T9, que solo se corre con aprobación explícita.

## Backend (`apps/backend`)
- [x] **T1** — Prisma: estados de fuente, campos de procesamiento, `AgentAnalysis`, `Product`, `DetectedMcpServer` + migración; variables de entorno validadas · —
- [x] **T2** — `TextFileExtractor` (UTF-8 / Windows-1252) y `PdfExtractor` (unpdf, detección de escaneo, límites) + tests con PDFs generados · CA-3, CA-4
- [x] **T3** — `SafeHttpClient` (IP validada al conectar, redirecciones, límites) y `WebPageExtractor` (Readability) + tests · CA-5, CA-6
- [x] **T4** — `KnowledgeModel`: esquema, prompt, implementación con `@anthropic-ai/sdk` (cliente simulado en tests) y modelo falso · CA-9, CA-15
- [x] **T5** — `AnalysisPostprocessor` (tipo, precios, moneda, duplicados, MCP) + tests · CA-10, CA-11, CA-14, CA-15
- [x] **T6** — `IngestionWorker`: procesar fuentes (reclamo con arrendamiento, extracción, límite total, fallos) + e2e · CA-1, CA-2, CA-7, CA-8
- [x] **T7** — `IngestionWorker`: analizar agentes (agrupación, instantáneas, reintentos con espera, sin fuentes) + e2e · CA-9, CA-16, CA-18, CA-19
- [x] **T8** — API: detalle y lista ampliados, catálogo, reintentar, reprocesar, tipo y moneda; los endpoints de la 002 despiertan al worker + e2e · CA-12, CA-13, CA-17, CA-20, CA-21
- [x] **T9** — Evaluación con Claude real (`npm run eval:ingestion`), escrita y lista; **se corre solo con aprobación** (estimado: ~USD 0,50 por corrida; pendiente de ejecutar) · CA-10, CA-11, CA-14, CA-15

## App (`apps/mobile`)
- [x] **T10** — Dominio y datos: estados de fuente, `AgentAnalysis`, `Product`, `McpServer`, operaciones nuevas del repositorio + tests · —
- [x] **T11** — Polling en detalle y lista; estado de cada fuente con motivo y "Reintentar" + tests · CA-1, CA-2, CA-7
- [x] **T12** — "Lo que aprendió el agente": estados, tipo, moneda, MCP y "Volver a procesar todo" + tests · CA-9 a CA-19, CA-21
- [x] **T13** — Pantalla de catálogo con precios formateados (`intl`) y posibles duplicados + tests · CA-11

## Validación
- [ ] **T14** — Integración en simulador con `AI_PROVIDER=fake`, README, `validation.md`, todas las suites · todos
