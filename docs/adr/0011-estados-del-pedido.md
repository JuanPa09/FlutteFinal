# ADR-0011 — Estados del pedido: transiciones condicionadas y dueño guardado en el pedido

- **Estado:** Aceptado
- **Fecha:** 2026-12-08
- **Spec:** [009 — Pedidos (admin)](../../specs/009-pedidos-admin/spec.md)

## Contexto
La spec 009 permite que el admin avance un pedido (`Pendiente → Confirmado → Enviado → Entregado`) o lo cancele desde
Pendiente o Confirmado. Hay tres problemas que resolver:

1. **Concurrencia y repeticiones (CA-10, CA-13c):** el admin puede tener la app abierta en dos teléfonos, o tocar dos
   veces. Un pedido no puede saltarse un estado ni cancelarse después de enviado.
2. **Historial (CA-7):** el admin y el consumidor ven cuándo pasó el pedido a cada estado.
3. **Propiedad (CA-14, CA-15):** hoy el pedido se relaciona con el admin solo a través del agente, y al eliminar el
   agente `agentId` queda en `NULL` (008, RN-8.2). El admin perdería sus pedidos.

## Decisión
1. **Transición condicionada al estado esperado.** La app envía el estado que ve (`from`). El servidor cambia el
   pedido con una sola sentencia `UPDATE … WHERE id = ? AND owner_id = ? AND status = from`:
   - Si cambia una fila, avanza.
   - Si no cambia ninguna y el pedido ya está en el estado al que se quería llegar, responde el pedido tal cual
     (repetir la acción no avanza dos veces).
   - En cualquier otro caso responde **409 `ORDER_STATUS_CHANGED`** con el pedido actual.

   No hace falta bloquear filas: la condición del `UPDATE` es atómica en Postgres.
2. **Fechas de cada estado como columnas** (`confirmedAt`, `shippedAt`, `deliveredAt`, `cancelledAt`) y
   `cancelReason`. Como cada estado se alcanza a lo sumo una vez y el orden es fijo, no hace falta una tabla de
   eventos. El historial se arma con `createdAt` (Pendiente) y esas columnas.
3. **`ownerId` en el pedido:** el admin dueño del agente se copia al crear el pedido, como ya se copian los nombres
   (RN-8.2). Todas las consultas del admin filtran por `ownerId`, no por el agente. La migración lo completa con el
   dueño del agente en los pedidos existentes.

## Alternativas descartadas
- **Tabla de eventos de estado:** más flexible (quién, cuándo, varias veces), pero el flujo es lineal y hay un solo
  admin por negocio (000, §9). Se puede agregar si en el futuro hay varios administradores.
- **Bloqueo con `SELECT … FOR UPDATE`** (como al confirmar, ADR-0010): innecesario, porque aquí no hay que revalidar
  nada fuera de la fila.
- **Buscar los pedidos del admin por sus agentes:** pierde los pedidos de agentes eliminados.

## Consecuencias
- `OrderStatus` suma `CANCELLED`. La app del consumidor (008) aprende el estado nuevo, el motivo y el historial.
- La herramienta `get_order_status` informa el motivo de cancelación. Es texto que escribió el admin y viaja como dato
  dentro del resultado de la herramienta, nunca como instrucción (constitución §6).
