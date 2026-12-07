# ADR-0008 — Chat: generación desacoplada de la conexión y streaming por SSE

- **Estado:** Propuesto
- **Fecha:** 2026-12-06
- **Spec:** [006 — Chat con agente](../../specs/006-chat/spec.md)

## Contexto
La spec 006 pide que las respuestas se vean **mientras se generan** (RNF-4, CA-4), que se puedan **detener** (CA-5) y
que una respuesta **termine y se guarde aunque la app se cierre o pierda la conexión** (CA-8). Además, solo puede
haber una respuesta en curso por conversación (RN-6.4). Hay que decidir cómo viaja el texto hasta la app y quién es
dueño de la generación.

## Decisión
1. **Transporte: Server-Sent Events** sobre la misma petición HTTP. `POST …/messages` responde
   `text/event-stream` con eventos `message`, `reply`, `delta`, `done` y `error`, más un comentario `: ping` cada
   15 s para que proxies y la app no corten una conexión inactiva mientras el modelo piensa.
2. **La generación no depende de la conexión.** El servidor guarda la respuesta como `STREAMING` y la ejecuta en un
   `ReplyHub` en memoria, que la lleva hasta el final y la guarda (`COMPLETE`, `STOPPED` o `FAILED`). La petición HTTP
   solo se **suscribe**: si se corta, la generación sigue.
3. **Reanudar:** `GET /chat/messages/:id/stream` vuelve a suscribirse (envía el texto acumulado y sigue con los
   `delta`). Si ya terminó, responde con `done` de inmediato.
4. **Detener es explícito:** `POST /chat/messages/:id/stop`. Cerrar la conexión **no** detiene (por CA-8).
   La **conversación de prueba del admin** es la excepción: no se guarda, así que cerrar la conexión sí la detiene.
5. **Una sola instancia (MVP).** El `ReplyHub` vive en el proceso. Al arrancar, el servidor marca como `FAILED`
   (`AI_INTERRUPTED`) las respuestas que quedaron `STREAMING` por una caída; el consumidor ve "Reintentar".

## Alternativas consideradas
- **WebSocket:** bidireccional, pero agrega un protocolo y su autenticación aparte. SSE usa la misma autenticación,
  los mismos guards y el mismo manejo de errores que el resto de la API REST.
- **Generación atada a la petición** (cancelar al desconectar): más simple, pero incumple CA-8 y desperdicia tokens
  ya pagados cuando el teléfono cambia de red.
- **Cola de trabajos (como la ingesta, ADR-0006) + polling:** robusto con varias instancias, pero agrega latencia al
  primer texto (RNF-4) y no aporta en una sola instancia.

## Consecuencias
- (+) El consumidor no pierde respuestas al cambiar de red o cerrar la app; no se pagan tokens en vano.
- (+) Detener, reanudar y "una respuesta a la vez" tienen un único dueño: el `ReplyHub` más el estado en la base.
- (−) Con **varias instancias** del backend, reanudar exige que la petición llegue a la instancia que genera. Si se
  escala, se reemplaza el `ReplyHub` por un canal compartido (por ejemplo, `LISTEN/NOTIFY` de Postgres o Redis) sin
  cambiar la API.
- (−) La app necesita un lector de SSE propio sobre `dio` (respuesta en bytes, separada por líneas).
