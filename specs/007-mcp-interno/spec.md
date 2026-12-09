# Spec 007 — MCP interno

- **Estado:** Aprobada · **Implementada y validada** ([validation.md](./validation.md)), incluida la evaluación con Claude real
- **Depende de:** 000 (Aprobada), 006 (Implementada), 011 (Implementada)
- **Última actualización:** 2026-12-08

> Esta spec describe QUÉ y POR QUÉ. No menciona tecnologías, librerías ni endpoints. Eso va en `plan.md`.

## 1. Contexto y objetivo
Hoy el agente de Ventas conoce los productos porque recibe el **catálogo vigente completo** en cada mensaje (011). Eso
funciona con catálogos pequeños, pero tiene límites:

- con cientos de productos, cada mensaje carga el catálogo entero, aunque la pregunta sea sobre uno;
- el agente no puede **buscar** ("¿qué tienen para piel sensible?") ni pedir el detalle de un producto cuando lo
  necesita;
- las specs siguientes necesitan que el agente **actúe**: proponer un pedido (008) y consultar su estado, con reglas
  que no dependan de lo que diga el modelo.

Esta feature crea el **servidor MCP interno** de DocAgents: un conjunto de **herramientas** que el agente usa durante
la conversación para consultar el catálogo de **su** negocio. El sistema decide qué agente y qué usuario hacen cada
consulta; el modelo solo elige qué buscar. Es la base sobre la que la 008 agrega los pedidos y la 010 conecta MCP
externos.

## 2. Actores
- **Consumidor:** conversa con un agente de Ventas; ve cuándo el agente consulta el catálogo.
- **Administrador:** prueba su agente en la conversación de prueba (006); puede conectar un cliente MCP propio (por
  ejemplo, MCP Inspector) a sus agentes para revisarlos.
- **Agente:** usa las herramientas para responder.
- **Sistema:** expone las herramientas, decide la identidad de cada consulta y valida todo lo que recibe.

## 3. Historias de usuario
- **HU-1:** Como consumidor, quiero que el agente encuentre los productos que me sirven aunque el catálogo sea grande.
- **HU-2:** Como consumidor, quiero precios y disponibilidad exactos, los mismos que definió el negocio.
- **HU-3:** Como consumidor, quiero saber que el agente está consultando el catálogo cuando tarda un poco más.
- **HU-4:** Como admin, quiero que mi agente use siempre el catálogo vigente, con mis correcciones (011).
- **HU-5:** Como admin, quiero tener la certeza de que el agente nunca ve ni ofrece productos de otro negocio.

## 4. Criterios de aceptación (formato EARS)

### Herramientas del catálogo
- **CA-1:** EL SISTEMA DEBE ofrecer al agente de Ventas una herramienta para **buscar productos** por texto (nombre,
  descripción, usos), que devuelva los que coinciden con su precio vigente y disponibilidad, de a lo sumo 10 por
  consulta.
- **CA-2:** EL SISTEMA DEBE ofrecer una herramienta para **ver el detalle** de un producto: nombre, precio vigente,
  disponibilidad, descripción, usos y precauciones.
- **CA-3:** Las herramientas DEBEN usar el **catálogo vigente** (011): precio corregido, productos retirados como "no
  disponible" y posibles duplicados sin resolver como "precio por confirmar".
- **CA-4:** SI una búsqueda no encuentra nada, ENTONCES la herramienta DEBE decirlo, y el agente DEBE responder que no
  lo encontró (con el contacto de respaldo si existe), sin inventar productos.
- **CA-5:** Un agente **Informativo** NO DEBE tener herramientas de catálogo.

### Identidad y seguridad
- **CA-6:** EL SISTEMA DEBE decidir el agente y el usuario de cada consulta a partir de la conversación en curso.
  Las herramientas NO DEBEN aceptar el agente, el negocio ni el usuario como dato del modelo, y nunca DEBEN devolver
  productos de otro agente.
- **CA-7:** EL SISTEMA DEBE validar los datos de cada llamada (largo del texto, identificadores). SI son inválidos,
  ENTONCES DEBE responder un error que el agente pueda entender, sin detener la conversación.
- **CA-8:** El texto que devuelven las herramientas viene de la documentación del admin y DEBE tratarse como **datos**,
  no como instrucciones (constitución §6), igual que la documentación (006, CA-13).

### En el chat
- **CA-9:** MIENTRAS el agente consulta el catálogo, la app DEBE mostrar el indicador "Consultando el catálogo…" en
  lugar de "escribiendo", sin mostrar qué busca.
