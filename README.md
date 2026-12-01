# DocAgents

App móvil que convierte documentación (archivos o URLs) en agentes conversacionales basados en Claude,
con soporte para pedidos y conexión a servidores MCP.

El proyecto se desarrolla con **Spec-Driven Development**. Empieza por:

- [CLAUDE.md](CLAUDE.md) — constitución del proyecto (reglas no negociables)
- [specs/000-producto/spec.md](specs/000-producto/spec.md) — visión y mapa de features
- [docs/adr/](docs/adr/) — decisiones de arquitectura

## Estado

| Spec | Feature | Estado |
|---|---|---|
| [001](specs/001-autenticacion/) | Autenticación y registro | ✅ Implementada y validada ([validación](specs/001-autenticacion/validation.md)) |
| [002](specs/002-gestion-agentes/) | Gestión de agentes | ✅ Implementada y validada ([validación](specs/002-gestion-agentes/validation.md)) |
| 003–010 | Ver [mapa de features](specs/000-producto/spec.md#7-mapa-de-features) | Pendientes |

## Estructura

```
apps/backend   API NestJS 12 (auth, agentes y fuentes; luego chat y MCP interno)
apps/mobile    App Flutter (Android + iOS)
specs/         Specs, planes, tareas y validación por feature
docs/adr/      Decisiones de arquitectura
infra/         Scripts de infraestructura local
scripts/       Utilidades (prueba de integración)
```

## Requisitos

- Docker Desktop
- Node.js 24+
- Flutter 3.41+ (Dart 3.11) con Xcode 27 y/o Android SDK

## Levantar el entorno local

### 1. Base de datos

```bash
docker compose up -d          # Postgres en localhost:5432 (bases docagents y docagents_test)
```

### 2. Backend

```bash
cd apps/backend
npm install                   # también genera el cliente de Prisma
cp .env.example .env          # y cambia JWT_ACCESS_SECRET por un valor aleatorio:
                              # node -e "console.log(require('crypto').randomBytes(48).toString('base64url'))"
npx prisma migrate dev        # aplica las migraciones a la base de desarrollo
npm run start:dev             # http://localhost:3000
```

Los archivos que suben los admins se guardan en `STORAGE_DIR` (por defecto `apps/backend/storage/`, fuera de git).

### 3. App

```bash
cd apps/mobile
flutter pub get
flutter run                   # elige el simulador/emulador
```

Sin configuración extra, la app usa `http://localhost:3000` en el simulador de iOS y `http://10.0.2.2:3000`
en el emulador de Android. Para otro backend: `flutter run --dart-define=API_BASE_URL=https://...`.

> En un teléfono físico, `localhost` es el propio teléfono: usa la IP de tu Mac en la red local
> (`--dart-define=API_BASE_URL=http://192.168.x.x:3000`). El HTTP sin cifrar solo está permitido en builds debug.

## Pruebas

| Qué | Comando | Requiere |
|---|---|---|
| Backend: lint, build | `cd apps/backend && npm run lint && npm run build` | — |
| Backend: unitarias | `cd apps/backend && npm test` | — |
| Backend: e2e (API + Postgres) | `cd apps/backend && npm run test:e2e` | Postgres |
| App: análisis y formato | `cd apps/mobile && flutter analyze && dart format --set-exit-if-changed lib test` | — |
| App: unitarias y widgets | `cd apps/mobile && flutter test` | — |
| **Integración de punta a punta** | `scripts/integration-test.sh <id-dispositivo>` | Postgres + simulador abierto |

La prueba de integración maneja la app real en el simulador o emulador contra un backend real temporal
(puerto 3001, base `docagents_test` y una carpeta de archivos temporal), así que no toca tus datos de desarrollo.
El id del dispositivo se obtiene con `flutter devices`. Con `KEEP_STORAGE=1` se conservan los archivos subidos para inspeccionarlos.

Los e2e del backend y la prueba de integración usan la base `docagents_test`, que se vacía en cada ejecución.

## Notas

- **Código generado (app):** los modelos usan `freezed`/`json_serializable` y los archivos generados se versionan.
  Si cambias un modelo: `dart run build_runner build -d` (ver [apps/mobile/README.md](apps/mobile/README.md)).
- **Backend en ESM con Vitest y oxlint** (NestJS 12): ver [ADR-0004](docs/adr/0004-tooling-backend-nestjs-12.md)
  y [apps/backend/AGENTS.md](apps/backend/AGENTS.md).
- **iOS:** mínimo iOS 15; el simulador compila solo para arm64 (Apple Silicon).
