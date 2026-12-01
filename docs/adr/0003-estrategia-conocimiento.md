# ADR-0003 — Estrategia de conocimiento (ingesta de documentación)

- **Estado:** Aceptado (implementado en la spec 003; ver su plan para los detalles)
- **Fecha:** 2026-11-17

## Contexto
El agente debe responder con base en archivos (PDF, TXT, MD, CSV) y URLs. Hay que decidir cómo llega ese conocimiento al modelo.

## Decisión (MVP)
1. **Ingesta:** el backend extrae texto de cada fuente (PDF → texto, HTML → texto limpio) y lo guarda normalizado.
2. **Análisis con Claude (una vez por cambio de documentación):** una llamada con *structured outputs* devuelve:
   tipo sugerido (`informativo | ventas`), resumen, **catálogo estructurado** (si hay productos: nombre, precio,
   descripción, usos, precauciones) y **MCP declarados** (URL y descripción).
3. **En el chat:** sin RAG ni embeddings en el MVP. La documentación procesada se incluye como bloque de datos en el
   contexto, con **prompt caching**, aprovechando la ventana de 1M tokens. El catálogo estructurado se consulta
   mediante las tools del MCP interno (`search_products`), así precios y nombres salen de la base de datos y no de la memoria del modelo.

## Alternativas
- **RAG con base vectorial:** escala a documentaciones enormes, pero agrega infraestructura. Se reconsidera si una
  documentación supera un umbral (por ejemplo, 300K tokens).

## Consecuencias
- (+) Simple, sin infraestructura extra, buena calidad de respuesta.
- (+) Los precios de los pedidos salen de la base de datos y no de la "memoria" del modelo.
- (−) El costo por conversación crece con el tamaño de la documentación (lo mitiga el caching).