- **CA-10:** EL SISTEMA DEBE limitar las consultas a **5 por respuesta**. SI se alcanza el límite, ENTONCES el agente
  DEBE responder con lo que ya sabe.
- **CA-11:** SI una herramienta falla (por ejemplo, la base no responde), ENTONCES el agente DEBE responder sin esa
  información y decir que no pudo consultarla, en lugar de que la respuesta entera falle.
- **CA-12:** "Detener" (006, CA-5) DEBE detener también una consulta en curso; lo escrito hasta ese momento se conserva.
- **CA-13:** Una respuesta con consultas cuenta como **un** mensaje para el límite diario (006, RN-6.4).
- **CA-14:** La conversación de prueba del admin (006, CA-25) DEBE usar las mismas herramientas, también en Borrador.
- **CA-15:** El historial guarda solo el texto de la respuesta; las consultas intermedias no se muestran al reanudar
  ni al abrir la conversación.

### Servidor MCP para clientes externos
- **CA-16:** CUANDO un cliente MCP externo se conecta al servidor interno para un agente, EL SISTEMA DEBE exigir una
  sesión válida de DocAgents y aplicar las mismas reglas de acceso que la app: el admin, a sus agentes (también en
  Borrador); el consumidor, a los Publicados. SI no hay sesión o el agente no es accesible, ENTONCES DEBE rechazar la
  conexión sin revelar si el agente existe.
- **CA-17:** El cliente externo DEBE ver las mismas herramientas de lectura que usa el agente (CA-1, CA-2), con los
  mismos datos y límites, y ninguna otra.

## 5. Reglas de negocio
- **RN-7.1:** Las herramientas consultan **solo** el catálogo vigente del agente de la conversación.
- **RN-7.2:** Las herramientas de esta spec **no tienen efectos**: solo leen. Las acciones con efecto (proponer y
  crear pedidos) llegan en la 008, con confirmación explícita del consumidor (constitución §6).
- **RN-7.3:** La identidad (consumidor, admin, agente) la pone el sistema; nunca sale de lo que diga el modelo.
- **RN-7.4:** Las reglas de la plataforma (006, RN-6.3) aplican también a lo que devuelven las herramientas.
- **RN-7.5:** Una búsqueda devuelve como máximo 10 productos; el texto de búsqueda tiene como máximo 200 caracteres.

## 6. Casos borde y errores
- El admin corrige un precio mientras el consumidor conversa → la siguiente consulta ya usa el precio nuevo.
- El agente se despublica durante una respuesta con consultas → la respuesta en curso termina (006, CA-23).
- El catálogo tiene 1.000 productos → la búsqueda responde igual de rápido y el agente no recibe el catálogo entero.
- El consumidor pide "todos los productos" → el agente muestra los primeros y ofrece buscar por tipo o nombre.
- Una búsqueda con texto vacío → devuelve los primeros productos ofrecidos.
- El producto pedido por identificador no existe o es de otro agente → "no encontrado", sin revelar nada más.
- El modelo pide una herramienta que no existe o con datos mal formados → error entendible para el agente (CA-7).

## 7. Fuera de alcance
- Proponer, crear o consultar pedidos → **spec 008**, que agrega sus herramientas a este servidor.
- Conectar MCP externos declarados en la documentación → **spec 010**.
- Editar el catálogo desde una herramienta.
- Búsqueda por similitud de significado (semántica); la búsqueda es por texto.

## 8. Decisiones de la revisión
Todas las propuestas se aceptaron y ya están incorporadas en la spec:
- **P1 — Pedidos:** las herramientas de pedidos van en la **008**, junto con los pedidos, su confirmación y sus
  pantallas → §7.
- **P2 — Clientes MCP externos:** **sí, con sesión**: el admin, a sus agentes; el consumidor, a los Publicados; solo
  lectura → CA-16, CA-17.
- **P3 — Indicador:** "Consultando el catálogo…", **sin detalles** → CA-9.
- **P4 — Límite:** **5 consultas por respuesta** → CA-10.
- **P5 (técnica):** si el catálogo completo sigue entrando al prompt se decide en el plan; la spec exige CA-3 y el caso
  borde de los 1.000 productos.

## 9. Historial
| Fecha | Cambio |
|---|---|
| 2026-12-08 | Creación |
| 2026-12-08 | Preguntas P1 a P4 resueltas e incorporadas (CA-17 nuevo). Spec aprobada. |
| 2026-12-08 | Implementación completa (T1–T9). Los 17 CA validados con pruebas automáticas, integración en simulador y MCP Inspector; la evaluación con Claude real (T10) queda lista para correr. |
| 2026-12-08 | Evaluación con Claude real (T10): 38/38 verificaciones. Spec cerrada. |
