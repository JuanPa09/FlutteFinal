# Tareas 008 — Pedidos (consumidor)

- **Plan:** [plan.md](./plan.md) (Aprobado)

> Reglas: cada tarea es pequeña, deja el proyecto compilando y referencia los CA que cubre. Al terminarla se marca `[x]`
> y se hace un commit `feat|test|chore(orders|mcp|chat|mobile): … [spec-008]`. Las pruebas automáticas usan los
> modelos falsos; la evaluación con Claude real (T11) tiene costo y se corre solo con aprobación.

## Backend (`apps/backend`)
- [x] **T1** — Prisma: `OrderProposal`, `Order`, `OrderItem` y sus enums + migración · RN-8.1, RN-8.7
- [x] **T2** — Reglas puras: armar una propuesta con el catálogo vigente y revalidarla al confirmar + tests · CA-3, CA-4, CA-7, RN-8.3
- [x] **T3** — MCP: contexto del servidor, `propose_order` y `get_order_status` + tests · CA-1, CA-3 a CA-5, CA-12, CA-17 a CA-19, CA-21, RN-8.6
- [x] **T4** — `/orders`: confirmar, descartar, lista, detalle y datos previos + e2e · CA-6 a CA-10, CA-6b, CA-13 a CA-16, CA-20, CA-22, RN-8.2, RN-8.6
- [x] **T5** — Chat: contexto de herramientas, evento `proposal`, propuesta en el historial, respuesta fallida sin propuesta, prompt 2026-12-10, modelo falso `[pedir …]` y `[estado]` + e2e · CA-1, CA-2, CA-5, CA-11, CA-17, CA-21

## App (`apps/mobile`)
- [x] **T6** — Feature `orders`: dominio (entidades, validadores), datos y casos de uso + tests · CA-6b
- [x] **T7** — Pestaña "Pedidos", detalle y navegación (4 pestañas) + tests · CA-13 a CA-16
- [x] **T8** — Chat: tarjeta de propuesta, hoja de datos de entrega, cambios de precio y prueba del admin + tests · CA-2, CA-5 a CA-11, CA-21

## Validación
- [x] **T9** — Integración en simulador del flujo de pedido, README · todos
- [x] **T10** — `validation.md` y todas las suites · todos
- [ ] **T11** — Evaluación con Claude real (4 casos nuevos + los 19 actuales; ~USD 0,88 sin caché, ~0,45 con caché): **script listo**; falta la corrida, con tu aprobación · CA-1, CA-3, CA-12, CA-17
