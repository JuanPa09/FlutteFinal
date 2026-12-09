# Validación 004 — Configuración y publicación

- **Spec:** [spec.md](./spec.md) · **Plan:** [plan.md](./plan.md) · **Tareas:** [tasks.md](./tasks.md) · **ADR:** [0007](../../docs/adr/0007-imagenes-de-agentes.md)
- **Fecha:** 2026-12-01
- **Resultado:** ✅ Los 21 criterios de aceptación y las reglas RN-4.1 a RN-4.8 están cubiertos y en verde.
  Esta spec no llama al LLM, así que no requiere una evaluación con costo. Lo que el agente *responde* con esta
  configuración (RN-4.3, RN-4.5) se valida en la spec 006.

## 1. Ejecución

| Suite | Resultado |
|---|---|
| Backend: lint (oxlint), Prettier y build | ✅ sin advertencias |
| Backend: unitarias (Vitest) | ✅ 219/219 (17 archivos) |
| Backend: e2e contra Postgres (Vitest + supertest) | ✅ 201/201 (13 archivos); 5 corridas seguidas en verde tras el ajuste de §5 |
| App: `flutter analyze` + `dart format` | ✅ sin observaciones |
| App: unitarias y widgets | ✅ 439/439 |
| App: compilación con `image_picker` e `image_cropper` | ✅ simulador de iOS y APK debug de Android (el tema de `UCropActivity` resuelve) |
| **Integración de punta a punta** en iPhone 17 Pro (simulador) contra el backend real (worker encendido, `AI_PROVIDER=fake`) | ✅ 7/7: 4 de la spec 001, 1 de la 002, 1 de la 003 y 1 de la 004 |

La prueba [publication_flow_test.dart](../../apps/mobile/integration_test/publication_flow_test.dart) recorre la feature completa:
1. Agente nuevo: "Publicar" deshabilitado, con los requisitos que faltan y sus iniciales (CA-10, CA-13, CA-14).
2. Sube un catálogo, que se analiza solo (spec 003).
3. "Agregar descripción" abre la edición; la descripción se guarda (CA-13).
4. Comportamiento: bienvenida, tono Cercano, una pregunta y contacto; el detalle muestra el resumen (CA-1 a CA-7).
5. Imagen: una foto JPEG con ubicación GPS se sube y se muestra (CA-8).
6. Vista previa: la tarjeta con "Toma pedidos", la bienvenida y la pregunta, que no se puede enviar (CA-11, CA-12).
7. Publica con confirmación y aparece "Publicado el …" (CA-16).
8. Eliminar el agente y quitar su única fuente Lista se impiden (CA-18, CA-20).
9. "Mis agentes" lo muestra Publicado y con su imagen.
10. Despublica con confirmación y se conserva la configuración (CA-17).

**Verificación posterior en la base de pruebas y en el almacenamiento:**
- **La base** coincide con lo que mostró la app: Borrador, `publishedAt` conservado, descripción, tono `FRIENDLY`,
  bienvenida, la pregunta, el contacto, 1 fuente Lista y el conocimiento intacto.
- **La imagen guardada** (`avatar-<versión>.webp`) es un **WebP de 512×512 de 548 bytes, sin EXIF ni la marca del
  teléfono**. La foto original era un JPEG de 240×160 con `Make` y ubicación GPS (ADR-0007).

## 2. Trazabilidad por criterio

Abreviaturas: **BU** = backend unitario · **BE** = backend e2e · **AU** = app unitario · **AW** = app widget · **INT** = integración en simulador.

