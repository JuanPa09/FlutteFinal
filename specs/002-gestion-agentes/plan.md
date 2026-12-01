# Plan 002 — Gestión de agentes

- **Spec:** [spec.md](./spec.md) (Aprobada)
- **Estado:** Aprobado (2026-11-30)

## 1. Resumen técnico
**Backend:** se agrega el módulo `agents` con CRUD de agentes y sus fuentes. Cada consulta se filtra por `ownerId`, así un admin
nunca alcanza datos de otro (CA-22 → 404). Los archivos se guardan detrás de una interfaz `FileStorage` (disco local en
desarrollo) y se verifica su contenido real. Las URLs pasan por la política anti-SSRF del ADR-0005.

**App:** la feature `agents` reemplaza el home provisional del admin con:
- la lista "Mis agentes";
- el formulario de agente (crear y editar);
- el detalle del agente con sus fuentes, una cola de subida con progreso por archivo y un diálogo para agregar URLs.

## 2. Verificación contra la constitución
- [x] Feature por capas en Flutter (`features/agents/{data,domain,presentation}`); dominio puro, cubierto por el test de arquitectura (§4)
- [x] Módulo NestJS `agents`, DTOs con `class-validator`, `@Roles('ADMIN')` en todo el controlador (§5)
- [x] **Un admin solo ve y modifica sus agentes** (§5): toda consulta lleva `ownerId` → CA-22
- [x] Sin LLM ni MCP en esta spec (§6). La política SSRF prepara las specs 003 y 010 (ADR-0005)
- [x] Los límites y la carpeta de almacenamiento se configuran por variables de entorno (§5)

## 3. Modelo de datos (Prisma)

```prisma
enum AgentStatus {
  DRAFT
  PUBLISHED            // se usa a partir de la spec 004
}

enum SourceType {
  FILE
  URL
}

enum SourceStatus {
  PENDING              // la spec 003 agrega PROCESSING, READY y FAILED
}

model Agent {
  id          String      @id @default(uuid())
  ownerId     String
  owner       User        @relation(fields: [ownerId], references: [id], onDelete: Cascade)
  name        String
  /// name.trim().toLowerCase() → unicidad sin distinguir mayúsculas (RN-2.3)
  nameKey     String
  description String?
  status      AgentStatus @default(DRAFT)
  createdAt   DateTime    @default(now())
  /// Se actualiza también al agregar o quitar fuentes (orden de CA-2)
  updatedAt   DateTime    @updatedAt
  sources     Source[]

  @@unique([ownerId, nameKey])
  @@index([ownerId, updatedAt])
  @@map("agents")
}

model Source {
  id         String       @id @default(uuid())
  agentId    String
  agent      Agent        @relation(fields: [agentId], references: [id], onDelete: Cascade)
  type       SourceType
  status     SourceStatus @default(PENDING)
  // FILE
  fileName   String?
  mimeType   String?      // application/pdf | text/plain | text/markdown | text/csv
  sizeBytes  Int?
  storageKey String?      // agents/{agentId}/{sourceId}; nunca se expone
  // URL
  url        String?      // URL normalizada (CA-18)
  createdAt  DateTime     @default(now())

  @@unique([agentId, url])   // Postgres permite varios NULL → no afecta a los FILE
  @@index([agentId])
  @@map("sources")
}
```
El modelo `User` gana la relación `agents Agent[]`.

## 4. API (backend) — todo el controlador con `@Roles('ADMIN')`

| Método | Ruta | Body → Respuesta | Errores | CA |
|---|---|---|---|---|
| GET | `/agents` | → 200 `AgentSummary[]` ordenado por `updatedAt desc` | — | 1, 2, 3 |
| POST | `/agents` | `{name, description?}` → 201 `AgentDetail` | 400 `VALIDATION_ERROR`, 409 `AGENT_NAME_TAKEN`, 409 `AGENT_LIMIT_REACHED` | 5, 6, 7, 10 |
| GET | `/agents/:id` | → 200 `AgentDetail` | 404 `NOT_FOUND` | 19, 22 |
| PATCH | `/agents/:id` | `{name?, description?}` → 200 `AgentDetail` | 400, 404, 409 `AGENT_NAME_TAKEN` | 8, 22 |
| DELETE | `/agents/:id` | → 204 | 404, 409 `AGENT_PUBLISHED` (desde la spec 004) | 9, 22 |
| POST | `/agents/:id/sources/files` | multipart, campo `file` → 201 `Source` | 404, 409 `SOURCE_LIMIT_REACHED`, 413 `FILE_TOO_LARGE`, 415 `UNSUPPORTED_FILE_TYPE`, 422 `FILE_CONTENT_MISMATCH` / `EMPTY_FILE` | 11–15, 21 |
| POST | `/agents/:id/sources/urls` | `{url}` → 201 `Source` | 400, 404, 409 `URL_ALREADY_ADDED`, 409 `SOURCE_LIMIT_REACHED`, 422 `URL_NOT_ALLOWED` | 16–18, 21 |
| DELETE | `/agents/:id/sources/:sourceId` | → 204 | 404 | 20, 22 |

