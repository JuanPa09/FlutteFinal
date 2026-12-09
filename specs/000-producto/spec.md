# Spec 000 — Visión del producto

- **Estado:** Aprobada
- **Última actualización:** 2026-12-08

> Spec raíz. Define el producto completo a alto nivel y lo divide en features. Cada feature tendrá su propia spec detallada.

## 1. Visión
Una app móvil que convierte cualquier documentación (archivos o páginas web) en un **agente conversacional**
listo para que otras personas lo usen. El agente responde preguntas basándose en esa documentación, puede
**tomar pedidos** cuando la documentación describe productos a la venta y puede **actuar en sistemas externos**
cuando la documentación declara un servidor MCP (esto último queda **fuera del MVP**, ver §9).

## 2. Problema
Las empresas tienen su información repartida en catálogos, manuales y documentación web. Sus clientes no
encuentran respuestas rápido y crear un asistente propio exige conocimientos técnicos que la mayoría no tiene.

## 3. Actores
| Actor | Descripción |
|---|---|
| **Administrador** | Representa a un negocio. Carga la documentación, configura y publica agentes y gestiona los pedidos. |
| **Consumidor** | Usuario final. Descubre agentes, conversa con ellos y hace pedidos. |
| **Agente** | Asistente basado en Claude, construido a partir de la documentación de un administrador. |
| **Sistema externo** | Servicio de terceros que expone un servidor MCP (por ejemplo, una aerolínea). |

## 4. Casos de uso de referencia
1. **Tienda (agente de Ventas):** sube su catálogo con precios, usos y precauciones. Los consumidores preguntan y hacen pedidos por chat.
2. **SaaS (agente Informativo):** registra la URL de su documentación. Sus clientes preguntan cosas como "¿dónde está la opción X?".
3. **Aerolínea (Informativo + MCP externo):** su documentación declara un MCP. El agente consulta vuelos y reserva a través de él. *(Después del MVP: spec 010.)*

## 5. Tipos de agente
| Tipo | Se asigna cuando… | Capacidades |
|---|---|---|
| **Informativo** | La documentación no describe productos vendibles | Responder preguntas |
| **Ventas** | La documentación describe productos con precio | Responder preguntas + crear pedidos |

- **RN-0.1:** El sistema sugiere el tipo al procesar la documentación. El admin puede cambiar un agente de **Ventas a Informativo**, pero **no** de Informativo a Ventas.
- **RN-0.2:** La conexión a un MCP externo es independiente del tipo: cualquier agente puede tenerla si su documentación la declara y el admin la aprueba. *(Después del MVP: spec 010.)*

## 6. Estados de un pedido
`Pendiente → Confirmado → Enviado → Entregado`, y `Cancelado` desde Pendiente o Confirmado.

- **RN-0.3:** El agente crea el pedido en `Pendiente`, solo después de que el consumidor lo confirma en la app.
- **RN-0.4:** Solo el admin dueño del agente avanza el estado, y siempre al estado siguiente. También puede
  **cancelar** un pedido Pendiente o Confirmado, con un motivo que ve el consumidor (spec 009). Entregado y Cancelado
  son finales.
- **RN-0.5:** No hay pagos en línea en el MVP.

## 7. Mapa de features
Orden sugerido de implementación (cada fila tendrá su carpeta `specs/NNN-*`):

| # | Feature | Actor | Resumen | Depende de |
|---|---|---|---|---|
| 001 | Autenticación y registro | Todos | Login usuario/contraseña, registro con rol, sesión persistente | — |
| 002 | Gestión de agentes | Admin | Crear/listar/editar/eliminar agentes; cargar archivos y URLs | 001 |
| 003 | Ingesta y clasificación | Admin | Procesar la documentación, extraer conocimiento, sugerir tipo, detectar MCP | 002 |
| 004 | Configuración y publicación | Admin | Definir comportamiento e imagen del agente, previsualizar (tarjeta e inicio del chat), publicar/despublicar | 003 |
| 005 | Catálogo y favoritos | Consumidor | Ver agentes publicados, buscar, marcar favoritos | 004 |
| 006 | Chat con agente | Consumidor | Conversación en tiempo real basada en la documentación, historial; conversación de prueba del admin | 005 |
| 007 | MCP interno | Sistema | Servidor MCP propio con herramientas de catálogo y pedidos | 006 |
| 008 | Pedidos (consumidor) | Consumidor | Crear pedido desde el chat con confirmación; historial y detalle con estado | 007 |
| 009 | Pedidos (admin) | Admin | Ver pedidos de sus agentes y avanzar estados | 008 |
| 010 | MCP externo | Admin/Consumidor | Conectar el agente a MCP declarados en la documentación. **Fuera del MVP** (2026-12-08). | 006 |
| 011 | Corrección del catálogo | Admin | Corregir precios, resolver posibles duplicados y retirar productos; se mantiene tras cada análisis. **Se implementa antes de la 007.** | 006 |
| 012 | Respuestas inválidas del modelo | Sistema | Que el consumidor nunca vea marcas internas del modelo; reintentar o fallar con "Reintentar" si la respuesta solo traía eso | 006 |