| CA | Criterio (resumen) | Pruebas |
|---|---|---|
| CA-1 | Editar bienvenida, tono, instrucciones, preguntas y contacto | BE `agent-config` (guardar y leer) · AU `agent_config_test`, `publication_data_test` · AW `agent_behavior_screen_test` · INT |
| CA-2 | Bienvenida predeterminada con el nombre, mostrada como sugerencia | BU `publication.rules.spec` · BE (por defecto; sigue al nombre; vacío → predeterminada) · AW (pista en el campo) · AW `agent_preview_screen_test` |
| CA-3 | Tres tonos con un ejemplo | BE (tono inválido o ausente → 400) · AW (tres tonos con su ejemplo; elegir y guardar) · INT |
| CA-4 | Aviso de que las instrucciones no cambian las reglas | AW (aviso visible) |
| CA-5 | Hasta 4 preguntas: agregar, editar, quitar, reordenar; sin vacías ni repetidas | BE (5 → error; vacía; > 100; repetidas sin mayúsculas; formas inválidas → 400, nunca 500) · AU validadores · AW (agregar hasta 4, vacía, repetida, editar, quitar, reordenar y guardar en ese orden) · INT |
| CA-6 | Error por campo; no se guarda nada | BE (error en su campo; con un campo inválido no cambia nada) · AU (`SaveAgentConfig` no llama al servidor) · AW (error del servidor en su campo; sin conexión conserva lo escrito) |
| CA-7 | Se aplica de inmediato (también Publicado); confirmar al salir con cambios | BE (Publicado sigue Publicado) · AW (vuelve al detalle con el resumen nuevo; salir sin cambios, con espacios, con cambios → "Cancelar"/"Descartar") · INT |
| CA-8 | Elegir foto, recortar en cuadrado y guardarla | BU `avatar.processor.spec` (JPG/PNG/WebP → WebP 512×512; orientación EXIF verificada con mutación) · BE `agent-avatar` (subir, servir con ETag/304, reemplazar y borrar la anterior) · AU `system_image_picker_service_test` (galería, 1:1, cancelar en cada paso) · AW `agent_avatar_editor_test` · INT |
| CA-9 | Rechazar lo que no es JPG/PNG/WebP o supera 5 MB (por contenido) | BU (PDF, GIF, SVG, WAV por firma; dañada; truncada; límite de píxeles) · BE (415, 422, 413 por servicio y por multer; un rechazo no cambia la imagen) · AU (5 MB antes de subir) · AW (mensajes) |
| CA-10 | Iniciales sobre un color del nombre; quitar la imagen | AU `agent_identity_test` (iniciales con tildes y emojis; color estable; contraste ≥ 4,5:1) · AW `agent_widgets_test`, `agent_avatar_view_test` · BE (quitar, idempotente) · AW (quitar → iniciales) · INT |
| CA-11 | Vista previa: tarjeta del catálogo e inicio del chat | AW `agent_widgets_test` y `agent_preview_screen_test` (Ventas / Informativo, bienvenida predeterminada o propia, sin preguntas) · INT |
| CA-12 | Disponible en Borrador y Publicado; preguntas que no se envían | AW (aviso de vista previa; chips sin acción; Publicado) · INT |
| CA-13 | Requisitos con motivo y acceso directo | BU (cada requisito y motivo) · BE (agente nuevo; requisitos completos) · AW `publication_card_test` (motivos; accesos directos a descripción, moneda, reintentar análisis y fuentes; sin acceso mientras se procesa; requisito desconocido) · INT |
| CA-14 | "Publicar" deshabilitado; el servidor verifica al publicar | BE (409 con lo que falta; fuente nueva justo antes de publicar; sin fuentes; Ventas sin moneda) · AW (botón deshabilitado; rechazo del servidor → motivo y requisitos reales) · INT |
| CA-15 | Avisos que no bloquean | BU · BE (MCP pendiente) · AW (fuentes con error y MCP, con "Publicar" habilitado) |
| CA-16 | Publicar con confirmación; fecha y etiqueta | BE (Publicado con fecha; idempotente; dos a la vez) · AW (diálogo, "Agente publicado", fecha, etiqueta) · INT |
| CA-17 | Despublicar con confirmación; conserva todo | BE (conserva configuración, fuentes, conocimiento y fecha; idempotente; se vuelve a publicar) · AW (diálogo con las consecuencias) · INT |
| CA-18 | No se elimina un Publicado | BE (409 atómico; despublicado sí se elimina) · AW (mensaje sin diálogo ni llamada; verificado con mutación) · INT |
| CA-19 | "Necesita atención" sin despublicar | BU (cada motivo; solo Publicado; nunca durante el procesamiento) · BE con el worker paso a paso (conserva la instantánea; renueva; moneda; análisis fallido; reproceso sin avisos falsos) · AW (motivos y accesos directos; "Mis agentes") |
| CA-20 | No se quita la última fuente Lista de un Publicado | BE (409; con dos sí una; Con error sí; Borrador sí; **prueba determinista del bloqueo de la fila**, verificada con mutación) · AW (mensaje sin llamada; con otra Lista sí pregunta; rechazo del servidor; verificado con mutación) · INT |
| CA-21 | Solo su admin; las instrucciones nunca a consumidores | BE (404 de otro admin, sin efectos, en configuración, imagen, publicar y despublicar; 403 del consumidor; 401 sin sesión) |

## 3. Reglas de negocio