```ts
AgentSummary = { id, name, description, status: 'DRAFT'|'PUBLISHED', sourceCount, updatedAt }
AgentDetail  = AgentSummary & { createdAt, sources: Source[] }       // fuentes por createdAt desc
Source       = { id, type: 'FILE'|'URL', status: 'PENDING', fileName?, sizeBytes?, url?, createdAt }
```
`storageKey` y `mimeType` nunca salen en la respuesta (RN-2.7).

### 4.1 Reglas de implementación
- **Propiedad (CA-22):** el servicio busca siempre con `findFirst({ where: { id, ownerId } })`. Si no hay resultado, responde 404 `NOT_FOUND`,
  tanto si el agente no existe como si es de otro admin. Las fuentes se buscan con `{ id: sourceId, agent: { id, ownerId } }`.
- **Validación (RN-2.3):** `name` con `trim` y 3–60 caracteres; `description` con `trim` y hasta 300 caracteres (una descripción vacía se guarda como `null`).
  `nameKey` se calcula en el servicio. El P2002 de `@@unique([ownerId, nameKey])` se traduce a 409 `AGENT_NAME_TAKEN`, que también cubre la carrera entre dos creaciones simultáneas.
- **Límites (RN-2.6):** se cuenta y se crea en una transacción interactiva de Prisma. Los valores vienen de `MAX_AGENTS_PER_ADMIN` y `MAX_SOURCES_PER_AGENT`.
- **`updatedAt` del agente (CA-2):** al crear o borrar una fuente, en la misma transacción se hace `agent.update({ data: { updatedAt: now } })`.
- **Archivos (CA-12 a CA-14):**
  - **Recepción:** `FileInterceptor('file')` con `memoryStorage` y `limits.fileSize = MAX_UPLOAD_MB`. Si se excede, multer lanza un error que se mapea a 413 `FILE_TOO_LARGE`.
  - **`FileInspector`** (servicio puro, con tests propios) decide el tipo por **extensión + contenido**:

    | Extensión | El contenido debe ser | MIME guardado |
    |---|---|---|
    | `.pdf` | empezar con `%PDF-` | `application/pdf` |
    | `.txt` | texto: sin bytes `NUL` y con ≤ 1 % de caracteres de control | `text/plain` |
    | `.md`, `.markdown` | ídem | `text/markdown` |
    | `.csv` | ídem | `text/csv` |

    - **Otra extensión** → 415 `UNSUPPORTED_FILE_TYPE`.
    - **Extensión válida pero contenido que no coincide** → 422 `FILE_CONTENT_MISMATCH`. Así se rechazan, por ejemplo, un binario renombrado a `.txt` o un `.exe` renombrado a `.pdf`.
    - **No se exige UTF-8** (cambio en T4): un CSV exportado de Excel suele venir en Windows-1252/Latin-1 ("Jabón") y se
      rechazaría. La decodificación correcta queda para la spec 003. Un PDF se acepta si `%PDF-` aparece dentro del primer KB.
    - **Archivo vacío** → 422 `EMPTY_FILE` ("El archivo está vacío"), agregado en T4.
  - **Nombre:** se toma el *basename*, sin rutas y con caracteres de control eliminados, recortado a 255 caracteres. Solo se muestra; nunca se usa como ruta en disco.
  - **Orden:** se valida el agente y el límite → se guarda en `FileStorage` con la clave `agents/{agentId}/{sourceId}` → se crea la fila. Si la fila falla, se borra el archivo.