## 8. Requisitos no funcionales
- **RNF-1 Seguridad:** las credenciales del LLM y de los MCP nunca llegan al dispositivo.
- **RNF-2 Seguridad:** el contenido de la documentación se trata como no confiable (protección contra prompt injection).
- **RNF-3 Privacidad:** un admin solo accede a sus agentes y a los pedidos de sus agentes; un consumidor solo a sus conversaciones y pedidos.
- **RNF-4 Experiencia:** las respuestas del chat se muestran progresivamente (streaming); el primer texto aparece en menos de ~3 s en condiciones normales.
- **RNF-5 Idioma:** UI en español; el agente responde en el idioma del consumidor.
- **RNF-6 Plataformas:** Android e iOS.

## 9. Fuera de alcance del MVP
- Pagos en línea, inventario o stock, facturación.
- Recuperación de contraseña por correo y login social.
- Varios administradores por negocio.
- Versión web de la app.
- Rastrear un sitio web completo (se procesan solo las URLs que se registran).
- Notificaciones push.
- Conectar servidores MCP externos (spec 010). La 003 los sigue detectando en la documentación, pero no se conectan.

## 10. Reglas generales del producto
Resueltas en la revisión del 2026-11-19. Las specs de cada feature deben respetarlas.

| Regla | Decisión | Aplica en |
|---|---|---|
| **RN-0.6** | Un admin puede tener **varios agentes** (N por admin). | 002 |
| **RN-0.7** | Formatos aceptados: **PDF, TXT, Markdown y CSV**, máximo **20 MB** por archivo. | 002, 003 |
| **RN-0.8** | Una URL procesa **solo esa página**. El admin puede registrar varias URLs por agente. | 002, 003 |
| **RN-0.9** | El consumidor **no puede cancelar** pedidos en el MVP. | 008 |
| **RN-0.10** | Hay **una conversación continua** por consumidor y agente, que se guarda y se puede reiniciar. | 006 |
| **RN-0.11** | "Mis pedidos" muestra **solo pedidos de agentes de Ventas**. Las acciones en MCP externos se quedan en el sistema externo. | 008, 010 |
| **RN-0.12** | Un MCP externo puede ser **público o usar un token** que configura el admin. OAuth queda fuera del MVP. *(La 010 entera queda fuera del MVP.)* | 010 |
| **RN-0.13** | Si se **actualiza la documentación** de un agente publicado, se reprocesa y el agente sigue publicado. El tipo se vuelve a sugerir, pero si el admin lo dejó como Informativo, se respeta. | 003, 004 |
| **RN-0.14** | El nombre de la app es **DocAgents**. | — |

## 11. Historial
| Fecha | Cambio |
|---|---|
| 2026-11-17 | Creación a partir de la idea inicial |
| 2026-11-19 | Preguntas abiertas resueltas y convertidas en reglas RN-0.6 a RN-0.14. Spec aprobada. |
| 2026-12-01 | Mapa: la conversación de prueba del admin pasa de la 004 a la 006 (decisión de la spec 004). |
| 2026-12-08 | Mapa: se agrega la 011 (corrección del catálogo), pendiente del roadmap de la 003. Se numera al final para no renumerar las demás, pero va antes de la 007. |
| 2026-12-08 | La 010 (MCP externo) sale del MVP por decisión del usuario. El MVP termina con la 009. Los MCP declarados se siguen detectando (003) pero no se conectan. |
| 2026-12-08 | §6 y RN-0.4: el admin puede cancelar un pedido Pendiente o Confirmado, con motivo (decisión de la spec 009, P2). |
| 2026-12-09 | Mapa: se agrega la 012 (respuestas inválidas del modelo), por un hallazgo de la evaluación de la 008. |