| RN | Pruebas |
|---|---|
| RN-4.1 Borrador ⇄ Publicado | BE publicar / despublicar / volver a publicar |
| RN-4.2 límites | BE (cada campo en su límite y uno más) · AU validadores |
| RN-4.3 reglas de la plataforma sobre las instrucciones | AW aviso (CA-4). *El efecto en las respuestas se valida en la 006.* |
| RN-4.4 requisitos para publicar | BU · BE (cada requisito por API) |
| RN-4.5 contacto de respaldo | BE (se guarda). *Su uso en las respuestas se valida en la 006.* |
| RN-4.6 cambios de un Publicado se aplican de inmediato | BE (configuración y tipo sin despublicar) |
| RN-4.7 consecuencias de despublicar | AW (texto del diálogo). *Catálogo, conversaciones y pedidos se validan en las 005, 006, 008 y 009.* |
| RN-4.8 Publicado conserva su último conocimiento | BE con el worker (conserva; al despublicar se limpia; verificado con mutación) |

## 4. Decisiones aplicadas durante la implementación

- **Clave de la imagen con su versión** (`avatar-<versión>.webp`, T4): dos subidas simultáneas no pueden dejar
  desalineados el archivo y la versión guardada. Se anotó en el plan y en el ADR-0007.
- **Solo galería, sin cámara** (T10): la spec pide "elegir una foto del teléfono". iOS pide permiso solo para fotos.
- **El detalle del agente deja de ser una lista perezosa** (T12): "Ver fuentes" necesita que la sección exista aunque
  esté fuera de la pantalla. Con 20 fuentes como máximo no afecta el rendimiento.
- **Recarga silenciosa del detalle** después de quitar una fuente o cambiar el tipo o la moneda (T12), para que los
  requisitos para publicar nunca queden desactualizados.

## 5. Hallazgos

- **T3, reintento del análisis con dos relojes (corrección de la spec 003):** `failAnalysis` programaba el reintento
  con el reloj de Node y `claimAnalysis` lo comparaba con `now()` de Postgres. Con espera 0 en las pruebas, la prueba
  de CA-19 de la 003 fallaba de forma intermitente. Ahora se usa el reloj de Postgres (commit aparte `[spec-003]`).
- **T5, prueba de concurrencia que no probaba nada:** dos borrados en paralelo no llegaban a cruzarse, y la prueba
  pasaba aun sin `FOR UPDATE`. Se reemplazó por una determinista que bloquea la fila desde otra transacción y comprueba
  que el borrado espera y vuelve a contar. Sin el bloqueo, falla.
- **T7, errores de la imagen en bytes:** con `ResponseType.bytes`, los errores del servidor también llegaban como
  bytes y un 404 no se reconocía como "sin imagen". Ahora se decodifican antes de traducirlos.
- **T10, accesibilidad:** el botón de la imagen se mezclaba en un solo nodo con el estado, la fecha y la descripción
  del encabezado; VoiceOver lo leía todo como un botón. Ahora es un nodo propio, con prueba.
- **T9 a T12, pruebas de las specs 002 y 003 ajustadas:**
  - el detalle creció y la lista perezosa dejaba elementos sin construir en la pantalla de prueba (800×600):
    `pumpApp` ahora acepta un tamaño de pantalla;
  - algunos servidores simulados devolvían datos viejos al recargar el detalle;
  - una prueba buscaba "ningún `ListTile`".
- **T13, tiempo límite de las e2e:** en 1 de 6 corridas completas, justo después de la integración en el simulador,
  una prueba que suele tardar menos de 0,2 s pasó los 5 s del límite por defecto. No se encontró una espera en el
  código: con el worker apagado, `kick()` no deja nada corriendo. Se subió el límite de las e2e a 15 s y la suite pasó
  5 veces seguidas.
- **`npm audit`:** 4 avisos en dependencias de producción (`cross-spawn`, solo en Windows, y `effect`), anteriores a
  esta spec. Quedan para una tarea de mantenimiento.
- **Android:** el APK debug compila con `UCropActivity` declarada. Las 3 advertencias son de opciones de Java 8 en
  plugins de terceros. La integración de punta a punta se corrió solo en el simulador de iOS; en Android no se corrió
  porque no hay un emulador configurado y las licencias del SDK no están aceptadas.
  - **Actualización (2026-12-09):** la integración completa pasó en el emulador de Android (S23, Android 16, API 36):
    12/12, con el código de la 012 ya en `main`.