- **`FileStorage`** (interfaz en `core/storage`): `save(key, bytes)`, `delete(key)`, `deletePrefix(prefix)`.
  - **Implementación:** `LocalFileStorage` en `STORAGE_DIR` (por defecto `apps/backend/storage/`, en el `.gitignore`).
  - **Seguridad:** valida que la clave resuelta quede dentro de `STORAGE_DIR` (protección contra *path traversal*).
  - **Acceso:** ningún endpoint sirve estos archivos (RN-2.7).
- **URLs (CA-16 a CA-18):**
  - **DTO:** `url` como string con `trim` y hasta 2048 caracteres.
  - **`UrlNormalizer`:** `new URL()` (con lo que el esquema y el host quedan en minúsculas); exige `http`/`https`; quita el fragmento `#…` y el puerto por defecto.
    Si falla → 400 `VALIDATION_ERROR` con el mensaje de CA-16.
  - **`UrlSafetyPolicy`** (ADR-0005), si rechaza → 422 `URL_NOT_ALLOWED`.
  - **Duplicadas:** el P2002 de `@@unique([agentId, url])` → 409 `URL_ALREADY_ADDED`.
- **Eliminar agente (CA-9, RN-2.8, RN-2.9):**
  - **Publicado:** si `status = PUBLISHED` → 409 `AGENT_PUBLISHED`. Nunca ocurre en esta spec, pero queda implementado.
  - **Borrado:** se borra la fila (las fuentes caen en cascada) y después `storage.deletePrefix('agents/{id}/')`.
    Si el borrado del disco falla, se registra en el log y se responde 204 igual; los archivos huérfanos no son accesibles.
- **Borrar una fuente:** se borra la fila y, si es FILE, también el archivo.

### 4.2 Variables de entorno nuevas
```
STORAGE_DIR=./storage
MAX_UPLOAD_MB=20
MAX_AGENTS_PER_ADMIN=20
MAX_SOURCES_PER_AGENT=20
```

## 5. App (Flutter)

### 5.1 Dependencias
`file_picker ^13.4.1` (selección múltiple; app Archivos en iOS y selector del sistema en Android).

### 5.2 Estructura
```
lib/features/agents/
├── domain/
│   ├── entities/        agent.dart (AgentSummary, AgentDetail), source.dart, enums
│   ├── repositories/    agents_repository.dart
│   ├── usecases/        list_agents, get_agent, create_agent, update_agent, delete_agent,
│   │                    upload_source_file, add_source_url, delete_source
│   └── validators/      agent_validators.dart (nombre, descripción, URL), file_rules.dart (extensión, 20 MB)
├── data/                dtos, agents_remote_data_source.dart, agents_repository_impl.dart
└── presentation/
    ├── controllers/     agents_list, agent_detail, agent_form, upload_queue
    ├── screens/         agents_list_screen, agent_form_screen, agent_detail_screen
    └── widgets/         agent_card, source_tile, upload_item_tile, add_url_dialog, empty_agents
```

### 5.3 Rutas (todas dentro de `/admin`; la regla de redirección de la spec 001 ya las protege)

| Ruta | Pantalla | CA |
|---|---|---|
| `/admin` | `AgentsListScreen` (reemplaza `AdminHomeScreen`) | 1–4 |
| `/admin/agents/new` | `AgentFormScreen` (crear) | 5–7, 10 |
| `/admin/agents/:id` | `AgentDetailScreen` | 9, 11–21 |
| `/admin/agents/:id/edit` | `AgentFormScreen` (editar) | 8 |

- **Cerrar sesión (CA-4):** en "Mis agentes", el `AppBar` tiene un menú ⋮ con "Cerrar sesión". Reutiliza la confirmación de la spec 001: se extrae `confirmAndLogout()` de `LogoutButton`.
- **Después de crear un agente (CA-6):** `context.go('/admin/agents/:id')`, y la lista se invalida.
- **Después de eliminar un agente (CA-9):** `context.go('/admin')`.

