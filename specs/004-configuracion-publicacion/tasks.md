# Tareas 004 — Configuración y publicación

- **Plan:** [plan.md](./plan.md) (Aprobado)

> Reglas: cada tarea es pequeña, deja el proyecto compilando y referencia los CA que cubre. Al terminarla se marca `[x]`
> y se hace un commit `feat|test|chore(agents|mobile): … [spec-004]`. Esta spec no llama al LLM: no hay evaluación con costo.

## Backend (`apps/backend`)
- [x] **T1** — Prisma: `AgentTone`, campos de comportamiento, imagen y `publishedAt` + migración; `MAX_AVATAR_MB` validada · —
- [ ] **T2** — `publication.rules` (requisitos, avisos, "Necesita atención", bienvenida predeterminada); detalle y lista ampliados (`config`, `publication`, `avatarVersion`, `attention`) + tests · CA-2, CA-13, CA-15, CA-19, RN-4.4, RN-4.8
- [ ] **T3** — `PUT /agents/:id/config` con `UpdateAgentConfigDto` (límites, recortes, vacío → null, preguntas repetidas) + e2e · CA-1, CA-3 a CA-7, CA-21
- [ ] **T4** — Imagen: `AvatarProcessor` con `sharp` (firma, píxeles, EXIF, 512×512 WebP) y `PUT/GET/DELETE /agents/:id/avatar` + tests y e2e · CA-8 a CA-10, CA-21
- [ ] **T5** — Publicar y despublicar con la fila bloqueada; eliminar Publicado atómico; bloqueo de la última fuente READY + e2e · CA-13, CA-14, CA-16 a CA-18, CA-20, CA-21
- [ ] **T6** — Worker: conservar la instantánea de un Publicado; despublicar limpia si no quedan fuentes READY + e2e paso a paso · CA-19, RN-4.8

## App (`apps/mobile`)
- [ ] **T7** — Dominio y datos: `AgentConfig`, `AgentTone`, `Publication`, requisitos y atención; operaciones nuevas del repositorio y casos de uso (`SaveAgentConfig` valida) + tests · —
- [ ] **T8** — Widgets compartidos en `lib/core/widgets/agent/`: `AgentAvatar` (iniciales, color, imagen con `agentAvatarProvider`), `AgentPublicCard`, `ChatWelcomeView` + tests · CA-10, CA-11
- [ ] **T9** — Pantalla Comportamiento: formulario, tonos con ejemplo, aviso de instrucciones, preguntas (agregar, editar, quitar, reordenar), errores por campo, salir sin guardar + tests · CA-1 a CA-7
- [ ] **T10** — Imagen: `ImagePickerService` (`image_picker` + `image_cropper`), configuración nativa iOS/Android, hoja "Cambiar/Quitar imagen" en el detalle + tests · CA-8 a CA-10
- [ ] **T11** — Pantalla Vista previa y su ruta + tests · CA-11, CA-12
- [ ] **T12** — Tarjeta Publicación en el detalle (requisitos con accesos directos, avisos, publicar/despublicar con confirmación, "Necesita atención"); eliminar Publicado y última fuente; imagen y atención en "Mis agentes" + tests · CA-13 a CA-20

## Validación
- [ ] **T13** — Integración en simulador, README, `validation.md`, todas las suites · todos
