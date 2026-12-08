# Tareas 006 — Chat con agente

- **Plan:** [plan.md](./plan.md) (Aprobado)

> Reglas: cada tarea es pequeña, deja el proyecto compilando y referencia los CA que cubre. Al terminarla se marca `[x]`
> y se hace un commit `feat|test|chore(chat|mobile): … [spec-006]`. Las pruebas automáticas usan el modelo falso; la
> evaluación con Claude real (T13) tiene costo y se corre solo con aprobación.

## Backend (`apps/backend`)
- [x] **T1** — Prisma: `Conversation`, `ChatMessage`, `ChatUsage` + migración; variables `CHAT_*` y `ANTHROPIC_CHAT_*` · —
- [x] **T2** — Prompt del agente: reglas, documentación delimitada y saneada, configuración, ventana de mensajes + tests · RN-6.3, RN-6.5, CA-10 a CA-15
- [x] **T3** — Modelos de chat: `ChatModel`, `ClaudeChatModel` (streaming, abort, caché, errores compartidos con la 003) y `FakeChatModel` + tests · CA-4, CA-5, CA-7
- [x] **T4** — `ReplyHub`, límite diario (reservar/liberar), escritor SSE y recuperación al arrancar + tests · CA-5, CA-7, CA-8, RN-6.4
- [x] **T5** — Endpoints del consumidor: historial, enviar (SSE), reanudar, detener, reintentar, reiniciar y lista + e2e · CA-2 a CA-8, CA-17 a CA-24, CA-28, CA-29
- [x] **T6** — Conversación de prueba del admin `POST /agents/:id/test-chat` + e2e · CA-25 a CA-28

## App (`apps/mobile`)
- [x] **T7** — Lector SSE y feature `chat`: dominio, datos, repositorio y casos de uso + tests · —
- [x] **T8** — Widgets compartidos: formato básico con confirmación de enlaces, burbujas, compositor y `ChatView` + tests · CA-4 a CA-6, CA-9
- [x] **T9** — Chat del consumidor: `ConversationController`, pantalla, "Conversar" y preguntas de la ficha, reanudar, reiniciar, no disponible y límite + tests · CA-1 a CA-8, CA-17, CA-20 a CA-24
- [x] **T10** — Pestaña Conversaciones + tests · CA-18, CA-19, CA-22
- [x] **T11** — Vista previa del admin: conversación de prueba + tests · CA-25 a CA-27

## Validación
- [x] **T12** — Integración en simulador con el modelo falso, README, `validation.md`, todas las suites · todos
- [x] **T13** — Evaluación con Claude real (`npm run eval:chat`, 12 casos): **19/19** verificaciones; primer texto con mediana de 964 ms; costo real ~USD 0,05 (2026-12-08) · CA-10 a CA-16, CA-29, RNF-4