### 5.4 Estado
- **`agentsListProvider`:** `AsyncNotifier<List<AgentSummary>>`, que se invalida tras crear, editar o eliminar un agente, o al agregar o quitar fuentes.
- **`agentDetailProvider(id)`:** `AsyncNotifier.family`. Un 404 muestra "Este agente no existe" con un botón para volver (CA-22).
- **`UploadQueueController(agentId)`:** `Notifier.family` **sin autoDispose**, para que la subida siga si el admin vuelve a la lista.
  Cada ítem tiene `nombre`, `tamaño`, `progreso` y un estado:
  - `rechazado(motivo)`: validación local por extensión o tamaño (CA-12, CA-13);
  - `en cola`;
  - `subiendo`: progreso vía `onSendProgress` de dio (CA-15);
  - `listo`: se quita de la cola y se refresca el detalle;
  - `falló(Failure)`: con botón "Reintentar" (CA-15).

  Las subidas son **secuenciales**, para dar un progreso predecible y respetar el límite de fuentes. Antes de encolar se calcula cuántas
  fuentes caben; las que sobran se rechazan con el aviso "N archivos no se subieron: alcanzaste el máximo de 20 fuentes"
  (caso borde §6). Al eliminar el agente se cancela todo con el `CancelToken` de dio.
- **Validadores del cliente:** dan una respuesta inmediata con las mismas reglas que el servidor (nombre, descripción, formato de URL,
  `localhost` e IP privadas literales). El **servidor es la autoridad**: la resolución DNS (ADR-0005) solo ocurre allí.

### 5.5 Errores
- **`Failure` (core) gana dos variantes genéricas**, para no llenar `core` de casos propios de cada feature:
  - `Failure.notFound()`;
  - `Failure.rejected({required String code, String? message})`, para reglas de negocio de cualquier feature.
  
  El `api_error_mapper` mapea `NOT_FOUND` a la primera, y cualquier otro `code` 4xx que no conozca, a la segunda.
- **`agents/presentation/agent_messages.dart`** traduce los `code` de esta feature a los textos de la spec
  (`AGENT_NAME_TAKEN` → "Ya tienes un agente con ese nombre", etc.). Si llega un código desconocido, usa el mensaje del servidor.

## 6. Estrategia de pruebas

| CA | Prueba | Dónde |
|---|---|---|
| 1–3 | e2e: lista ordenada, solo propia, `sourceCount` · widget: lista, estado vacío | backend + mobile |
| 4 | widget: menú con "Cerrar sesión" en "Mis agentes" | mobile |
| 5–8 | e2e: crear/editar, validaciones, 409 sin distinguir mayúsculas, carrera · unit: `AgentValidators` · widget: formulario | backend + mobile |
| 9 | e2e: borra el agente, sus fuentes y sus archivos en disco · widget: diálogo de confirmación | backend + mobile |
| 10, 21 | e2e: límites (con valores bajos inyectados) · widget: mensajes | backend + mobile |
| 11, 15 | unit: `UploadQueueController` (secuencial, falla, reintento, cancelación) · widget: progreso | mobile |
| 12–14 | unit: `FileInspector` (PDF real, texto, binario disfrazado, BOM, extensiones) · e2e: 413, 415, 422 | backend |
| 16–18 | unit: `UrlNormalizer` y `UrlSafetyPolicy` (IPv4/IPv6 privadas, localhost, credenciales, DNS falso) · e2e: 400, 409, 422 | backend |
| 19, 20 | e2e: detalle con fuentes; borrar una fuente · widget: lista de fuentes, diálogo | backend + mobile |
| 22 | e2e: un admin B recibe 404 en las 7 rutas con ids de A; un consumidor recibe 403 | backend |
| 23 | widget: error de red conserva el formulario | mobile |
| — | **Integración en simulador:** crear agente → agregar URL → subir archivo → ver fuentes → eliminar | mobile + backend |

La subida de archivos en la prueba de integración usa un archivo de prueba incluido en los assets del test, porque el
selector del sistema no se puede manejar desde la prueba. Se inyecta un `FilePickerService` falso detrás de una interfaz.

## 7. Riesgos y decisiones
- **Archivos en memoria (multer `memoryStorage`):** como máximo 20 MB por petición, aceptable para el MVP. Si se usara en producción con
  mucha concurrencia, se pasaría a `diskStorage` o a subida directa a un bucket.
- **SSRF:** queda registrado en el **ADR-0005**. La validación al registrar no basta; la spec 003 debe volver a validar al descargar.
- **Fuentes huérfanas en disco** si falla el borrado: no son accesibles. Se podría agregar una limpieza periódica más adelante.
- **Primer uso de `file_picker`:** en iOS no requiere permisos especiales (usa el selector del sistema).
