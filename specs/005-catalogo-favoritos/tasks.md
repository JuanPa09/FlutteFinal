# Tareas 005 — Catálogo y favoritos

- **Plan:** [plan.md](./plan.md) (Aprobado)

> Reglas: cada tarea es pequeña, deja el proyecto compilando y referencia los CA que cubre. Al terminarla se marca `[x]`
> y se hace un commit `feat|test|chore(catalog|mobile): … [spec-005]`. Esta spec no llama al LLM: no hay evaluación con costo.

## Backend (`apps/backend`)
- [x] **T1** — Prisma: `Favorite` e índice `(status, publishedAt)` + migración con la extensión `unaccent` · —
- [x] **T2** — Módulo `catalog`: búsqueda normalizada, cursor y consulta paginada; `GET /catalog/agents` y `GET /catalog/agents/:id` con vistas de campos explícitos + tests · CA-1 a CA-11, CA-19, CA-20, RN-5.1 a RN-5.3
- [x] **T3** — Favoritos: `GET/PUT/DELETE /catalog/favorites` (idempotentes, despublicados disponibles para quitar) + e2e · CA-12 a CA-16, CA-20, RN-5.4
- [x] **T4** — Imagen: `GET /agents/:id/avatar` para consumidores si el agente está Publicado + e2e · RN-5.5

## App (`apps/mobile`)
- [x] **T5** — Feature `catalog`: dominio, datos, repositorio y casos de uso + tests · —
- [ ] **T6** — `AgentPublicCard` con negocio y `trailing`; la vista previa del admin muestra el negocio + tests · CA-2
- [ ] **T7** — Área del consumidor: `StatefulShellRoute` con Explorar y Favoritos, menú "Cuenta"; se quita la pantalla provisional + tests · CA-17
- [ ] **T8** — Explorar: búsqueda con espera, filtro, carga progresiva, actualizar, vacío, sin resultados y errores + tests · CA-1 a CA-8, CA-18
- [ ] **T9** — Favoritos: `FavoriteToggleController` optimista y pantalla Favoritos (no disponibles, quitar, vacío) + tests · CA-12 a CA-16, CA-18
- [ ] **T10** — Ficha del agente: encabezado, bienvenida y preguntas sin poder enviar, "Conversar" deshabilitado, no disponible + tests · CA-9 a CA-12

## Validación
- [ ] **T11** — Integración en simulador (preparación por HTTP), README, `validation.md`, todas las suites · todos
