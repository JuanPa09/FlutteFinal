# DocAgents

App móvil que convierte documentación (archivos o URLs) en agentes conversacionales basados en Claude,
con soporte para pedidos y conexión a servidores MCP.

El proyecto se desarrolla con **Spec-Driven Development**. Empieza por:

- [CLAUDE.md](CLAUDE.md) — constitución del proyecto (reglas no negociables)
- [specs/000-producto/spec.md](specs/000-producto/spec.md) — visión y mapa de features
- [docs/adr/](docs/adr/) — decisiones de arquitectura

## Estructura

```
apps/backend   API NestJS (auth, agentes, chat, MCP interno)
apps/mobile    App Flutter (Android + iOS)
specs/         Specs, planes y tareas por feature
infra/         Scripts de infraestructura local
```

## Requisitos

- Docker Desktop
- Node.js 24+
- Flutter 3.41+

## Levantar el entorno local

```bash
docker compose up -d          # Postgres en localhost:5432 (bases docagents y docagents_test)
```

Las instrucciones del backend y de la app se completan en la tarea T19 de la spec 001.
