# ADR-0004 — Herramientas del backend con NestJS 12

- **Estado:** Aceptado
- **Fecha:** 2026-11-19
- **Enmienda:** CLAUDE.md §7

## Contexto
La constitución pedía ESLint + Prettier para TypeScript. Al generar el backend (spec 001, T2), NestJS 12 creó el
proyecto con otra configuración por defecto:
- **ESM** (`"type": "module"`, imports relativos con `.js`).
- **oxlint** (con chequeo de tipos) en lugar de ESLint.
- **Vitest** en lugar de Jest.

## Decisión
Adoptar los valores por defecto de NestJS 12: oxlint + Prettier para lint y formato, y Vitest para tests unitarios y e2e.
Además se fijan dos versiones:
- **`@nestjs/jwt`** (estable) para emitir y verificar JWT, en lugar del nuevo `@nestjs/authentication` (0.1.x, inmaduro).
- **Prisma 7.10.1** con `@prisma/adapter-pg`: el tag `latest` de npm apuntaba a una RC de Prisma 8.

## Consecuencias
- (+) Se sigue la configuración oficial y soportada del framework; no hay que mantener una configuración de ESLint propia.
- (+) oxlint y Vitest son bastante más rápidos.
- (−) Algunos ejemplos de internet (Jest, CommonJS) no aplican tal cual: los mocks son `vi.fn()` y los imports llevan `.js`.
