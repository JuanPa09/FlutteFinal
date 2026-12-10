# ADR-0012 — Integración continua: pruebas unitarias en GitHub Actions

- **Estado:** Aceptado
- **Fecha:** 2026-12-10
- **Spec:** — (infraestructura del repositorio; no cambia el comportamiento del producto)

## Contexto
La constitución (§7) dice que una tarea solo está terminada cuando sus tests pasan, pero hasta ahora eso se
comprobaba solo en la máquina de quien desarrolla. El repositorio ya está en GitHub (`origin`), así que un cambio
puede llegar a `main` sin que nadie haya corrido las pruebas.

Las suites del proyecto tienen requisitos distintos (ver README, "Pruebas"):

| Suite | Requiere |
|---|---|
| Backend: unitarias (Vitest, `*.spec.ts`) | nada |
| App: unitarias y widgets (`flutter test`, carpeta `test/`) | nada |
| Backend: e2e (`*.e2e-spec.ts`) | Postgres |
| Integración de punta a punta (`integration_test/`) | Postgres + simulador o emulador |
| Evaluaciones con Claude real | `ANTHROPIC_API_KEY` y costo por corrida |

## Decisión
1. **Un workflow de GitHub Actions** (`.github/workflows/unit-tests.yml`) con dos jobs en paralelo:
   - **Backend:** Node 24, `npm ci` (genera el cliente de Prisma en `postinstall`) y `npm test`.
   - **App:** Flutter 3.41.3 estable (la misma versión del desarrollo local), `flutter pub get` y `flutter test`.
2. **Corre en cada push a `main`, en cada pull request y a mano** (`workflow_dispatch`). Un push nuevo a la misma
   rama cancela la corrida anterior.
3. **Sin secretos ni servicios:** solo entran las suites que no necesitan base de datos, dispositivo ni API key. Se
   verificó en un checkout limpio, sin `.env` y con `TZ=UTC` (la zona horaria de los runners): 389 pruebas del
   backend y 690 de la app en verde.
4. **Permisos mínimos:** el token del workflow solo puede leer el repositorio (`contents: read`).

## Alternativas descartadas
- **Incluir los e2e del backend con un servicio de Postgres:** cubre más, pero suma tiempo y mantenimiento (migraciones,
  base de pruebas). Queda como siguiente paso natural; los e2e ya están preparados para una base vacía.
- **Incluir lint y análisis estático** (`oxlint`, `flutter analyze`, `dart format`): útil, pero fuera del alcance
  pedido (validar las pruebas unitarias). Se puede sumar como pasos de los mismos jobs.
- **Filtrar por rutas** (correr el job de la app solo si cambia `apps/mobile/`): ahorra minutos, pero un check que no
  corre queda "pendiente" si se marca como obligatorio en la protección de `main`. Con suites de menos de un minuto
  no compensa.

## Consecuencias
- Cada PR muestra si las pruebas unitarias pasan. Para que sea obligatorio, hay que marcar los checks
  `Backend (Vitest)` y `App (flutter test)` como requeridos en la protección de la rama `main` (configuración de
  GitHub, fuera del repositorio).
- Si se actualiza Flutter localmente, hay que actualizar `flutter-version` en el workflow en el mismo cambio.
- Ninguna prueba unitaria puede depender de la zona horaria, del `.env` ni de servicios externos; si lo hace, falla en
  CI.
