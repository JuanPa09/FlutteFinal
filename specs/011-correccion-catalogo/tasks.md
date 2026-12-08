# Tareas 011 — Corrección del catálogo

- **Plan:** [plan.md](./plan.md) (Aprobado)

> Reglas: cada tarea es pequeña, deja el proyecto compilando y referencia los CA que cubre. Al terminarla se marca `[x]`
> y se hace un commit `feat|test|chore(catalog|mobile): … [spec-011]`. Las pruebas automáticas usan los modelos falsos;
> la evaluación con Claude real (T10) tiene costo y se corre solo con aprobación.

## Backend (`apps/backend`)
- [x] **T1** — Prisma: `ProductCorrection` + migración; `productKey` a `core/catalog` (la ingesta la sigue usando igual) · RN-11.2
- [x] **T2** — `effectiveCatalog`: agrupar, aplicar correcciones, revisión (`DUPLICATE`, `CONFLICT`), en espera y resumen + tests · CA-1, CA-2, CA-7, CA-12 a CA-15, RN-11.8
- [x] **T3** — `GET /agents/:id/catalog` con la forma nueva y `PATCH /agents/:id/catalog/items` + e2e · CA-1 a CA-5, CA-7, CA-8, CA-10, CA-11, CA-14, CA-18, RN-11.4, RN-11.5
- [x] **T4** — Detalle del agente (vista previa vigente y `catalogReview`), atención `CATALOG_REVIEW` y `NO_PRODUCTS_OFFERED`, aviso al publicar + tests; e2e de correcciones a través de un nuevo análisis · CA-9, CA-12 a CA-15, RN-11.6, RN-11.7
- [x] **T5** — Chat: bloque `<catalogo_vigente>`, reglas nuevas, carga del catálogo en el chat y en la prueba del admin + tests · CA-16, CA-17, CA-19, RN-11.3

## App (`apps/mobile`)
- [x] **T6** — Dominio y datos: `CatalogItem`, `WaitingCorrection`, `CatalogReview`, `parsePriceInput`, `UpdateCatalogItem`, DTOs, errores y atención nueva + tests · CA-4
- [x] **T7** — Pantalla del catálogo: controlador con acciones, tarjetas, avisos, hoja "Corregir precio", duplicados, conflictos, en espera + tests · CA-1 a CA-14
- [x] **T8** — "Lo que aprendió el agente" y atención: vista previa vigente, aviso de revisión, textos de los motivos nuevos + tests · CA-9, RN-11.7

## Validación
- [x] **T9** — Integración en simulador, README, `validation.md`, todas las suites · todos
- [ ] **T10** — Evaluación con Claude real del chat (3 casos nuevos + los 12 de la 006, ~USD 0,06): **script listo**; falta la corrida, con tu aprobación · CA-16, CA-17, CA-19
