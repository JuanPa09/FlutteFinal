# Tareas 012 — Protección contra respuestas inválidas del modelo

- **Plan:** [plan.md](./plan.md) (debe estar `Aprobado`)

> Reglas: cada tarea es pequeña, deja el proyecto compilando y con sus pruebas en verde, y referencia los CA que
> cubre. Un commit por tarea. Todo se prueba con el modelo falso; no hay evaluación con Claude real (plan §8).

## Backend (`apps/backend`)
- [ ] **T1** — `control-marks.ts`: `ControlMarkFilter` y `stripControlMarks` + unitarias (incluye todos los cortes
  posibles de fragmentos) · CA-1, CA-2, RN-12.1
- [ ] **T2** — `ReplyHub`: filtro por intento, un reintento si queda vacío y sin propuesta, `AI_INVALID_REPLY`, uso
  sumado y registro + unitarias · CA-3 a CA-8, RN-12.2
- [ ] **T3** — Modelo falso (`[marca]`, `[basura]`) y e2e del chat y de la conversación de prueba · CA-1 a CA-5, CA-9

## Validación
- [ ] **T4** — Corrida completa (backend y app), `validation.md`, README y estado de la spec · todos
