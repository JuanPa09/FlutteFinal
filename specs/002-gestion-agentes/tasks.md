# Tareas 002 — Gestión de agentes

- **Plan:** [plan.md](./plan.md) (Aprobado)

> Reglas: cada tarea es pequeña, deja el proyecto compilando y referencia los CA que cubre. Al terminarla se marca `[x]`
> y se hace un commit `feat|test|chore(agents): … [spec-002]`.

## Backend (`apps/backend`)
- [x] **T1** — Prisma: `Agent`, `Source` y enums + migración; variables `STORAGE_DIR`, `MAX_*` validadas; `storage/` en `.gitignore` · —
- [x] **T2** — `FileStorage` + `LocalFileStorage` (protección de *path traversal*) + unit tests · RN-2.7, RN-2.8
- [x] **T3** — `UrlNormalizer` + `UrlSafetyPolicy` (ADR-0005) en `core/security` + unit tests · CA-16, CA-17, CA-18
- [x] **T4** — `FileInspector` (extensión + contenido) + unit tests · CA-12, CA-13, CA-14
- [x] **T5** — CRUD de agentes (`/agents`): servicio, controlador, límites, propiedad + e2e · CA-1, 2, 3, 5–10, 22
- [x] **T6** — `POST /agents/:id/sources/urls` + e2e · CA-16, 17, 18, 21, 22
- [x] **T7** — `POST /agents/:id/sources/files` y `DELETE /agents/:id/sources/:sourceId` + e2e · CA-11–14, 19, 20, 21, 22

## App (`apps/mobile`)
- [x] **T8** — `Failure.notFound` / `Failure.rejected` + mapper; dominio de `agents` (entidades, contrato, validadores, reglas de archivo) + tests · CA-5, 12, 13, 16, 17
- [x] **T9** — Datos: DTOs, `AgentsRemoteDataSource` (multipart con progreso y cancelación), `AgentsRepositoryImpl` + tests · CA-22, 23
- [x] **T10** — Casos de uso, providers y controllers de lista/detalle + tests · CA-1, 2, 19
- [x] **T11** — `AgentsListScreen` (reemplaza el home del admin), estado vacío, menú con "Cerrar sesión", rutas + widget tests · CA-1–4
- [x] **T12** — `AgentFormScreen` (crear/editar) + widget tests · CA-5–8, 10, 23
- [ ] **T13** — `AgentDetailScreen`: fuentes, eliminar agente y fuentes, diálogo de URL + widget tests · CA-9, 16–20, 22
- [ ] **T14** — `FilePickerService`, `UploadQueueController` y UI de subida + tests · CA-11–15, 21

## Validación
- [ ] **T15** — Integración en simulador (crear → URL → archivo → eliminar), README, `validation.md`, todas las suites · todos
