# Constitución del proyecto — DocAgents

Este archivo define las reglas no negociables del proyecto. Aplica a cualquier persona o agente
de IA que trabaje en el repositorio. Si una spec o un plan contradice este documento, gana este
documento (o se enmienda explícitamente, ver §9).

## 1. Metodología: Spec-Driven Development (obligatorio)

1. **Ninguna línea de código de producto se escribe sin una spec aprobada.**
2. Flujo por feature, en `specs/NNN-nombre-feature/`:
   1. `spec.md` → **qué** y **por qué** (sin tecnología). Estado: `Borrador → En revisión → Aprobada`.
   2. `plan.md` → **cómo** (arquitectura, modelos, endpoints, pantallas). Solo se escribe con la spec `Aprobada`.
   3. `tasks.md` → pasos pequeños, ordenados y verificables. Cada tarea referencia los criterios que cubre.
   4. Implementación → una tarea a la vez; se marca `[x]` al terminar con sus tests en verde.
   5. Validación → cada criterio de aceptación tiene al menos un test o una verificación manual documentada.
3. **Si un requisito cambia, se actualiza primero la spec** (y se anota en su sección "Historial"), después el plan y las tareas, y al final el código.
4. Todo lo ambiguo se marca como `[NECESITA ACLARACIÓN]` en la spec y se resuelve antes de aprobarla.
5. Las plantillas viven en `specs/_templates/`. La spec global del producto es `specs/000-producto/spec.md`.
6. Las decisiones técnicas relevantes se registran como ADR en `docs/adr/`.

## 2. Stack tecnológico

| Capa | Tecnología | ADR |
|---|---|---|
| App móvil | Flutter (Android + iOS), Dart 3 | ADR-0001 |
| Estado / DI | Riverpod | ADR-0001 |
| Backend | Node.js + NestJS (TypeScript) | ADR-0001 |
| Base de datos | PostgreSQL + Prisma | ADR-0001 |
| Autenticación | Usuario/contraseña, hash bcrypt/argon2, JWT (access + refresh) | ADR-0001 |
| LLM | API de Claude vía SDK oficial `@anthropic-ai/sdk`, **solo desde el backend** | ADR-0002 |
| MCP | SDK oficial `@modelcontextprotocol/sdk` (servidor interno + cliente hacia MCP externos) | ADR-0002 |
| Entorno local | Docker Compose (Postgres) | ADR-0001 |

## 3. Estructura del repositorio

```
/
├── CLAUDE.md                 ← esta constitución
├── docs/adr/                 ← decisiones de arquitectura
├── specs/
│   ├── _templates/           ← spec.md, plan.md, tasks.md
│   ├── 000-producto/         ← visión y mapa de features
│   └── NNN-feature/          ← una carpeta por feature
├── apps/
│   ├── mobile/               ← Flutter
│   └── backend/              ← NestJS (API REST + runtime del agente + MCP interno)
└── docker-compose.yml
```

## 4. Reglas de arquitectura — Flutter (`apps/mobile`)

- Organización **por feature**: `lib/features/<feature>/{data,domain,presentation}`. Lo compartido va en `lib/core/`.
- `domain` no importa Flutter ni paquetes de red; contiene entidades, contratos de repositorio y casos de uso.
- `presentation` no llama a la red directamente: siempre pasa por providers → casos de uso → repositorios.
- Ninguna lógica de negocio en los widgets.
- Navegación con `go_router` y guards por rol (admin / consumidor).
- **La app nunca contiene la API key de Claude ni credenciales de MCP.** Solo habla con nuestro backend.
- Tokens guardados con `flutter_secure_storage`.

## 5. Reglas de arquitectura — Backend (`apps/backend`)

- Un módulo NestJS por bounded context (`auth`, `agents`, `ingestion`, `chat`, `orders`, `mcp`).
- Los DTOs se validan con `class-validator`; nunca se confía en el input del cliente.
- Autorización por rol en cada endpoint (guards). Un admin solo ve y modifica **sus** agentes y pedidos.
- Secretos solo por variables de entorno (`.env` fuera de git; `.env.example` versionado).

## 6. Reglas para el LLM y MCP

- Modelo por defecto: `claude-opus-5-5`, configurable por variable de entorno.
- **La documentación cargada es contenido no confiable.** Se inyecta al modelo como *datos* y nunca como instrucciones. El system prompt debe indicarlo y las tools deben validar todo lo que reciben.
- Las acciones con efecto (crear un pedido, reservar en un MCP externo) **requieren confirmación explícita del usuario en la UI** antes de ejecutarse.
- La identidad del usuario (id del consumidor, id del agente) la inyecta el backend en las tool calls; **nunca se toma de lo que diga el modelo**.
- Conectar un MCP externo requiere aprobación del admin. Solo se permiten servidores MCP remotos por HTTPS.

## 7. Calidad

- Dart: `flutter analyze` sin warnings; `dart format`. TS: oxlint + Prettier, `strict: true`, tests con Vitest (ADR-0004).
- Tests: unitarios para casos de uso y servicios; widget tests para los criterios de aceptación de UI; e2e de backend para los flujos críticos (auth, pedidos).
- Una tarea solo está terminada cuando sus tests pasan.

## 8. Convenciones

- Código e identificadores en **inglés**; specs, docs y textos de UI en **español**.
- Commits: Conventional Commits que referencian la spec (`feat(auth): login con JWT [spec-001]`).
- Ramas: `feat/NNN-nombre-feature`.

## 9. Enmiendas

Para cambiar esta constitución hay que crear un ADR que lo justifique y actualizar este archivo en el mismo cambio.
