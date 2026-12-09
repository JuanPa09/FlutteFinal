# ADR-0010 — Propuestas de pedido guardadas y revalidación al confirmar

- **Estado:** Aceptado
- **Fecha:** 2026-12-08
- **Spec:** [008 — Pedidos (consumidor)](../../specs/008-pedidos-consumidor/spec.md) · aplica el
  [ADR-0002](0002-runtime-agente-y-mcp.md) §3

## Contexto
El agente de Ventas arma pedidos durante la conversación, pero solo el consumidor puede crearlos, con una
confirmación explícita en la app (constitución §6, RN-0.3). Entre la propuesta y la confirmación pueden pasar horas,
y el admin puede corregir precios o retirar productos (spec 011). Además, tocar dos veces "Confirmar" o hacerlo desde
dos teléfonos no debe crear dos pedidos.

## Decisión
1. **`propose_order` guarda una propuesta** (`order_proposals`), ligada a la conversación y a la respuesta del agente.
   Los precios y el total los calcula el servidor con el catálogo vigente. La propuesta vence a las 24 horas, y una
   nueva reemplaza a la abierta.
2. **El pedido lo crea `POST /orders`**, que solo puede llamar el consumidor desde la app, con el id de la propuesta.
   Dentro de una transacción, bloquea la propuesta (`FOR UPDATE`) y luego:
   - si ya está confirmada, devuelve el mismo pedido (idempotente);
   - vuelve a calcular los precios: si algo cambió, **no** crea el pedido; actualiza la propuesta y la devuelve con un
     409, para que el consumidor confirme lo que ve;
   - si todo coincide, crea el pedido con una **copia** de lo confirmado.
3. **El modelo no tiene ninguna herramienta que cree pedidos.** Las herramientas de pedidos solo existen en el contexto
   de una conversación del consumidor; los clientes MCP externos no las ven.

## Alternativas consideradas
- **La propuesta solo en el mensaje del agente:** no habría forma confiable de saber qué vio el consumidor, ni de
  confirmar una sola vez.
- **Respetar el precio de la propuesta aunque haya cambiado:** se cobraría un precio que el negocio ya corrigió.
- **Que el agente cree el pedido con una herramienta y una "confirmación" en el chat:** viola la regla de confirmación
  explícita en la UI.

## Consecuencias
- (+) Un pedido nunca tiene precios distintos de los que vio el consumidor.
- (+) Las propuestas abiertas permiten mostrar la tarjeta al reanudar y al abrir la conversación.
- (−) Hay una tabla más y estados que mantener; las propuestas se borran con la conversación.
