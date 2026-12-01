# Plan 004 — Configuración y publicación

- **Spec:** [spec.md](./spec.md) (Aprobada)
- **Estado:** Aprobado (2026-12-01)
- **ADRs:** [0007](../../docs/adr/0007-imagenes-de-agentes.md) (imágenes de agentes)

## 1. Resumen técnico
La configuración vive en la propia fila del agente: campos nuevos en `agents` y un enum de tono. El backend agrega cuatro
grupos de endpoints, todos dentro del módulo `agents`:
- guardar la configuración;
- subir, servir y quitar la imagen;
- publicar;
- despublicar.

Los **requisitos para publicar** (RN-4.4) y el estado **"Necesita atención"** (RN-4.8) se calculan con funciones puras a
partir de datos que ya existen: fuentes, análisis, tipo y moneda. No se guardan, así nunca quedan desactualizados. Se
devuelven en el detalle y en la lista. El servidor vuelve a verificarlos al publicar, con la fila del agente bloqueada.

La imagen se re-codifica en el servidor con `sharp` (ADR-0007). La app recorta y reduce la foto antes de subirla.

En la app hay dos pantallas nuevas, **Comportamiento** y **Vista previa**, y una tarjeta **Publicación** en el detalle.
Los widgets de identidad (imagen o iniciales, tarjeta del catálogo y pantalla de inicio del chat) quedan en `lib/core`,
porque los reutilizarán las specs 005 y 006.

El único cambio de comportamiento en el worker de la spec 003: no borra la instantánea de un agente Publicado (RN-4.8).

## 2. Verificación contra la constitución
- [x] Feature por capas en Flutter: dominio sin Flutter ni red, y los widgets sin lógica de negocio. Los requisitos los
      calcula el servidor; la app solo los muestra (§4)
- [x] DTOs con `class-validator` y `@Roles('ADMIN')`; todo pasa por `assertOwned` → 404 si el agente es ajeno (§5, CA-21)
- [x] Las instrucciones del admin **no** se usan todavía con el LLM. La spec 006 las pondrá por debajo de las reglas de la
      plataforma y por encima de la documentación no confiable (RN-4.3, §6)
- [x] Ningún secreto en la app; la imagen se sirve solo a quien está autorizado
- [x] Nueva dependencia nativa (`sharp`) registrada en el ADR-0007

## 3. Modelo de datos (Prisma)

```prisma
enum AgentTone { PROFESSIONAL FRIENDLY CONCISE }   // Profesional, Cercano, Breve y directo (CA-3)

model Agent {
  // … campos de las specs 002 y 003 …

  // --- Spec 004: comportamiento (RN-4.2) ---
  /// null = se usa el predeterminado, que se calcula con el nombre (CA-2)
  welcomeMessage     String?
  tone               AgentTone @default(PROFESSIONAL)
  /// Nunca se envía a los consumidores (CA-21)
  extraInstructions  String?
  /// Hasta 4, en el orden que eligió el admin
  suggestedQuestions String[]  @default([])
  fallbackContact    String?

  // --- Spec 004: imagen (ADR-0007) ---
  /// Clave en FileStorage: agents/{id}/avatar-{avatarVersion}.webp
  avatarKey          String?
  /// Primeros 16 caracteres hex del sha256 del WebP: ETag y clave de caché de la app
  avatarVersion      String?

  // --- Spec 004: publicación ---
  /// Fecha de la última publicación (CA-16); se conserva al despublicar
  publishedAt        DateTime?
}
```

- La migración se genera con `prisma migrate diff` y se aplica con `migrate deploy`, como en la 003.
- Todos los campos nuevos tienen un valor por defecto o aceptan null, así los agentes existentes no necesitan migrar datos.

## 4. Reglas en el servidor (funciones puras, `src/agents/publication.rules.ts`)

```ts
type RequirementKey = 'DESCRIPTION' | 'KNOWLEDGE' | 'IDLE' | 'CURRENCY';
type RequirementReason =
  | 'DESCRIPTION_MISSING'
  | 'NO_READY_SOURCES' | 'ANALYSIS_FAILED' | 'ANALYSIS_MISSING'
  | 'PROCESSING'
  | 'CURRENCY_MISSING';
type AttentionReason = 'ANALYSIS_FAILED' | 'NO_READY_SOURCES' | 'CURRENCY_MISSING';

interface PublicationView {
  canPublish: boolean;
  requirements: { key: RequirementKey; met: boolean; reason: RequirementReason | null }[];
  warnings: { failedSources: number; pendingMcpServers: number };   // CA-15
  publishedAt: Date | null;
  attention: AttentionReason[];                                     // solo si está PUBLISHED
}
```

