# Spec 004 — Configuración y publicación

- **Estado:** Aprobada · **Implementada y validada** ([validation.md](./validation.md))
- **Depende de:** 000 (Aprobada), 002 (Implementada), 003 (Implementada)
- **Última actualización:** 2026-12-01

> Esta spec describe QUÉ y POR QUÉ. No menciona tecnologías, librerías ni endpoints. Eso va en `plan.md`.

## 1. Contexto y objetivo
Con las specs 002 y 003, el admin tiene un agente que ya entendió su documentación, pero que nadie más puede usar: todos
los agentes están en **Borrador**. Esta feature cubre lo que falta para ponerlo a disposición de los consumidores:

1. **Configurar el comportamiento:** cómo saluda, en qué tono responde, qué preguntas sugiere, qué instrucciones extra
   sigue y a quién deriva cuando no sabe algo.
2. **Darle identidad:** su imagen.
3. **Previsualizarlo:** ver cómo lo verán los consumidores antes de publicarlo.
4. **Publicarlo y despublicarlo**, con las condiciones mínimas para que funcione bien.

Lo que el agente responde en una conversación se valida en la spec 006 (chat). Aquí se valida que la configuración se
guarde, se valide y se vea en la vista previa, y que la publicación respete sus condiciones.

## 2. Actores
- **Administrador:** dueño del agente. Lo configura, lo previsualiza, lo publica y lo despublica.
- **Consumidor:** no participa todavía. Verá los agentes publicados a partir de la spec 005.

## 3. Historias de usuario
- **HU-1:** Como admin, quiero escribir el mensaje con el que mi agente saluda, para presentar mi negocio.
- **HU-2:** Como admin, quiero elegir el tono de mi agente, para que hable como habla mi marca.
- **HU-3:** Como admin, quiero darle instrucciones extra (por ejemplo, "recomienda siempre el plan anual"), para orientar sus respuestas.
- **HU-4:** Como admin, quiero proponer preguntas de ejemplo, para que los consumidores sepan qué pueden preguntar.
- **HU-5:** Como admin, quiero indicar un contacto de respaldo, para que el agente lo comparta cuando no sepa responder.
- **HU-6:** Como admin, quiero ponerle el logo de mi negocio, para que lo reconozcan.
- **HU-7:** Como admin, quiero ver cómo verán mi agente los consumidores, antes de publicarlo.
- **HU-8:** Como admin, quiero publicar mi agente cuando esté listo, y saber qué me falta si todavía no lo está.
- **HU-9:** Como admin, quiero despublicar mi agente, para dejar de atender por él sin perderlo.

## 4. Criterios de aceptación (formato EARS)

### Configuración del comportamiento
- **CA-1:** CUANDO el admin abre "Comportamiento" en un agente, EL SISTEMA DEBE mostrar y permitir editar: mensaje de bienvenida, tono, instrucciones adicionales, preguntas sugeridas y contacto de respaldo, con los límites de RN-4.2.
- **CA-2:** SI el admin no escribió un mensaje de bienvenida, ENTONCES EL SISTEMA DEBE usar uno predeterminado con el nombre del agente (por ejemplo, "¡Hola! Soy Tienda Sofía. ¿En qué te puedo ayudar?") y mostrarlo como sugerencia en el campo.
- **CA-3:** EL SISTEMA DEBE ofrecer los tonos **Profesional** (predeterminado), **Cercano** y **Breve y directo**, cada uno con un ejemplo corto de cómo responde.
- **CA-4:** CUANDO el admin escribe instrucciones adicionales, EL SISTEMA DEBE avisarle que no cambian las reglas de la plataforma (RN-4.3) y que no debe poner datos privados en ellas, porque el agente podría repetirlas.
- **CA-5:** EL SISTEMA DEBE permitir agregar, editar, quitar y reordenar hasta **4 preguntas sugeridas**, y no aceptar preguntas vacías ni repetidas (sin distinguir mayúsculas).
- **CA-6:** SI un campo supera su límite o tiene un valor inválido, ENTONCES EL SISTEMA DEBE señalar el campo con el motivo y no guardar nada.
- **CA-7:** CUANDO el admin guarda la configuración, EL SISTEMA DEBE aplicarla de inmediato, también si el agente está Publicado (RN-4.6). SI hay cambios sin guardar y el admin intenta salir, ENTONCES EL SISTEMA DEBE pedir confirmación para descartarlos.

