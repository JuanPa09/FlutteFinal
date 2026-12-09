# Spec 009 — Pedidos (admin)

- **Estado:** Borrador
- **Depende de:** 000 (Aprobada), 002 (Implementada), 008 (Implementada)
- **Última actualización:** 2026-12-08

> Esta spec describe QUÉ y POR QUÉ. No menciona tecnologías, librerías ni endpoints. Eso va en `plan.md`.

## 1. Contexto y objetivo
Con la 008, el consumidor confirma pedidos desde el chat, pero el negocio **todavía no los ve**: quedan en Pendiente y
nadie los atiende. Esta feature cierra el ciclo del pedido (000, §6):

1. El admin ve los pedidos de **sus** agentes, con los datos de entrega para coordinar el pago y el envío (RN-0.5).
2. Avanza cada pedido por sus estados, `Pendiente → Confirmado → Enviado → Entregado`, siempre al siguiente (RN-0.4).
3. El consumidor ve el estado nuevo en "Mis pedidos" y el agente lo informa cuando le preguntan (008, CA-17).

Con la 010 fuera del MVP (000, §9), esta es la última feature del MVP.

## 2. Actores
- **Admin:** revisa los pedidos que llegan, coordina con el consumidor y avanza el estado.
- **Consumidor:** ve el avance de sus pedidos; no hace nada nuevo en esta feature.
- **Sistema:** garantiza que cada admin vea solo lo suyo y que los estados avancen en orden.

## 3. Historias de usuario
- **HU-1:** Como admin, quiero enterarme de los pedidos nuevos sin tener que entrar agente por agente.
- **HU-2:** Como admin, quiero ver el detalle de un pedido con los datos de entrega para coordinar el pago y el envío.
- **HU-3:** Como admin, quiero avanzar el estado de un pedido para que el consumidor sepa cómo va.
- **HU-4:** Como admin, quiero filtrar los pedidos por estado y por agente para concentrarme en lo pendiente.
- **HU-5:** Como consumidor, quiero ver el estado actualizado de mi pedido.

## 4. Criterios de aceptación (formato EARS)

### Ver pedidos
- **CA-1:** EL SISTEMA DEBE mostrarle al admin los pedidos de **todos sus agentes**, del más reciente al más antiguo,
  de a 20 (carga más al llegar al final). Cada fila: número, agente, nombre del consumidor, fecha, total y estado.
  [NECESITA ACLARACIÓN P1: dónde]
- **CA-2:** El admin DEBE poder filtrar por **estado** (Todos, Pendiente, Confirmado, Enviado, Entregado) y por
  **agente**. Desde el detalle de un agente de Ventas DEBE poder abrir sus pedidos ya filtrados.
- **CA-3:** EL SISTEMA DEBE mostrar cuántos pedidos **Pendientes** tiene el admin, en el acceso a Pedidos, para saber
  qué atender sin abrir la lista.
- **CA-4:** SI el admin no tiene pedidos (o ninguno cumple el filtro), ENTONCES DEBE ver un mensaje que lo explique:
  los pedidos llegan desde el chat de sus agentes de Ventas publicados.
- **CA-5:** CUANDO el admin abre un pedido, EL SISTEMA DEBE mostrar: número, fecha, agente, estado, los productos
  (cantidad, precio unitario, subtotal), el total, y los datos de entrega: nombre del consumidor, teléfono, dirección
  y nota. Todo tal como se confirmó (RN-8.2).
- **CA-6:** Desde el detalle, el admin DEBE poder **llamar** al teléfono del consumidor y **copiarlo**, y copiar la
  dirección.
- **CA-7:** El detalle DEBE mostrar el **historial de estados**: cuándo pasó a cada uno. El consumidor DEBE ver lo
  mismo en el detalle de "Mis pedidos".

### Avanzar el estado
- **CA-8:** EL SISTEMA DEBE ofrecer en el detalle **una sola acción**, la del siguiente estado: "Confirmar pedido"
  (Pendiente → Confirmado), "Marcar como enviado" (Confirmado → Enviado) y "Marcar como entregado" (Enviado →
  Entregado). Un pedido Entregado no tiene acciones (RN-0.4).
