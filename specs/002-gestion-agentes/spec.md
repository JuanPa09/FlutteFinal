# Spec 002 — Gestión de agentes

- **Estado:** En revisión
- **Depende de:** 000 (Aprobada), 001 (Implementada)
- **Última actualización:** 2026-11-30

> Esta spec describe QUÉ y POR QUÉ. No menciona tecnologías, librerías ni endpoints. Eso va en `plan.md`.

## 1. Contexto y objetivo
Un administrador necesita un lugar donde crear sus agentes y reunir la documentación de la que cada uno va a aprender.
Esta feature cubre ese espacio de trabajo: crear, ver, editar y eliminar agentes, y agregar o quitar sus **fuentes**
(archivos o URLs).

Las fuentes **solo se guardan** aquí. Procesarlas (leerlas, entender su contenido, sugerir el tipo de agente y detectar
servidores MCP) es la spec 003. Configurar el comportamiento y publicar el agente es la spec 004. En esta spec, todos
los agentes están en **Borrador** y todas las fuentes quedan **Pendientes de procesar**.

## 2. Actores
- **Administrador:** dueño de los agentes. Es el único que los ve y los modifica en esta feature.
- **Consumidor:** no participa. No puede acceder a la gestión de agentes (ya garantizado por 001, CA-14).

## 3. Historias de usuario
- **HU-1:** Como admin, quiero crear un agente con nombre y descripción, para empezar a armarlo.
- **HU-2:** Como admin, quiero ver la lista de mis agentes con su estado, para saber en qué punto está cada uno.
- **HU-3:** Como admin, quiero abrir un agente y ver sus fuentes, para revisar qué documentación tiene.
- **HU-4:** Como admin, quiero editar el nombre y la descripción de un agente, para corregirlos o mejorarlos.
- **HU-5:** Como admin, quiero eliminar un agente que ya no necesito.
- **HU-6:** Como admin, quiero subir archivos desde mi teléfono (catálogos, manuales), para que el agente aprenda de ellos.
- **HU-7:** Como admin, quiero agregar URLs de páginas con documentación, para no tener que descargarlas.
- **HU-8:** Como admin, quiero quitar una fuente que agregué por error o que ya no sirve.

## 4. Criterios de aceptación (formato EARS)

### Lista de agentes
- **CA-1:** CUANDO el admin entra a la app, EL SISTEMA DEBE mostrar "Mis agentes" (reemplaza la pantalla de bienvenida de RN-1.9) con cada agente: nombre, estado y cantidad de fuentes.
- **CA-2:** EL SISTEMA DEBE ordenar la lista por última modificación, de la más reciente a la más antigua.
- **CA-3:** SI el admin no tiene agentes, ENTONCES EL SISTEMA DEBE mostrar un estado vacío que explique qué es un agente y un botón "Crear mi primer agente".
- **CA-4:** MIENTRAS el admin está en "Mis agentes", EL SISTEMA DEBE seguir ofreciendo "Cerrar sesión" (mantiene 001 CA-15).

### Crear, editar y eliminar
- **CA-5:** CUANDO el admin crea un agente, EL SISTEMA DEBE pedir **nombre** (obligatorio) y **descripción** (opcional) y validarlos según RN-2.3 antes de guardar.
- **CA-6:** CUANDO el agente se crea, EL SISTEMA DEBE dejarlo en estado **Borrador**, mostrarlo en la lista y abrir su detalle para agregar fuentes.
- **CA-7:** SI el admin ya tiene un agente con ese nombre (sin distinguir mayúsculas), ENTONCES EL SISTEMA DEBE mostrar "Ya tienes un agente con ese nombre" y no guardar.
- **CA-8:** CUANDO el admin edita nombre o descripción, EL SISTEMA DEBE aplicar las mismas reglas de CA-5 y CA-7.
- **CA-9:** CUANDO el admin elige "Eliminar agente" y lo confirma, EL SISTEMA DEBE eliminar el agente y **todas sus fuentes** de forma permanente y volver a la lista. El diálogo debe advertir que no se puede deshacer.
- **CA-10:** SI el admin alcanzó el máximo de agentes (RN-2.6), ENTONCES EL SISTEMA DEBE impedir crear otro y explicar el motivo.

### Fuentes: archivos
- **CA-11:** CUANDO el admin elige "Subir archivo", EL SISTEMA DEBE permitir seleccionar **uno o varios** archivos del teléfono.
- **CA-12:** SI un archivo no es PDF, TXT, Markdown o CSV, ENTONCES EL SISTEMA DEBE rechazarlo con "Formato no permitido. Usa PDF, TXT, Markdown o CSV" sin subirlo.
- **CA-13:** SI un archivo supera 20 MB, ENTONCES EL SISTEMA DEBE rechazarlo con "El archivo supera el máximo de 20 MB" sin subirlo.
- **CA-14:** SI el contenido de un archivo no corresponde a su formato (por ejemplo, un ejecutable renombrado a `.pdf`), ENTONCES EL SISTEMA DEBE rechazarlo aunque la extensión sea válida.
- **CA-15:** MIENTRAS se suben archivos, EL SISTEMA DEBE mostrar el progreso de cada uno. SI uno falla, ENTONCES los demás DEBEN continuar y el que falló DEBE poder reintentarse.

### Fuentes: URLs
- **CA-16:** CUANDO el admin agrega una URL, EL SISTEMA DEBE aceptar solo direcciones `http://` o `https://` bien formadas; SI no lo es, mostrar "Ingresa una URL válida (https://…)".
- **CA-17:** SI la URL apunta a una dirección local o de red interna (por ejemplo `localhost` o `192.168.x.x`), ENTONCES EL SISTEMA DEBE rechazarla con "Esta dirección no está permitida".
- **CA-18:** SI la URL ya está agregada en ese agente, ENTONCES EL SISTEMA DEBE mostrar "Esta URL ya está agregada" y no duplicarla.

