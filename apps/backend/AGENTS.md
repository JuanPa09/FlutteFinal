# AGENTS.md — apps/backend

Las reglas del proyecto están en `/CLAUDE.md` (constitución) y tienen prioridad sobre este archivo.

## Notas de NestJS 12

- Esta versión de NestJS puede ser más nueva que lo que conoces. https://docs.nestjs.com/llms.txt indexa su documentación.
- Antes de agregar una librería, revisa si Nest tiene un paquete oficial (config, jwt, throttler, mcp, etc.).
- Nest y este proyecto son **ESM**: los imports relativos terminan en `.js`, no existe `__dirname`
  (usa `import.meta.dirname`), y los tests corren con **Vitest** (`vi.fn()`, no `jest.fn()`).
- Lint con **oxlint** (`npm run lint`), formato con Prettier (`npm run format`). Ver ADR-0004.
