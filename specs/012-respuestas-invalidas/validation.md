# Validación 012 — Protección contra respuestas inválidas del modelo

- **Spec:** [spec.md](./spec.md) · **Plan:** [plan.md](./plan.md) · **Tareas:** [tasks.md](./tasks.md)
- **Fecha:** 2026-12-09
- **Resultado:** ✅ Los 9 criterios de aceptación y las reglas RN-12.1 a RN-12.3 tienen pruebas automáticas en verde, con
  el modelo falso.
- **Sin evaluación con Claude real:** la falla no se puede provocar a voluntad (008, §6). Las pruebas simulan
  exactamente lo que se vio (`antml:reasoning_effort=5`), también partido entre fragmentos.

## 1. Ejecución

| Suite | Resultado |
|---|---|
| Backend: lint (oxlint), Prettier y build | ✅ sin advertencias |
| Backend: unitarias (Vitest) | ✅ 389/389 (37 nuevas) |
| Backend: e2e contra Postgres | ✅ 431/431 (dos corridas seguidas; 6 nuevas) |
| App: `flutter analyze` + pruebas | ✅ 690/690 (la app no cambió) |
| Integración en iPhone 17 Pro (simulador): chat y pedidos | ✅ 2/2 (el resto de la integración no toca el chat) |

## 2. Trazabilidad por criterio

Abreviaturas: **BU** = backend unitario · **BE** = backend e2e · **MUT** = verificada por mutación.

| CA | Criterio (resumen) | Pruebas |
|---|---|---|
| CA-1 | La marca no llega a la app, ni por un momento, aunque venga partida | BU `control-marks`: 6 textos partidos en **todos los cortes posibles** de 2 y 3 fragmentos y de a un carácter; lo mostrado hasta cada momento siempre es el comienzo del texto limpio (**MUT**: sin retener, fallan 6) · BE: el SSE no trae `antml` |
| CA-2 | Se conserva el texto válido, sin líneas vacías sobrantes | BU (marca al inicio, en medio y al final) · BE |
| CA-3 | Lo guardado y lo que vuelve al modelo está limpio | BE (lo guardado; el siguiente turno, registrado en el modelo falso, no trae `antml`) |
| CA-4 | Solo basura o vacía → un reintento invisible | BU `reply-hub` (basura y luego texto: solo se muestra el texto; vacía sin marcas también reintenta) · BE (dos llamadas al modelo) |
| CA-5 | Si se repite, falla con "Reintentar"; no se guarda ni cuenta para el límite | BU · BE (`AI_INVALID_REPLY` con su mensaje, fila `FAILED` sin texto, límite diario en 0, historial con el motivo) |
| CA-6 | Con propuesta no se reintenta: nunca dos propuestas | BU (**MUT**: reintentando aunque haya propuesta, falla) |
| CA-7 | Detener durante el reintento | BU (queda `STOPPED` sin texto) |
| CA-8 | Registro en los logs, sin el texto | BU (JSON con agente, marcas, intento y acción; sin el texto de la respuesta) |
| CA-9 | También en la conversación de prueba del admin | BE (limpia y falla igual) |

| RN | Pruebas |
|---|---|
| RN-12.1 qué es una marca | BU: 10 casos que se quitan y 9 textos normales que no se tocan ("xantml:", "a < b", `<b>`, un correo, "antml: …"); más de 200 caracteres sin cerrar es texto |
| RN-12.2 un solo reintento | BU (con tres respuestas preparadas, solo se usan dos; **MUT**: con 1 intento fallan 4) |
| RN-12.3 no reescribe | BU (solo se quitan marcas y los espacios que las siguen) |

## 3. Decisiones aplicadas durante la implementación

- **Se guarda exactamente lo que se mostró.** El plan proponía recortar los espacios del final al guardar. La 006 exige
  que lo transmitido sea igual a lo guardado (al reanudar, CA-8), y su e2e lo detectó. Ahora lo guardado es lo emitido,
  sin marcas. El único efecto es un espacio invisible al final si la marca cerraba la respuesta.
- **Lo retenido no se guarda al detener.** Si el consumidor detiene justo cuando el filtro retenía un posible comienzo
  de marca (por ejemplo, una "a" suelta), ese carácter no se mostró y tampoco se guarda (CA-7).
- **Uso de tokens:** se suman los dos intentos, para que el costo registrado sea el real.

## 4. Hallazgos

- **T3, la e2e de la 006 encontró una diferencia** entre lo transmitido y lo guardado (el espacio final). Se corrigió
  antes de cerrar (§3).
- **T2, una prueba vieja del hub** emitía solo "a", que el filtro retiene porque podría ser el comienzo de `antml:`. Se
  cambió por una letra que no es ambigua.
- **Pendiente:** saber cuánto pasa en producción. El registro `reply_control_marks` en los logs lo va a mostrar.