- **CA-9:** CUANDO el admin elige avanzar, EL SISTEMA DEBE pedir confirmación ("¿Marcar P-000123 como Enviado? El
  consumidor lo verá.") y, al aceptar, guardar el estado nuevo con la fecha. No hay vuelta atrás.
  [NECESITA ACLARACIÓN P3]
- **CA-10:** SI el pedido ya cambió de estado desde que el admin lo abrió (por ejemplo, desde otro teléfono), ENTONCES
  EL SISTEMA NO DEBE saltarse un estado: DEBE mostrar el estado actual y explicarlo. Repetir la misma acción no avanza
  dos veces.
- **CA-11:** CUANDO un pedido cambia de estado, el consumidor DEBE verlo en "Mis pedidos" (al abrir o actualizar la
  lista) y el agente DEBE informarlo si le preguntan (008, CA-17).
- **CA-12:** Un pedido se puede seguir avanzando aunque su agente esté despublicado o haya pasado a Informativo.

### Cancelar
- **CA-13:** [NECESITA ACLARACIÓN P2] *Propuesta:* el admin PUEDE **cancelar** un pedido Pendiente o Confirmado,
  escribiendo un **motivo** obligatorio (hasta 300 caracteres) y confirmando. El pedido pasa a **Cancelado**, un estado
  final: no se avanza ni se reactiva. El consumidor ve "Cancelado" y el motivo en "Mis pedidos" y el agente lo informa.
  Un pedido Enviado ya no se cancela.

### Agentes eliminados
- **CA-14:** SI el admin elimina un agente con pedidos, ENTONCES sus pedidos DEBEN seguir visibles para el admin (con
  el nombre del agente guardado) y se pueden seguir avanzando. Al eliminar, el diálogo DEBE avisar cuántos pedidos sin
  entregar tiene ("Tiene 3 pedidos sin entregar; seguirán en Pedidos").

### Privacidad
- **CA-15:** Un admin DEBE ver y avanzar **solo** los pedidos de sus agentes (RNF-3). El pedido de otro admin se
  trata como inexistente. Un consumidor no puede usar estas funciones.

## 5. Reglas de negocio
- **RN-9.1:** Solo se avanza al **estado siguiente** (RN-0.4). No se salta ni se retrocede.
- **RN-9.2:** **Entregado** es final (y Cancelado, si se acepta P2).
- **RN-9.3:** Cada cambio de estado guarda la **fecha**. No hace falta guardar quién lo hizo: hay un solo admin por
  negocio (000, §9).
- **RN-9.4:** El admin **no edita** productos, precios, total ni datos de entrega (RN-8.2). Si algo está mal, lo
  coordina con el consumidor por teléfono.
- **RN-9.5:** Sin notificaciones push (000, §9): el consumidor ve el cambio al abrir sus pedidos y el admin ve los
  pedidos nuevos al abrir o actualizar la lista.
- **RN-9.6:** El límite de 10 pedidos Pendientes por consumidor y agente (RN-8.6) se libera en cuanto el admin los
  confirma (o los cancela, si se acepta P2).

## 6. Casos borde y errores
- Dos teléfonos del admin avanzan el mismo pedido a la vez → avanza una sola vez; el otro ve el estado actual (CA-10).
- Sin conexión al avanzar → el estado no cambia, la app lo dice y se puede reintentar.
- El agente se elimina → sus pedidos siguen en la lista con el nombre guardado; el filtro por agente solo lista los
  agentes que existen y sus pedidos se ven en "Todos" (CA-14).
- El consumidor pregunta al agente justo después del cambio → el agente informa el estado nuevo.
- Pedidos de prueba del admin (008, CA-21) → no existen: la prueba no crea pedidos.

## 7. Fuera de alcance
- Notificaciones push o por correo (000, §9).
- Editar un pedido ya confirmado (RN-9.4) o que el consumidor lo cancele (RN-0.9).
- Pagos, inventario, facturación (000, §9).
- Exportar pedidos, reportes o estadísticas de ventas.
- Mensajería entre el admin y el consumidor dentro de la app (se coordina por teléfono).
- Conectar MCP externos (010, fuera del MVP).

## 8. Preguntas abiertas
- [NECESITA ACLARACIÓN] **P1 — Dónde ve los pedidos el admin.** *Propuesta:* una **barra inferior** para el admin con
  "Agentes" y "Pedidos" (con la cantidad de Pendientes), y en el detalle de cada agente de Ventas, "Ver pedidos" ya
  filtrado.
- [NECESITA ACLARACIÓN] **P2 — Cancelar.** Hoy el admin solo puede avanzar (RN-0.4). Si el negocio no puede cumplir un
  pedido (se le acabó el producto, el consumidor no contesta), queda Pendiente para siempre y además ocupa el límite de
  10 del consumidor. *Propuesta:* el admin cancela un pedido Pendiente o Confirmado con un motivo (CA-13). Requiere
  enmendar la 000 (§6 y RN-0.4).
- [NECESITA ACLARACIÓN] **P3 — Un error al avanzar.** *Propuesta:* confirmar antes de avanzar y **sin vuelta atrás**
  (CA-9). La alternativa es permitir retroceder un paso.
- [NECESITA ACLARACIÓN] **P4 — MCP detectados sin la 010.** La 003 muestra los servidores MCP como "Pendiente de
  aprobación" y la publicación (004) avisa que se publica sin conectarlos, pero esa aprobación ya no llega en el MVP.
  *Propuesta:* mostrarlos como **"No se conecta en esta versión"** y quitar el aviso al publicar. Es un cambio chico de
  la 003 y la 004, que va en su propio commit.

## 9. Historial
| Fecha | Cambio |
|---|---|
| 2026-12-08 | Creación |