| Requisito (RN-4.4) | Se cumple si… | Si no, el motivo es… |
|---|---|---|
| `DESCRIPTION` | la descripción no está vacía | `DESCRIPTION_MISSING` |
| `KNOWLEDGE` | hay ≥ 1 fuente READY, hay una instantánea vigente y el análisis no está FAILED | `NO_READY_SOURCES` · `ANALYSIS_FAILED` · `ANALYSIS_MISSING` |
| `IDLE` | no hay fuentes PENDING/PROCESSING ni análisis PENDING/RUNNING | `PROCESSING` |
| `CURRENCY` | solo se lista si el tipo efectivo es Ventas; se cumple si hay moneda | `CURRENCY_MISSING` |

**Necesita atención** (RN-4.8): solo para agentes `PUBLISHED`, y nunca mientras haya procesamiento en curso, para no
mostrar avisos falsos durante "Volver a procesar todo":
- `ANALYSIS_FAILED`: el último análisis terminó en FAILED;
- `NO_READY_SOURCES`: no queda ninguna fuente READY;
- `CURRENCY_MISSING`: el tipo efectivo es Ventas y no hay moneda.

**Bienvenida predeterminada** (CA-2): `defaultWelcomeMessage(name) = "¡Hola! Soy ${name}. ¿En qué te puedo ayudar?"`.
El servidor la devuelve aparte de la escrita por el admin, así la 006 usa la misma fuente.

## 5. API (todas con `@Roles('ADMIN')` y `assertOwned` → 404 si el agente es ajeno, CA-21)

| Método | Ruta | Descripción | CA |
|---|---|---|---|
| `PUT` | `/agents/:id/config` | Reemplaza toda la configuración (cuerpo abajo) → `AgentDetail` | CA-1 a CA-7 |
| `PUT` | `/agents/:id/avatar` | `multipart/form-data`, campo `image` → `{ avatarVersion }` | CA-8, CA-9 |
| `GET` | `/agents/:id/avatar` | `image/webp`, con `ETag` y `Cache-Control: private, max-age=86400`; 404 si no hay imagen | CA-8, CA-10 |
| `DELETE` | `/agents/:id/avatar` | Vuelve a las iniciales → 204 (idempotente) | CA-10 |
| `POST` | `/agents/:id/publish` | → `AgentDetail`. 409 `AGENT_NOT_PUBLISHABLE` con `details.requirements` si falta algo. Si ya está publicado, no cambia nada | CA-13, CA-14, CA-16 |
| `POST` | `/agents/:id/unpublish` | → `AgentDetail`. Si ya está en Borrador, no cambia nada | CA-17 |

**Cambios en endpoints existentes:**
- `GET /agents` (lista): cada agente suma `avatarVersion` y `attention`.
- `GET /agents/:id` (detalle): suma `config` (con `defaultWelcomeMessage`), `avatarVersion` y `publication` (§4).
- `DELETE /agents/:id`: ya devuelve 409 `AGENT_PUBLISHED` (spec 002). Ahora la condición se verifica de forma atómica
  (`deleteMany where status = DRAFT`).