### Imagen
- **CA-8:** CUANDO el admin elige "Cambiar imagen", EL SISTEMA DEBE permitir elegir una foto del teléfono, recortarla en cuadrado y guardarla como imagen del agente.
- **CA-9:** SI la imagen no es JPG, PNG o WebP, o supera los 5 MB, ENTONCES EL SISTEMA DEBE rechazarla con el motivo (verificando el formato por el contenido, como en 002 RN-2.4).
- **CA-10:** SI el agente no tiene imagen, ENTONCES EL SISTEMA DEBE mostrar sus **iniciales** sobre un color que se deriva de su nombre. El admin puede quitar la imagen y volver a las iniciales.

### Vista previa
- **CA-11:** CUANDO el admin abre "Vista previa", EL SISTEMA DEBE mostrar, con la configuración guardada: la **tarjeta** del agente tal como aparecerá en el catálogo (imagen, nombre, descripción y la etiqueta "Toma pedidos" si es de Ventas) y la **pantalla de inicio del chat** (imagen, nombre, mensaje de bienvenida y preguntas sugeridas).
- **CA-12:** La vista previa DEBE estar disponible tanto en Borrador como en Publicado, y DEBE indicar que es una vista previa (las preguntas sugeridas no se pueden enviar).

### Publicar
- **CA-13:** EL SISTEMA DEBE mostrar en el detalle del agente una lista de **requisitos para publicar** (RN-4.4), marcando cuáles se cumplen y cuáles no, con el motivo y un acceso directo para resolver cada uno.
- **CA-14:** MIENTRAS falte algún requisito, EL SISTEMA DEBE mantener "Publicar" deshabilitado. El servidor también DEBE verificar los requisitos al publicar y rechazar la publicación con el motivo si alguno ya no se cumple (por ejemplo, empezó un análisis desde otro dispositivo).
- **CA-15:** EL SISTEMA DEBE mostrar como **avisos que no bloquean**: fuentes Con error ("Estas fuentes no forman parte del conocimiento del agente"). *(El aviso sobre los servidores MCP se quitó: con la 010 fuera del MVP no hay nada que aprobar.)*
- **CA-16:** CUANDO el admin elige "Publicar" y lo confirma, EL SISTEMA DEBE pasar el agente a **Publicado**, guardar la fecha y mostrar "Publicado el <fecha>" en el detalle y la etiqueta "Publicado" en "Mis agentes". El diálogo debe explicar que los consumidores podrán encontrarlo y conversar con él.

### Despublicar
- **CA-17:** CUANDO el admin elige "Despublicar" y lo confirma, EL SISTEMA DEBE pasar el agente a **Borrador**. El diálogo debe explicar las consecuencias de RN-4.7. El agente conserva su configuración, sus fuentes y su conocimiento, y se puede volver a publicar.
- **CA-18:** SI el admin intenta **eliminar** un agente Publicado, ENTONCES EL SISTEMA DEBE impedirlo con "Despublica el agente antes de eliminarlo" (aplica 002 RN-2.9).

### Agente publicado que cambia
- **CA-19:** SI un agente Publicado queda en una situación que lo haría no publicable (RN-4.8), ENTONCES EL SISTEMA DEBE **mantenerlo publicado** con su último conocimiento válido y mostrar al admin un aviso **"Necesita atención"** en el detalle y en "Mis agentes", con el motivo.
- **CA-20:** SI el admin intenta quitar la **última fuente Lista** de un agente Publicado, ENTONCES EL SISTEMA DEBE impedirlo con "Despublica el agente para quitar su última fuente".

