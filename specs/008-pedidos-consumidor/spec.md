# Spec 008 — Pedidos (consumidor)

- **Estado:** Aprobada · **Implementada y validada** ([validation.md](./validation.md))
- **Depende de:** 000 (Aprobada), 006 (Implementada), 007 (Implementada), 011 (Implementada)
- **Última actualización:** 2026-12-08

> Esta spec describe QUÉ y POR QUÉ. No menciona tecnologías, librerías ni endpoints. Eso va en `plan.md`.

## 1. Contexto y objetivo
Hoy el agente de Ventas responde precios y consulta el catálogo (006, 007), pero cuando el consumidor quiere comprar
le dice que todavía no toma pedidos y lo deriva al contacto (006, CA-15). Esta feature cierra el caso de uso principal
de una tienda (000, §4): **pedir desde el chat**.

1. Mientras conversa, el agente arma una **propuesta de pedido** con los productos y cantidades que pidió el consumidor.
2. La app la muestra como una **tarjeta** con el detalle y el total. El pedido **solo se crea** cuando el consumidor
   toca **"Confirmar pedido"** (RN-0.3, constitución §6). El agente no puede crearlo por su cuenta.
3. El consumidor ve sus pedidos en **"Mis pedidos"**, con su estado, y puede preguntarle al agente cómo va un pedido.

Gestionar los pedidos (verlos y avanzar su estado) es del admin, en la **spec 009**.

## 2. Actores
- **Consumidor:** pide productos en el chat, confirma la propuesta y consulta sus pedidos.
- **Agente:** arma la propuesta con el catálogo vigente y responde por el estado de los pedidos.
- **Sistema:** calcula precios y totales, valida la propuesta y crea el pedido solo con la confirmación.

## 3. Historias de usuario
- **HU-1:** Como consumidor, quiero pedirle al agente lo que quiero comprar y ver un resumen claro antes de confirmar.
- **HU-2:** Como consumidor, quiero tener la seguridad de que no se crea ningún pedido sin que yo lo confirme.
- **HU-3:** Como consumidor, quiero ver mis pedidos y en qué estado está cada uno.
- **HU-4:** Como consumidor, quiero preguntarle al agente cómo va mi pedido.
- **HU-5:** Como admin, quiero que los pedidos tengan precios correctos y los datos necesarios para entregarlos.

## 4. Criterios de aceptación (formato EARS)

### Proponer un pedido
- **CA-1:** CUANDO el consumidor dice en el chat que quiere comprar productos de un agente de Ventas, el agente DEBE
  armar una **propuesta** con los productos y cantidades, usando el catálogo vigente (011).
- **CA-2:** La app DEBE mostrar la propuesta como una **tarjeta** en la conversación: cada producto con su cantidad,
  precio unitario y subtotal; el **total**, la moneda; y los botones **"Confirmar pedido"** y **"Descartar"**.
- **CA-3:** Los precios y el total los DEBE calcular el **sistema** con el catálogo vigente, nunca el modelo. SI el
  modelo propone un producto que no está, que está retirado o que tiene el precio por confirmar (011), ENTONCES la
  propuesta NO DEBE armarse y el agente DEBE explicarlo.
- **CA-4:** Las cantidades DEBEN ser enteras, de 1 a 99 por producto, con un máximo de 20 productos distintos por
  pedido. SI la propuesta no cumple, ENTONCES no se arma y el agente lo explica.
- **CA-5:** El consumidor PUEDE pedirle al agente que cambie la propuesta (agregar, quitar, cambiar cantidades). La
  nueva propuesta **reemplaza** a la anterior, que queda marcada como "Reemplazada" y ya no se puede confirmar.

### Confirmar
- **CA-6:** CUANDO el consumidor toca "Confirmar pedido", EL SISTEMA DEBE pedir los **datos de entrega**: teléfono y
  dirección (obligatorios) y una nota (opcional), con los del último pedido ya escritos. Al aceptarlos, DEBE crear el
  pedido en **Pendiente** (RN-0.3). El nombre del pedido es el de la cuenta.
- **CA-6b:** SI el teléfono no tiene entre 7 y 20 dígitos (se permiten espacios, guiones, paréntesis y un "+" al
  inicio), o la dirección está vacía o pasa de 300 caracteres, o la nota pasa de 300, ENTONCES EL SISTEMA NO DEBE crear
  el pedido y DEBE mostrar el motivo junto al campo.
- **CA-7:** SI entre la propuesta y la confirmación cambió un precio o un producto dejó de estar disponible, ENTONCES
  EL SISTEMA NO DEBE crear el pedido y DEBE actualizar la tarjeta con los precios vigentes (sin los productos que ya no
  están), explicar qué cambió ("El precio de Vela de lavanda cambió de Q45,00 a Q48,00") y pedir que confirme otra
  vez. SI no queda ningún producto, ENTONCES la propuesta queda sin efecto. Nunca se crea un pedido con precios
  distintos de los que vio el consumidor.