- `DELETE /agents/:id/sources/:sourceId`: devuelve 409 `LAST_READY_SOURCE` ("Despublica el agente para quitar su última
  fuente") si el agente está Publicado y es su última fuente READY (CA-20).

**Cuerpo de `PUT /config`** (`UpdateAgentConfigDto`; los textos se recortan y un texto vacío se guarda como `null`):

```json
{
  "welcomeMessage": "string ≤ 300 | null",
  "tone": "PROFESSIONAL | FRIENDLY | CONCISE",
  "extraInstructions": "string ≤ 1000 | null",
  "suggestedQuestions": ["≤ 4 elementos, cada uno de 1 a 100 caracteres"],
  "fallbackContact": "string ≤ 200 | null"
}
```

Las preguntas repetidas (sin distinguir mayúsculas) se rechazan con `VALIDATION_ERROR` y
`details.fields.suggestedQuestions` (CA-5). Los errores por campo siguen el formato de la 002 (CA-6).

### 5.1 Concurrencia
- **Publicar:** en una transacción, `SELECT … FOR UPDATE` sobre la fila del agente. Con la fila bloqueada se leen las
  fuentes y el análisis, se evalúan los requisitos y se actualiza `status`/`publishedAt`.
- **Quitar una fuente:** misma transacción con la fila bloqueada. Así dos borrados simultáneos no pueden dejar sin fuentes
  READY a un agente Publicado, y un borrado no se cruza con una publicación.
- **Worker:** el reclamo de fuentes y análisis del ADR-0006 no cambia. `clearSnapshot` pasa a ser condicional (§6).

### 5.2 Imagen (ADR-0007, `src/agents/avatar/avatar.processor.ts`)
1. `multer` en memoria con `limits.fileSize = 5 MB`. Si se supera → 413 `IMAGE_TOO_LARGE`.
2. Firma del archivo: JPEG `FF D8 FF`, PNG `89 50 4E 47`, WebP `RIFF????WEBP`. Si no coincide → 415 `UNSUPPORTED_IMAGE_TYPE`.
3. `sharp(bytes, { limitInputPixels: 40_000_000 }).rotate().resize(512, 512, { fit: 'cover' }).webp({ quality: 85 })`.
   Si falla la decodificación → 422 `IMAGE_UNREADABLE`.
4. Se guarda en `agents/{id}/avatar-{versión}.webp`, se actualizan `avatarKey` y `avatarVersion` y se borra la imagen anterior.
   La versión va en la clave para que dos subidas simultáneas no dejen el archivo y la versión desalineados (ajuste de la T4).
5. El límite de 5 MB lo aplica el servicio; multer corta en el límite general de 20 MB y `AvatarUploadLimitFilter` traduce
   su 413 al mismo `IMAGE_TOO_LARGE`.

### 5.3 Variables de entorno nuevas
| Variable | Por defecto | Uso |
|---|---|---|
| `MAX_AVATAR_MB` | `5` | RN-4.2; se puede bajar en los tests |

## 6. Cambio en el worker de la spec 003 (RN-4.8)
- `clearSnapshot(agentId)` solo borra la instantánea si el agente está en **DRAFT**, con una condición dentro de la misma
  transacción. Un agente Publicado conserva su último conocimiento y su análisis queda "al día": la app muestra el
  conocimiento conservado y el aviso `NO_READY_SOURCES`.
- **Despublicar** un agente sin fuentes READY ni procesamiento en curso pide un análisis (`requestAnalysis`). El worker
  encuentra que no hay fuentes listas y, como ya es Borrador, borra la instantánea: vuelve a aplicar CA-18 de la 003.

## 7. App (Flutter)

### 7.1 Dominio y datos
- **Entidades:**
  - `AgentConfig`: `welcomeMessage`, `defaultWelcomeMessage`, `tone`, `extraInstructions`, `suggestedQuestions`,
    `fallbackContact`; incluye `effectiveWelcome`.
  - `AgentTone`.
  - `Publication`: `canPublish`, `requirements`, `warnings`, `publishedAt`, `attention`.
  - `PublicationRequirement` (`key`, `met`, `reason`) y los enums `RequirementKey`, `RequirementReason` y `AttentionReason`.
  - `AgentSummary` y `AgentDetail` suman `avatarVersion` y `attention`; `AgentDetail` suma también `config` y `publication`.
- **Repositorio:** `saveConfig`, `uploadAvatar(bytes, fileName)`, `deleteAvatar`, `getAvatar(id) → Uint8List`, `publish`,
  `unpublish`.
- **Casos de uso:** uno por operación. `SaveAgentConfig` normaliza y valida antes de enviar: límites, preguntas vacías o
  repetidas. El servidor vuelve a validar todo.
- **Valores desconocidos:** un requisito o motivo que la app no conoce se muestra con un texto genérico, no lanza error,
  para que el servidor pueda agregar requisitos sin romper versiones viejas. En cambio, un `tone` desconocido es
  `UnknownFailure`, como los estados de la 003.

### 7.2 Imagen
- `ImagePickerService` es una interfaz en `data`, con implementación nativa: `image_picker` (`maxWidth/maxHeight 2048`,
  `imageQuality 90`) + `image_cropper` (relación 1:1 fija, JPG, 1024 px). Devuelve los bytes o `null` si el admin cancela.
- La prueba de integración la sobrescribe con un picker que entrega bytes fijos, como el `DiskFilePicker` de la 003.
- Configuración nativa:
  - iOS: `NSPhotoLibraryUsageDescription` con texto en español (solo galería; la cámara no se usa, ajuste de la T10);
  - Android: la actividad `UCropActivity` en el `AndroidManifest`.
- `agentAvatarProvider((agentId, version))` es un `FutureProvider` *family* que descarga la imagen con `dio`, así pasa por
  el interceptor de sesión. Se cachea mientras se usa; una versión nueva es otra clave.
- `AgentAvatar(agentId, name, avatarVersion, size)` muestra las iniciales sobre el color derivado del nombre mientras carga,
  si falla o si no hay imagen (CA-10). `initialsOf` y `avatarColorIndex` son funciones puras con tests.

### 7.3 Pantallas y rutas
| Ruta | Pantalla | CA |
|---|---|---|
| `/admin/agents/:id/behavior` | **Comportamiento:** formulario con bienvenida (con la predeterminada como sugerencia), selector de tono con un ejemplo de cada uno, instrucciones con aviso (CA-4), preguntas sugeridas (agregar, editar, quitar y reordenar con arrastre) y contacto | CA-1 a CA-7 |
| `/admin/agents/:id/preview` | **Vista previa:** `AgentPublicCard` + `ChatWelcomeView` con la cinta "Vista previa" y los chips deshabilitados | CA-11, CA-12 |

- **Comportamiento:** `PopScope` pide confirmación si hay cambios sin guardar (CA-7). Los errores por campo del servidor
  se muestran en su campo (CA-6). Si no hay conexión, se conserva lo escrito.
- **Detalle del agente** (cambios):
  - **encabezado:** `AgentAvatar` grande; al tocarlo se abre una hoja con "Cambiar imagen" y "Quitar imagen" (CA-8, CA-10);
  - **tarjeta "Publicación"** arriba de "Lo que aprendió el agente":
    - en **Borrador:** lista de requisitos ✓/✗, cada uno con su motivo y un acceso directo (descripción → editar,
      conocimiento → fuentes o "Reintentar análisis", moneda → selector de la 003); avisos que no bloquean y el botón
      "Publicar", deshabilitado si `canPublish` es falso (CA-13 a CA-15);
    - en **Publicado:** "Publicado el <fecha>", el aviso "Necesita atención" con sus motivos y "Despublicar" (CA-16, CA-17, CA-19);
  - filas **"Comportamiento"** y **"Vista previa"**, que llevan a sus pantallas;
  - **eliminar** un agente Publicado muestra "Despublica el agente antes de eliminarlo" sin llamar al servidor; el
    servidor también lo valida (CA-18).
- **"Mis agentes":** `AgentCard` muestra la imagen y, si corresponde, la etiqueta "Necesita atención" (CA-19).
- **Diálogos de confirmación** (con `showConfirmDialog`):
  - Publicar: "Los consumidores podrán encontrar a <nombre> y conversar con él."
  - Despublicar: "<nombre> dejará de aparecer en el catálogo y no responderá mensajes nuevos. Las conversaciones y los
    pedidos se conservan."
- **Mensajes nuevos** en `agent_messages.dart`:
  - `AGENT_NOT_PUBLISHABLE` → "Todavía faltan requisitos para publicar";
  - `LAST_READY_SOURCE` → "Despublica el agente para quitar su última fuente";
  - `IMAGE_TOO_LARGE` → "La imagen supera el máximo de 5 MB";
  - `UNSUPPORTED_IMAGE_TYPE` → "Formato no permitido. Usa JPG, PNG o WebP";
  - `IMAGE_UNREADABLE` → "No pudimos leer esta imagen".

### 7.4 Widgets compartidos (`lib/core/widgets/agent/`)
- `AgentAvatar`: imagen o iniciales.
- `AgentPublicCard`: la tarjeta del catálogo (CA-11), con imagen, nombre, descripción y "Toma pedidos" si es de Ventas.
- `ChatWelcomeView`: la pantalla de inicio del chat (CA-11), con imagen, nombre, bienvenida y preguntas sugeridas.

Las tres reciben datos simples, no entidades de `agents`, para que las specs 005 y 006 las usen sin depender de esta feature.

### 7.5 Estado
- El detalle ya se consulta mientras hay procesamiento (003). Como la publicación se calcula en el servidor, la tarjeta
  "Publicación" se actualiza sola cuando termina un análisis.
- **Publicar, despublicar y cambiar la imagen** reemplazan el detalle con la respuesta del servidor.
- **Guardar la configuración** también, y además invalida la lista.

## 8. Estrategia de pruebas

### 8.1 Backend
| CA / RN | Prueba | Dónde |
|---|---|---|
| RN-4.4, RN-4.8, CA-2 | Unitarias de `publication.rules` (cada requisito y motivo, avisos, atención solo en Publicado y sin procesamiento) y de la bienvenida predeterminada | `publication.rules.spec.ts` |
| CA-9, ADR-0007 | Unitarias del procesador: JPG/PNG/WebP válidos → WebP 512×512 sin EXIF (incluida la ubicación GPS); firma falsa; imagen corrupta; límite de píxeles; orientación EXIF | `avatar.processor.spec.ts` |
| CA-1 a CA-7 | Guardar y leer la configuración; límites por campo; recortes; vacío → null; preguntas repetidas o vacías; tono inválido; configuración de un agente Publicado | `agent-config.e2e-spec.ts` |
| CA-8 a CA-10 | Subir, servir (ETag, 304), reemplazar, quitar; 413/415/422; la imagen se borra con el agente | `agent-avatar.e2e-spec.ts` |
| CA-13 a CA-18, CA-20 | Publicar con y sin cada requisito; idempotencia; despublicar; eliminar Publicado → 409; última fuente READY → 409; dos borrados en paralelo | `agent-publication.e2e-spec.ts` |
| CA-19, RN-4.8 | Con el worker paso a paso: un Publicado conserva la instantánea sin fuentes READY y muestra `NO_READY_SOURCES`; un análisis fallido → `ANALYSIS_FAILED`; al despublicarlo se limpia | `agent-publication.e2e-spec.ts` |
| CA-21 | 404 en los 6 endpoints nuevos para otro admin, 403 para un consumidor; `extraInstructions` solo en el detalle del dueño | e2e |

### 8.2 App
| CA | Prueba |
|---|---|
| CA-1 a CA-7 | Unitarias de `SaveAgentConfig` y de los DTOs; widget de Comportamiento: carga, límites, preguntas (agregar, quitar, reordenar, repetidas), aviso de instrucciones, error por campo, salir sin guardar |
| CA-8 a CA-10 | Unitarias de `initialsOf` y `avatarColorIndex`; widget de `AgentAvatar` (iniciales, imagen, error → iniciales); hoja de imagen con un picker falso, incluida la cancelación |
| CA-11, CA-12 | Widget de la Vista previa con agente de Ventas e Informativo, sin preguntas y con la bienvenida predeterminada |
| CA-13 a CA-20 | Widget de la tarjeta Publicación: requisitos y accesos directos, avisos, botón deshabilitado, diálogos, "Necesita atención"; detalle: eliminar Publicado, mensaje de última fuente; lista: etiqueta de atención |
| Punta a punta | Integración en simulador: configurar → imagen (picker falso) → vista previa → publicar → la lista muestra "Publicado" → eliminar bloqueado → despublicar |

Esta spec no llama al LLM, así que no requiere una evaluación con costo.

## 9. Riesgos y decisiones
- **`image_cropper` 13 y 14 exigen Flutter ≥ 3.47**, y el proyecto usa 3.41 → se fija `^12.2.1`. Al actualizar Flutter
  se puede subir de versión.
- **Versiones fijadas:** `sharp` 0.35.5 (se evita la 0.35.6, publicada hace dos días) e `image_picker` ^1.2.4.
- **Instrucciones del admin y prompt injection:** el admin escribe para su propio agente, así que no hay un tercero
  malicioso. Igual, la 006 las pondrá por debajo de las reglas de la plataforma (RN-4.3) y el aviso de CA-4 desalienta
  poner datos privados.
- **Requisitos calculados en cada lectura:** con un máximo de 20 agentes y 20 fuentes por admin, leer los estados de las
  fuentes es barato. Si creciera, se pasarían a un contador.
- **Imagen servida solo al dueño:** la 005 ampliará la autorización del mismo endpoint (ADR-0007), no creará uno nuevo.
- **Un Publicado sin fuentes READY responde con conocimiento viejo** (RN-4.8). Es una decisión aceptada en la spec: el
  admin ve el aviso y decide si despublica.