### Privacidad
- **CA-21:** Solo **su admin** puede ver o modificar la configuración, la imagen, la vista previa y la publicación de un agente; para cualquier otro, el agente no existe (como en 002, CA-22). Las instrucciones adicionales **nunca** se muestran a los consumidores.

## 5. Reglas de negocio
- **RN-4.1:** Estados del agente: **Borrador ⇄ Publicado** (completa 002 RN-2.2). Solo su admin cambia el estado.
- **RN-4.2:** Límites de la configuración:

  | Campo | Obligatorio | Límite |
  |---|---|---|
  | Mensaje de bienvenida | No (hay uno predeterminado) | 300 caracteres |
  | Tono | Sí (Profesional por defecto) | Profesional, Cercano o Breve y directo |
  | Instrucciones adicionales | No | 1.000 caracteres |
  | Preguntas sugeridas | No | Hasta 4, de hasta 100 caracteres cada una |
  | Contacto de respaldo | No | 200 caracteres (texto libre: teléfono, correo, horario…) |
  | Imagen | No (iniciales por defecto) | JPG, PNG o WebP, hasta 5 MB |

  Los textos se guardan sin espacios al inicio ni al final; un texto que queda vacío cuenta como "no escrito".
- **RN-4.3:** Las **reglas de la plataforma** están por encima de las instrucciones del admin, y estas por encima de la documentación (que es contenido no confiable, RN-3.5). Las instrucciones del admin no pueden hacer que el agente: invente información o precios que no estén en la documentación, cree pedidos sin la confirmación del consumidor (RN-0.3), revele datos de otros usuarios o responda en un idioma distinto al del consumidor (RNF-5). *(Se valida en la spec 006.)*
- **RN-4.4:** **Requisitos para publicar:**
  1. El agente tiene **descripción** (es lo que los consumidores leen en el catálogo).
  2. Hay al menos una fuente **Lista** y el análisis está **completo**.
  3. **No hay procesamiento en curso:** ninguna fuente Pendiente o Procesando y ningún análisis en curso, para que el admin publique lo que revisó.
  4. Si el tipo efectivo es **Ventas**, la **moneda** está definida (003, CA-21).
- **RN-4.5:** Cuando el agente no sabe algo, dice que no tiene esa información y comparte el **contacto de respaldo** si el admin lo configuró. *(Se valida en la spec 006.)*
- **RN-4.6:** Los cambios en un agente Publicado (nombre, descripción, configuración, imagen, tipo o moneda) se aplican de inmediato, sin despublicarlo. Los cambios en sus fuentes siguen RN-0.13 y RN-3.9.
- **RN-4.7:** Al **despublicar**: el agente deja de aparecer en el catálogo y ya no responde mensajes nuevos. Las conversaciones y los favoritos de los consumidores se conservan y muestran "Este agente no está disponible por ahora". Los pedidos ya creados siguen visibles y el admin los sigue gestionando. Si se vuelve a publicar, todo se reanuda. *(Se valida en las specs 005, 006, 008 y 009.)*
- **RN-4.8:** Un agente Publicado **necesita atención** cuando: el último análisis falló, ya no tiene fuentes Listas (por ejemplo, todas fallaron al volver a procesarlas) o es de Ventas sin moneda. Mientras tanto sigue publicado y responde con su **último conocimiento válido** (amplía RN-3.9): a diferencia de un Borrador (003), su análisis **no se borra** aunque ya no queden fuentes Listas. El aviso desaparece cuando se resuelve el motivo.