### Fuentes: lista y eliminación
- **CA-19:** CUANDO el admin abre un agente, EL SISTEMA DEBE mostrar sus fuentes con: tipo (archivo o URL), nombre del archivo o dirección, tamaño (solo archivos), fecha en que se agregó y estado **Pendiente de procesar**.
- **CA-20:** CUANDO el admin elige quitar una fuente y lo confirma, EL SISTEMA DEBE eliminarla de forma permanente.
- **CA-21:** SI el agente alcanzó el máximo de fuentes (RN-2.6), ENTONCES EL SISTEMA DEBE impedir agregar más y explicar el motivo.

### Privacidad y errores
- **CA-22:** SI un admin intenta ver o modificar un agente o una fuente de **otro** admin, ENTONCES EL SISTEMA DEBE responder como si no existiera, sin revelar que existe.
- **CA-23:** SI no hay conexión o el servidor no responde durante cualquier acción, ENTONCES EL SISTEMA DEBE mostrar el mensaje de conexión de 001 (CA-16) y conservar lo que el admin escribió.

## 5. Reglas de negocio
- **RN-2.1:** Cada agente pertenece a un único admin. Un admin puede tener varios (RN-0.6).
- **RN-2.2:** Estados del agente: **Borrador** → **Publicado** (la publicación llega en 004). Todo agente nuevo nace en Borrador.
- **RN-2.3:** El nombre tiene entre 3 y 60 caracteres y es único entre los agentes del mismo admin, sin distinguir mayúsculas. La descripción es opcional y tiene hasta 300 caracteres.
- **RN-2.4:** Archivos aceptados: PDF, TXT, Markdown y CSV, hasta 20 MB cada uno (RN-0.7). El formato se verifica por el **contenido**, no solo por la extensión.
- **RN-2.5:** Una URL representa **solo esa página** (RN-0.8). Solo se aceptan `http`/`https` hacia direcciones públicas de internet.
- **RN-2.6:** Límites del MVP: hasta **20 agentes por admin** y **20 fuentes por agente**.
- **RN-2.7:** Los archivos subidos solo los ve su admin. Los consumidores nunca acceden a los archivos originales.
- **RN-2.8:** Eliminar un agente o una fuente es permanente.
- **RN-2.9:** Un agente **Publicado** no se puede eliminar; primero hay que despublicarlo (spec 004). En esta spec todos están en Borrador, así que la regla se aplicará cuando exista la publicación.

## 6. Casos borde y errores
- El nombre tiene espacios al inicio o al final → se eliminan antes de validar.
- La URL tiene espacios alrededor → se eliminan. `HTTPS://Ejemplo.com/Docs` y `https://ejemplo.com/Docs` son la misma URL (el dominio no distingue mayúsculas; la ruta sí).
- El admin cierra la app a mitad de una subida → los archivos que no terminaron no quedan guardados. Al volver, la lista muestra solo los completos.
- El admin selecciona 5 archivos y 2 son inválidos → se rechazan esos 2 con su motivo y se suben los otros 3.
- Seleccionar archivos supera el límite de fuentes → se suben solo los que caben y se avisa cuántos quedaron fuera.
- Dos archivos con el mismo nombre → se permiten (pueden ser versiones distintas); se distinguen por la fecha.
- El admin elimina un agente mientras se suben archivos → la subida se cancela.

## 7. Fuera de alcance
- Procesar las fuentes, sugerir el tipo (Informativo/Ventas) y detectar MCP → **spec 003**.
- Configurar el comportamiento del agente, su imagen, previsualizarlo y publicarlo → **spec 004**.
- Ver o descargar el contenido de un archivo subido.
- Reemplazar una fuente por una versión nueva (se quita y se sube otra).
- Rastrear un sitio completo, importar desde Google Drive u otros servicios.
- Buscar o filtrar en la lista de agentes (con un máximo de 20 no hace falta).
- Duplicar agentes o compartirlos entre admins.

## 8. Preguntas abiertas
- [NECESITA ACLARACIÓN] ¿El nombre del agente debe ser **único** entre los agentes del mismo admin (CA-7)? — *Propuesta:* sí. Evita confundir dos agentes en la lista y, más adelante, en el catálogo.
- [NECESITA ACLARACIÓN] **Límites** de 20 agentes por admin y 20 fuentes por agente (RN-2.6). ¿Te parecen bien? — *Propuesta:* sí para el MVP. Además de mantener la app simple, acota el costo de procesar documentación con Claude (spec 003).
- [NECESITA ACLARACIÓN] Al agregar una URL, ¿se comprueba en ese momento que la página exista? — *Propuesta:* no. Aquí solo se valida el formato y la seguridad (CA-16, CA-17). Si la página no se puede leer, lo reportará el procesamiento (spec 003).
- [NECESITA ACLARACIÓN] ¿Se puede crear un agente **sin fuentes**? — *Propuesta:* sí, queda en Borrador. La spec 004 exigirá al menos una fuente procesada para publicarlo.
- [NECESITA ACLARACIÓN] ¿Eliminar un agente **publicado** (RN-2.9)? — *Propuesta:* no se permite; primero se despublica. Así un consumidor no pierde de golpe un agente con conversaciones o pedidos abiertos.
- [NECESITA ACLARACIÓN] La **imagen o avatar** del agente, ¿va aquí o en la configuración? — *Propuesta:* en la spec 004, junto con el resto de la apariencia y el comportamiento.

## 9. Historial
| Fecha | Cambio |
|---|---|
| 2026-11-30 | Creación |
