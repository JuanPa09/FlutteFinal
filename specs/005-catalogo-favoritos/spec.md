# Spec 005 — Catálogo y favoritos

- **Estado:** En revisión
- **Depende de:** 000 (Aprobada), 001 (Implementada), 004 (Implementada)
- **Última actualización:** 2026-12-01

> Esta spec describe QUÉ y POR QUÉ. No menciona tecnologías, librerías ni endpoints. Eso va en `plan.md`.

## 1. Contexto y objetivo
Con la spec 004 los admins ya publican agentes, pero el consumidor todavía ve una pantalla de bienvenida provisional
(001, RN-1.9). Esta feature le da su punto de entrada a DocAgents:

1. **Explorar** los agentes publicados, con su imagen, nombre, negocio y para qué sirven.
2. **Buscar** el agente que necesita.
3. **Ver la ficha** de un agente.
4. **Guardar favoritos** para tenerlos a mano.

Conversar con un agente es la spec 006: aquí el consumidor encuentra el agente y llega hasta la puerta del chat.

## 2. Actores
- **Consumidor:** explora, busca, abre fichas y marca favoritos.
- **Administrador:** no participa. Ve cómo lucirá su agente con la vista previa de la 004.

## 3. Historias de usuario
- **HU-1:** Como consumidor, quiero ver los agentes disponibles, para descubrir cuáles me pueden ayudar.
- **HU-2:** Como consumidor, quiero buscar por nombre, negocio o tema, para encontrar rápido el agente que necesito.
- **HU-3:** Como consumidor, quiero ver solo los agentes que toman pedidos, cuando quiero comprar algo.
- **HU-4:** Como consumidor, quiero abrir la ficha de un agente, para saber quién está detrás y qué hace antes de conversar.
- **HU-5:** Como consumidor, quiero marcar agentes como favoritos y verlos juntos, para volver a ellos sin buscarlos.

## 4. Criterios de aceptación (formato EARS)

### Explorar
- **CA-1:** CUANDO el consumidor entra a la app, EL SISTEMA DEBE mostrar "Explorar" con los agentes **Publicados** de todos los negocios, en el orden de RN-5.2. Reemplaza la pantalla provisional de 001 RN-1.9.
- **CA-2:** Cada agente DEBE mostrarse con la tarjeta de la spec 004 (imagen o iniciales, nombre, descripción y "Toma pedidos" si es de Ventas), más el **nombre del negocio** (001, decisión de la revisión).
- **CA-3:** MIENTRAS el consumidor baja por la lista, EL SISTEMA DEBE cargar más agentes de a poco, sin que tenga que pedirlo.
- **CA-4:** SI no hay agentes publicados, ENTONCES EL SISTEMA DEBE mostrar "Todavía no hay agentes disponibles. Vuelve pronto."
- **CA-5:** EL SISTEMA DEBE permitir actualizar la lista deslizando hacia abajo.

### Buscar y filtrar
- **CA-6:** CUANDO el consumidor escribe en el buscador, EL SISTEMA DEBE mostrar los agentes cuyo nombre, descripción o negocio contienen el texto, **sin distinguir mayúsculas ni tildes** ("jabon" encuentra "Jabón").
- **CA-7:** EL SISTEMA DEBE ofrecer el filtro **"Toman pedidos"**, que muestra solo los agentes de Ventas. Se puede combinar con la búsqueda.
- **CA-8:** SI la búsqueda o el filtro no tienen resultados, ENTONCES EL SISTEMA DEBE mostrar "No encontramos agentes para «<texto>»" y ofrecer limpiar la búsqueda.

### Ficha del agente
- **CA-9:** CUANDO el consumidor toca un agente, EL SISTEMA DEBE abrir su **ficha**: imagen, nombre, negocio, descripción, "Toma pedidos" si es de Ventas, su mensaje de bienvenida, sus preguntas sugeridas y la opción de favorito.
- **CA-10:** La ficha DEBE tener el botón **"Conversar"**, que abre el chat a partir de la spec 006 (ver la pregunta abierta sobre qué hace mientras tanto).
- **CA-11:** SI el agente dejó de estar Publicado (o se eliminó) mientras el consumidor lo tenía abierto o guardado, ENTONCES EL SISTEMA DEBE mostrar "Este agente no está disponible por ahora" en lugar de la ficha (RN-4.7).

### Favoritos
- **CA-12:** EL SISTEMA DEBE permitir marcar y desmarcar un agente como favorito desde su tarjeta y desde su ficha, y reflejar el cambio al instante en ambas.
- **CA-13:** CUANDO el consumidor abre "Favoritos", EL SISTEMA DEBE mostrar sus agentes favoritos, del más reciente al más antiguo.
- **CA-14:** SI un favorito dejó de estar Publicado, ENTONCES EL SISTEMA DEBE seguir mostrándolo en "Favoritos", atenuado y con "No disponible por ahora", sin abrir su ficha, y permitir quitarlo (RN-4.7). SI se vuelve a publicar, ENTONCES vuelve a mostrarse normal.
- **CA-15:** SI el consumidor no tiene favoritos, ENTONCES EL SISTEMA DEBE mostrar "Toca ♡ en un agente para guardarlo aquí."
- **CA-16:** Los favoritos se guardan en la cuenta: el consumidor los ve en cualquier dispositivo en el que inicie sesión.

