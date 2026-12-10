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
| [003](specs/003-ingesta-clasificacion/) | Ingesta y clasificación | ✅ Implementada y validada ([validación](specs/003-ingesta-clasificacion/validation.md)), incluida la evaluación con Claude real |
| [004](specs/004-configuracion-publicacion/) | Configuración y publicación | ✅ Implementada y validada ([validación](specs/004-configuracion-publicacion/validation.md)) |
| [005](specs/005-catalogo-favoritos/) | Catálogo y favoritos | ✅ Implementada y validada ([validación](specs/005-catalogo-favoritos/validation.md)) |
| [006](specs/006-chat/) | Chat con agente | ✅ Implementada y validada ([validación](specs/006-chat/validation.md)), incluida la evaluación con Claude real |
| [011](specs/011-correccion-catalogo/) | Corrección del catálogo (va antes de la 007) | ✅ Implementada y validada ([validación](specs/011-correccion-catalogo/validation.md)), incluida la evaluación con Claude real |
| [007](specs/007-mcp-interno/) | MCP interno | ✅ Implementada y validada ([validación](specs/007-mcp-interno/validation.md)), incluida la evaluación con Claude real |
| [008](specs/008-pedidos-consumidor/) | Pedidos (consumidor) | ✅ Implementada y validada ([validación](specs/008-pedidos-consumidor/validation.md)) |
| [009](specs/009-pedidos-admin/) | Pedidos (admin) | ✅ Implementada y validada ([validación](specs/009-pedidos-admin/validation.md)), incluida la evaluación con Claude real |
| 010 | MCP externo | ⏸️ Fuera del MVP ([spec 000](specs/000-producto/spec.md#9-fuera-de-alcance-del-mvp)) |
| [012](specs/012-respuestas-invalidas/) | Protección contra respuestas inválidas del modelo | ✅ Implementada y validada ([validación](specs/012-respuestas-invalidas/validation.md)) |

## Estructura

```
apps/backend   API NestJS 12 (auth, agentes, fuentes, ingesta y análisis, catálogo, chat con Claude, MCP interno y pedidos)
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

**Análisis con Claude (spec 003).** El backend lee las fuentes y analiza cada agente en segundo plano (ADR-0006).
Para el análisis real hace falta `ANTHROPIC_API_KEY` en `apps/backend/.env`; sin ella, las fuentes se leen igual
pero el análisis queda como "servicio de IA no configurado". Para desarrollar sin costo: `AI_PROVIDER=fake`
(modelo determinista que detecta líneas como `Jabón — Q25.00`).

**Imágenes de los agentes (spec 004).** El backend re-codifica toda imagen subida con `sharp` (WebP de 512×512, sin
metadatos como la ubicación GPS) y la sirve por su propio endpoint ([ADR-0007](docs/adr/0007-imagenes-de-agentes.md)).
`sharp` instala sus binarios con `npm install`; no hace falta compilar nada.

**Búsqueda del catálogo (spec 005).** La búsqueda sin tildes usa la extensión `unaccent` de Postgres; la activa la
migración y viene incluida en la imagen oficial de Postgres de `docker-compose.yml`.

**Chat (spec 006).** Las respuestas llegan por streaming (SSE) y el servidor las termina y guarda aunque la app se
desconecte ([ADR-0008](docs/adr/0008-chat-streaming-y-generacion.md)). Cada mensaje llama a Claude: hay un límite de
`CHAT_DAILY_LIMIT` (50) mensajes por usuario y día, contado en `CHAT_DAY_TIMEZONE`. El modelo del chat se puede
cambiar con `ANTHROPIC_CHAT_MODEL` y `ANTHROPIC_CHAT_EFFORT` (por defecto, el de `ANTHROPIC_MODEL` con esfuerzo
`low`). Con `AI_PROVIDER=fake`, el agente responde con un texto de prueba, sin costo.

**Corrección del catálogo (spec 011).** El admin corrige precios, resuelve posibles duplicados y retira productos
desde el catálogo del agente. Las correcciones pertenecen al agente (se reconocen por el nombre del producto) y se
vuelven a aplicar después de cada análisis; el chat usa ese catálogo vigente por encima de los precios de la
documentación.

**MCP interno (spec 007).** El agente de Ventas consulta el catálogo vigente con las herramientas `search_products` y
`get_product` de un servidor MCP propio ([ADR-0009](docs/adr/0009-herramientas-del-agente-mcp-interno.md)), con un
máximo de `CHAT_MAX_TOOL_CALLS` (5) consultas por respuesta. El mismo servidor acepta clientes externos por Streamable
HTTP en `/mcp/agents/<id-del-agente>`, con el token de la app en `Authorization: Bearer …` (el admin, a sus agentes; el
consumidor, a los Publicados). Por ejemplo, con MCP Inspector:

```bash
npx @modelcontextprotocol/inspector@2.16.0 --cli --transport http \
  --server-url http://localhost:3000/mcp/agents/<id-del-agente> \
  --header "Authorization: Bearer <access-token>" \
  --method tools/call --tool-name search_products --tool-arg query=lavanda
```

Con `AI_PROVIDER=fake`, escribir `[buscar <texto>]` en el chat hace que el agente consulte el catálogo, sin costo.

**Pedidos (spec 008).** El agente de Ventas arma una **propuesta** con `propose_order`; la app la muestra como tarjeta y
el pedido solo se crea cuando el consumidor toca "Confirmar pedido" y da sus datos de entrega
([ADR-0010](docs/adr/0010-propuestas-y-pedidos.md)). Al confirmar, el servidor vuelve a calcular los precios: si algo
cambió, actualiza la propuesta y pide confirmar otra vez. Los pedidos se ven en la pestaña **Pedidos**. Con
`AI_PROVIDER=fake`, `[pedir <producto> x<n>]` propone un pedido y `[estado]` consulta los pedidos.

**Pedidos del negocio (spec 009).** El admin tiene una barra con **Agentes** y **Pedidos** (con la cantidad de
Pendientes). Avanza cada pedido al estado siguiente (Pendiente → Confirmado → Enviado → Entregado) o lo cancela con un
motivo que ve el consumidor. Cada cambio se aplica solo si el pedido sigue en el estado que vio la app, así nunca se salta
un estado ([ADR-0011](docs/adr/0011-estados-del-pedido.md)).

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
| **Integración de punta a punta** | `scripts/integration-test.sh <id-dispositivo> [archivo]` | Postgres + simulador de iOS o emulador de Android abierto |
| Evaluación del análisis con Claude real (**con costo**, ~USD 0,10) | `cd apps/backend && npm run eval:ingestion -- --estimate` (estima, gratis) · `npm run eval:ingestion` (corre) | `ANTHROPIC_API_KEY` |
| Evaluación del chat con Claude real (**con costo**, ~USD 0,30 con caché; 19 casos) | `cd apps/backend && npm run eval:chat -- --estimate` (estima, gratis) · `npm run eval:chat` (corre) | `ANTHROPIC_API_KEY` |

La prueba de integración maneja la app real en el simulador o emulador contra un backend real temporal
(puerto 3001, base `docagents_test`, una carpeta de archivos temporal, el worker de ingesta encendido y la IA en modo
`fake`), así que no toca tus datos de desarrollo ni genera costo.
El id del dispositivo se obtiene con `flutter devices`. Con `KEEP_STORAGE=1` se conservan los archivos subidos para inspeccionarlos.
Pasa completa (12/12) en el simulador de iOS (iPhone 17 Pro) y en el emulador de Android (Android 16, API 36). En
Android, la app llega al backend por `10.0.2.2`, permitido en HTTP solo en los builds debug.

Los e2e del backend y la prueba de integración usan la base `docagents_test`, que se vacía en cada ejecución.

**CI:** GitHub Actions corre las pruebas unitarias del backend y de la app en cada push a `main` y en cada pull request
([.github/workflows/unit-tests.yml](.github/workflows/unit-tests.yml), [ADR-0012](docs/adr/0012-ci-pruebas-unitarias.md)).
Las suites que necesitan Postgres, dispositivo o API key siguen siendo locales.

## Notas

- **Código generado (app):** los modelos usan `freezed`/`json_serializable` y los archivos generados se versionan.
  Si cambias un modelo: `dart run build_runner build -d` (ver [apps/mobile/README.md](apps/mobile/README.md)).
- **Backend en ESM con Vitest y oxlint** (NestJS 12): ver [ADR-0004](docs/adr/0004-tooling-backend-nestjs-12.md)
  y [apps/backend/AGENTS.md](apps/backend/AGENTS.md).
- **iOS:** mínimo iOS 15; el simulador compila solo para arm64 (Apple Silicon).
- **Imagen del agente (app):** `image_picker` + `image_cropper` (fijado en 12.x: la 13 exige Flutter 3.47). En Android,
  el recorte usa `UCropActivity`, declarada en el `AndroidManifest`; en iOS, la app pide permiso solo para la galería.
