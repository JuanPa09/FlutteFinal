# ADR-0006 — Trabajos en segundo plano con Postgres como cola

- **Estado:** Aceptado
- **Fecha:** 2026-12-01
- **Origen:** spec 003 (RN-3.1: el procesamiento no bloquea y sigue aunque el admin cierre la app)

## Contexto
Procesar una fuente (descargar una página, extraer el texto de un PDF, transcribir un escaneo) y analizar un agente con
Claude tarda de segundos a minutos. No puede hacerse dentro de la petición HTTP del admin. Necesitamos:
- trabajos que sobrevivan a un reinicio del backend;
- que no se procesen dos veces si hay más de una instancia;
- esperar a que terminen todas las fuentes antes de analizar el agente (un único análisis por tanda).

## Decisión
**Postgres es la cola**; no se agrega Redis ni otro servicio.

- El estado de cada trabajo vive en la propia fila: `sources.status` y `agents.analysisStatus`.
- **Reclamar trabajo:** un `UPDATE … WHERE id = (SELECT … FOR UPDATE SKIP LOCKED LIMIT 1) RETURNING *` toma un trabajo
  pendiente de forma atómica. Varias instancias pueden convivir sin repartirse el mismo trabajo.
- **Arrendamiento:** el trabajo reclamado recibe un `lockedUntil`. Si el proceso muere, al vencer el plazo otro lo retoma.
- **Disparo:** un *worker* en el backend revisa la cola cada pocos segundos. Además se le "despierta" al crear o reintentar
  una fuente, así el admin no espera al siguiente ciclo.
- **Agrupación:** el análisis de un agente espera a que no le queden fuentes pendientes y a un breve tiempo de calma.
- **Tests:** el worker se puede apagar por variable de entorno y ejecutar paso a paso (`runOnce()`), lo que lo hace determinista.
- **App:** consulta el estado periódicamente (*polling*) mientras haya algo en proceso; deja de hacerlo al terminar.

## Alternativas consideradas
- **BullMQ + Redis:** cola madura con reintentos y panel, pero suma un servicio más a la infraestructura del curso.
  Se puede migrar si el volumen lo exige; el resto del código no depende de cómo se reclaman los trabajos.
- **Server-Sent Events / WebSockets** para el progreso: mejor experiencia, pero el chat (spec 006) definirá el canal
  en tiempo real. Por ahora el *polling* basta y es simple de probar.

## Consecuencias
- (+) Sin infraestructura nueva; las transacciones de negocio y la cola viven en la misma base.
- (+) Resistente a reinicios y a múltiples instancias.
- (−) Revisar la cola cada pocos segundos genera algunas consultas aunque no haya trabajo (son baratas y usan índices).