- **CA-8:** Una propuesta se confirma **una sola vez**: tocar dos veces, o desde dos teléfonos, crea un solo pedido.
- **CA-9:** Una propuesta sin confirmar **vence a las 24 horas**; vencida, la tarjeta lo indica ("Esta propuesta
  venció; pídele al agente una nueva") y ya no se puede confirmar.
- **CA-10:** CUANDO el consumidor toca "Descartar", la propuesta queda descartada y no se crea nada.
- **CA-11:** Después de confirmar, la tarjeta DEBE mostrar "Pedido confirmado" con su número, y el agente DEBE
  poder mencionarlo en la conversación (por ejemplo, si el consumidor pregunta).
- **CA-12:** El agente NO DEBE poder crear ni confirmar un pedido: solo proponer (RN-0.3, constitución §6). Ninguna
  herramienta del agente crea pedidos.

### Mis pedidos
- **CA-13:** La barra inferior del consumidor DEBE tener la pestaña **"Pedidos"** (Explorar, Conversaciones, Pedidos,
  Favoritos), con los pedidos del consumidor del más reciente al más antiguo: número, agente y negocio, fecha, total y
  **estado**. Se cargan de a 20 al desplazarse.
- **CA-14:** CUANDO el consumidor abre un pedido, EL SISTEMA DEBE mostrar su **detalle**: productos, cantidades,
  precios y total tal como se confirmaron, los datos de entrega, la fecha y el estado.
- **CA-15:** SI el consumidor no tiene pedidos, ENTONCES "Mis pedidos" DEBE decir "Todavía no tienes pedidos" y
  explicar que se hacen desde el chat con un agente que toma pedidos.
- **CA-16:** El consumidor NO DEBE poder cancelar un pedido (RN-0.9); el detalle explica que para cambios debe escribir
  al contacto del negocio (el contacto de respaldo del agente, si existe).

### Estado desde el chat
- **CA-17:** CUANDO el consumidor pregunta en el chat por sus pedidos, el agente DEBE poder consultar el **estado** de
  los pedidos de ese consumidor **con ese agente** y responder.
- **CA-18:** El agente NUNCA DEBE ver pedidos de otros consumidores ni de otros agentes (RNF-3).

### Disponibilidad
- **CA-19:** Un agente **Informativo** no toma pedidos: no propone y su ficha no muestra "Toma pedidos" (005).
- **CA-20:** SI el agente se despublica o pasa a Informativo, ENTONCES sus propuestas pendientes ya no se pueden
  confirmar; los pedidos ya creados no cambian (004, caso borde) y siguen en "Mis pedidos".
- **CA-21:** La conversación de prueba del admin (006) PUEDE mostrar propuestas para que el admin vea cómo se ven,
  pero confirmarlas NO DEBE crear pedidos: muestra "En la conversación de prueba no se crean pedidos".

### Privacidad
- **CA-22:** Un consumidor solo ve sus pedidos. Los datos de entrega solo los ven el consumidor y, en la 009, el admin
  dueño del agente.

## 5. Reglas de negocio
- **RN-8.1:** Estados: `Pendiente → Confirmado → Enviado → Entregado` (000, §6). En esta spec todo pedido nace
  Pendiente; avanzar el estado es de la 009.
- **RN-8.2:** El pedido guarda una **copia** de lo confirmado (nombres, precios, cantidades, moneda, total). Cambios
  posteriores del catálogo no lo modifican.
- **RN-8.3:** Total = suma de cantidad × precio unitario, con 2 decimales, en la moneda del agente.
- **RN-8.4:** Sin pagos en línea (RN-0.5): el pedido queda registrado y el negocio coordina el pago y la entrega.
- **RN-8.5:** "Mis pedidos" muestra solo pedidos de agentes de Ventas (RN-0.11).
- **RN-8.6:** Límite de **10 pedidos Pendientes** por consumidor y agente, para evitar abusos; al llegar, el sistema
  no deja confirmar y explica que espere a que el negocio los atienda.
- **RN-8.7:** Cada pedido tiene un **número** corto y legible, único (por ejemplo, `P-000123`).

## 6. Casos borde y errores
- El consumidor confirma sin conexión → el pedido no se crea y la tarjeta lo dice; puede volver a intentar.
- La conversación se reinicia (006, CA-20) → las propuestas sin confirmar se borran; los pedidos creados siguen en
  "Mis pedidos".
- El agente se elimina → sus pedidos siguen en "Mis pedidos" con el nombre del agente y del negocio guardados.
- El consumidor pide un producto con dos precios sin resolver (011) → el agente no propone ese producto y deriva al
  contacto.
- El modelo intenta proponer con un precio distinto al del catálogo → el sistema lo ignora y usa el vigente (CA-3).
- La documentación intenta que el agente "confirme el pedido" → no puede: no existe esa herramienta (CA-12).

## 7. Fuera de alcance
- Que el admin vea y gestione los pedidos → **spec 009**.
- Pagos en línea, inventario o stock (000, §9).
- Cancelar o editar un pedido ya creado (RN-0.9).
- Notificaciones push (000, §9).
- Costo de envío, impuestos o descuentos.

## 8. Decisiones de la revisión
Todas las propuestas se aceptaron y ya están incorporadas en la spec:
- **P1 — Datos de entrega:** **teléfono y dirección** obligatorios y una **nota** opcional; la app recuerda los del
  último pedido → CA-6, CA-6b.
- **P2 — Cambios antes de confirmar:** **no se crea**; la tarjeta se actualiza con lo vigente y se vuelve a confirmar
  → CA-7.
- **P3 — Vencimiento:** **24 horas**, o antes si se reemplaza → CA-5, CA-9.
- **P4 — "Mis pedidos":** **pestaña nueva** en la barra del consumidor → CA-13.

## 9. Historial
| Fecha | Cambio |
|---|---|
| 2026-12-08 | Creación |
| 2026-12-08 | Preguntas P1 a P4 resueltas e incorporadas (CA-6b nuevo). Spec aprobada. |
| 2026-12-08 | Implementación completa (T1–T10). Los 23 CA validados con pruebas automáticas e integración en simulador; la evaluación con Claude real (T11) queda lista para correr. |
| 2026-12-08 | Evaluación con Claude real (T11): los 4 casos de pedidos pasan (9/9). |
| 2026-12-08 | La 009 suma el estado **Cancelado** (con el motivo, que el consumidor ve en "Mis pedidos") y el historial de estados en el detalle (009, CA-7, CA-13b). |