### Navegación y errores
- **CA-17:** El área del consumidor DEBE tener una barra inferior con **Explorar** y **Favoritos** (las specs 006 y 008 agregarán Conversaciones y Mis pedidos) y conservar "Cerrar sesión" (001, CA-15).
- **CA-18:** SI no hay conexión o el servidor no responde, ENTONCES EL SISTEMA DEBE mostrar el mensaje de conexión de 001 (CA-16) con "Reintentar". SI marcar un favorito falla, ENTONCES el corazón DEBE volver a su estado anterior y mostrarse el motivo.

### Privacidad
- **CA-19:** El consumidor solo DEBE ver de cada agente lo público: imagen, nombre, negocio, descripción, si toma pedidos, bienvenida y preguntas sugeridas. **Nunca** sus fuentes, su documentación, sus instrucciones adicionales, su contacto de respaldo (lo comparte el agente en el chat, RN-4.5), ni los agentes en Borrador.
- **CA-20:** Un administrador no tiene acceso al catálogo ni a los favoritos del consumidor (como 001, CA-14), y los favoritos de un consumidor solo los ve él.

## 5. Reglas de negocio
- **RN-5.1:** El catálogo muestra solo agentes **Publicados** (RN-4.1). Un agente despublicado desaparece de Explorar y de la búsqueda en la siguiente actualización.
- **RN-5.2:** Orden de Explorar: los publicados **más recientemente** primero. Con búsqueda, el mismo orden entre los resultados.
- **RN-5.3:** La búsqueda ignora mayúsculas, tildes y espacios de más. Busca en nombre, descripción y nombre del negocio. Requiere al menos 2 caracteres.
- **RN-5.4:** Un favorito es la relación entre un consumidor y un agente. No hay límite práctico (el MVP no lo necesita). Si el agente se **elimina**, su favorito desaparece. Si se **despublica**, se conserva (CA-14).
- **RN-5.5:** La imagen de un agente Publicado la puede ver cualquier consumidor. La de un agente en Borrador, no: se muestran las iniciales (amplía el ADR-0007).

## 6. Casos borde y errores
- El consumidor marca un favorito y el agente se despublica antes de que se guarde → se guarda igual y aparece como "No disponible por ahora" (CA-14).
- Toca dos veces seguidas el corazón → queda en el último estado elegido; no se crean favoritos duplicados.
- Busca con espacios o con un solo carácter → se ignoran los espacios; con 1 carácter no se busca (RN-5.3).
- Un agente se publica mientras el consumidor está en Explorar → aparece al actualizar (CA-5) o al volver a entrar.
- Un admin cambia el nombre, la descripción o la imagen de un agente Publicado → el consumidor ve el cambio al actualizar (RN-4.6).
- Dos agentes de negocios distintos se llaman igual → se distinguen por el nombre del negocio (CA-2).
- Un agente Publicado que "Necesita atención" (RN-4.8) se muestra normal: el aviso es solo para su admin.

## 7. Fuera de alcance
- Conversar con el agente → **spec 006**.
- Ver el catálogo de productos de un agente fuera del chat (el agente lo ofrece al conversar, 006 y 007).
- Calificaciones, reseñas, categorías o recomendaciones personalizadas.
- Compartir un agente por enlace o abrirlo desde un enlace externo.
- Notificaciones cuando un favorito cambia.

## 8. Preguntas abiertas
- [NECESITA ACLARACIÓN] **"Conversar" antes de la spec 006** (CA-10): ¿qué hace el botón mientras no existe el chat? — *Propuesta:* se muestra deshabilitado con "Disponible pronto", igual que las pantallas provisionales de la 001 (RN-1.9). En la 006 se activa.
- [NECESITA ACLARACIÓN] **Nombre del negocio** (CA-2): la spec 001 acordó mostrarlo junto a los agentes, pero la tarjeta de la 004 no lo incluye. — *Propuesta:* se agrega a la tarjeta compartida ("de Tienda Natural"), así también aparece en la vista previa del admin. Se anota en el historial de la 004.
- [NECESITA ACLARACIÓN] **Orden de Explorar** (RN-5.2). — *Propuesta:* los publicados más recientemente primero; así lo nuevo se descubre. La alternativa es orden alfabético.
- [NECESITA ACLARACIÓN] **Ficha con bienvenida y preguntas** (CA-9): ¿la ficha muestra ya la bienvenida y las preguntas sugeridas, o solo la información del agente? — *Propuesta:* sí, con la vista de inicio del chat de la 004, sin poder enviarlas todavía. En la 006, tocar una pregunta abrirá el chat con esa pregunta.
- [NECESITA ACLARACIÓN] **Filtro** (CA-7): ¿basta con "Toman pedidos", o quieres también "Informativos"? — *Propuesta:* solo "Toman pedidos". Es la distinción que le importa al consumidor que quiere comprar.

## 9. Historial
| Fecha | Cambio |
|---|---|
| 2026-12-01 | Creación |