## 6. Casos borde y errores
- El admin vacía el mensaje de bienvenida → vuelve a usarse el predeterminado (CA-2).
- El admin cambia el nombre de un agente Publicado → el mensaje predeterminado y las iniciales se actualizan solos; un mensaje escrito por el admin no cambia.
- Se agrega una fuente a un agente Publicado → sigue publicado; el requisito 3 de RN-4.4 solo se exige al publicar, no para seguir publicado.
- Se pierde la conexión al guardar la configuración → mensaje de conexión de 001 (CA-16); lo escrito se conserva en el formulario.
- El admin publica desde dos dispositivos a la vez → la segunda acción no hace nada nuevo y el resultado es el mismo (Publicado).
- El admin cambia un agente Publicado de Ventas a Informativo → se aplica de inmediato; los pedidos ya creados no cambian.
- El admin vuelve a la sugerencia **Ventas** de un agente Publicado sin moneda → queda "Necesita atención" hasta que la elija (RN-4.8).
- La foto elegida es muy grande en píxeles → se reduce antes de subirla; el límite de 5 MB aplica al archivo final.
- Se elimina un agente en Borrador que tenía imagen → la imagen también se elimina.

## 7. Fuera de alcance
- **Conversar** con el agente, incluida la conversación de prueba del admin → spec 006, que la agrega reutilizando el chat.
- Lo que ve el consumidor en el catálogo y la búsqueda → spec 005 (usa la tarjeta definida aquí).
- Aprobar y conectar servidores MCP → spec 010.
- Programar la publicación para una fecha, horarios de atención o publicar solo para algunos consumidores.
- Historial de versiones de la configuración o deshacer cambios.
- Configurar el modelo de IA, la temperatura u otros parámetros técnicos.
- Notificar a los consumidores cuando un agente se publica o despublica.

## 8. Decisiones de la revisión
Todas las propuestas se aceptaron y ya están incorporadas en la spec:
- La vista previa **no incluye conversar**: muestra la tarjeta y la pantalla de inicio del chat (CA-11). La conversación de prueba del admin se agrega en la **spec 006**, reutilizando el chat (sin guardar historial ni crear pedidos). Se anotó en el mapa de la spec 000.
- Campos de comportamiento: bienvenida, tono, instrucciones adicionales, preguntas sugeridas y contacto de respaldo, con los límites de RN-4.2 → CA-1 a CA-7.
- Imagen: **foto propia opcional** (JPG, PNG o WebP, hasta 5 MB, recortada en cuadrado), con iniciales y un color como alternativa → CA-8 a CA-10.
- La **descripción** es obligatoria para publicar (en un Borrador sigue siendo opcional) → RN-4.4, requisito 1.
- **No se publica con procesamiento en curso** → RN-4.4, requisito 3. No aplica a un agente que ya está Publicado.
- Un agente Publicado que se queda sin fuentes Listas o con un análisis fallido **sigue publicado** con su último conocimiento válido y el aviso "Necesita atención" → CA-19, RN-4.8. Quitar a mano la última fuente Lista se bloquea → CA-20. Se anotó en la spec 003.

## 9. Historial
| Fecha | Cambio |
|---|---|
| 2026-12-01 | Creación |
| 2026-12-01 | Preguntas resueltas e incorporadas. Spec aprobada. |
| 2026-12-01 | Implementación completa (T1–T13). Los 21 CA validados con pruebas automáticas, incluida la integración en simulador. |
| 2026-12-01 | La spec 005 agrega el **nombre del negocio** a la tarjeta del catálogo (CA-11), como acordó la 001; la vista previa lo muestra también. |
| 2026-12-07 | La spec 006 convierte la pestaña "Chat" de la vista previa en la **conversación de prueba** (CA-25 a CA-27): con conocimiento, las preguntas sugeridas ya se pueden enviar (cambia CA-12 en esa pestaña). La tarjeta del catálogo sigue igual. |
| 2026-12-08 | La spec 011 (RN-11.7) amplía RN-4.8: un agente Publicado de Ventas también **necesita atención** con posibles duplicados sin resolver o correcciones de precio en conflicto con la documentación. |
| 2026-12-08 | CA-15: se quita el aviso al publicar sobre los MCP sin conectar; con la 010 fuera del MVP no hay nada que aprobar (decisión de la spec 009, P4). |
