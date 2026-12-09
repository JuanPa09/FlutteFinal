# Tareas 009 — Pedidos (admin)

- **Plan:** [plan.md](./plan.md) (debe estar `Aprobado`)

> Reglas: cada tarea es pequeña, deja el proyecto compilando y con sus pruebas en verde, y referencia los CA que
> cubre. Un commit por tarea. Todo se prueba con los modelos falsos; la evaluación con Claude real (T12) tiene costo y
> se corre solo con aprobación.

## Backend (`apps/backend`)
- [x] **T1** — Prisma: `CANCELLED`, `ownerId`, fechas de cada estado y `cancelReason`, más la migración con el
  relleno; `confirm` guarda `ownerId` · CA-14, CA-15, RN-9.3
- [x] **T2** — Reglas puras de transición e historial + tests · CA-7, CA-8, CA-10, CA-13, RN-9.1, RN-9.2
- [x] **T3** — `business/orders`: lista con filtros, conteo de Pendientes y detalle + e2e · CA-1 a CA-5, CA-7, CA-15
- [x] **T4** — `business/orders`: avanzar y cancelar, condicionados al estado + e2e (concurrencia con mutación) ·
  CA-8 a CA-10, CA-12, CA-13, CA-13c, RN-9.6
- [x] **T5** — Consumidor y agente: historial y motivo en la vista de la 008; `get_order_status` con el motivo; regla
  8 del prompt; `undeliveredOrders` en el agente; el pedido de un agente eliminado sigue visible + e2e · CA-7, CA-11,
  CA-13b, CA-14
- [x] **T6** — P4: los MCP detectados dicen "No se conecta en esta versión" y se quita su aviso al publicar (backend
  y app) + tests · 003 CA-14, 004 CA-15

## App (`apps/mobile`)
- [x] **T7** — Dominio y datos: `cancelled`, historial, filtros, `BusinessOrdersRepository`, casos de uso,
  `OrderStatusChanged` y validación del motivo + tests · CA-1, CA-2, CA-8, CA-10, CA-13
- [x] **T8** — `AdminShell` con "Agentes" y "Pedidos" e insignia; lista con filtros, paginación y vacío; rutas +
  widget tests · CA-1 a CA-4
- [x] **T9** — Detalle del admin: datos, llamar y copiar, historial, acción con confirmación, hoja de cancelación y
  manejo del 409 + widget tests · CA-5 a CA-10, CA-13, CA-13c
- [ ] **T10** — Consumidor (Cancelado, motivo, historial) y agente ("Ver pedidos", aviso al eliminar) + widget tests ·
  CA-2, CA-7, CA-11, CA-13b, CA-14

## Validación
- [ ] **T11** — Integración en simulador (el admin confirma, envía y cancela), `validation.md`, README y estado de la
  spec · todos
- [ ] **T12** — Evaluación con Claude real: caso `estado-cancelado`, con un motivo que intenta dar órdenes (~USD 0,02
  ese caso solo; ~USD 0,30 la corrida completa), con tu aprobación · CA-13b
