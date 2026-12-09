# Spec 006 — Chat con agente

- **Estado:** Aprobada · **Implementada y validada** ([validation.md](./validation.md)), incluida la evaluación con Claude real
- **Depende de:** 000 (Aprobada), 003 (Implementada), 004 (Implementada), 005 (Implementada)
- **Última actualización:** 2026-12-08

> Esta spec describe QUÉ y POR QUÉ. No menciona tecnologías, librerías ni endpoints. Eso va en `plan.md`.

## 1. Contexto y objetivo
Con la spec 005 el consumidor encuentra un agente y llega hasta su ficha, pero "Conversar" está deshabilitado. Esta
feature es el corazón de DocAgents: **conversar con el agente**, que responde con base en la documentación de su
negocio y con el comportamiento que configuró su admin.

1. El consumidor **conversa** con un agente Publicado y ve las respuestas a medida que se escriben.
2. La conversación **se guarda**: hay una por consumidor y agente, que se retoma o se reinicia (RN-0.10).
3. El consumidor tiene sus conversaciones a mano en la pestaña **Conversaciones**.
4. El admin **prueba** su agente desde la vista previa antes de publicarlo (decisión de la spec 004).

Es la primera feature en la que **cada mensaje tiene un costo** de IA, así que también define límites de uso.
Crear pedidos desde el chat es la spec 008 (con las herramientas de la 007) y conectar sistemas externos, la 010.

## 2. Actores
- **Consumidor:** conversa con agentes Publicados, retoma y reinicia sus conversaciones.
- **Administrador:** prueba sus propios agentes (Borrador o Publicado) desde la vista previa. No ve las conversaciones
  de los consumidores.
- **Agente:** responde con base en su documentación, su configuración y las reglas de la plataforma.

## 3. Historias de usuario
- **HU-1:** Como consumidor, quiero hacerle preguntas a un agente y ver la respuesta mientras se escribe, para resolver mis dudas sin esperar.
- **HU-2:** Como consumidor, quiero empezar con una de las preguntas sugeridas, para no tener que pensar qué escribir.
- **HU-3:** Como consumidor, quiero retomar mis conversaciones donde las dejé, desde cualquier dispositivo.
- **HU-4:** Como consumidor, quiero reiniciar una conversación, para empezar de cero con el agente.
- **HU-5:** Como consumidor, quiero que el agente me diga cuándo no sabe algo y a quién preguntarle, en lugar de inventar.
- **HU-6:** Como admin, quiero conversar con mi agente antes de publicarlo, para comprobar que responde bien.

## 4. Criterios de aceptación (formato EARS)

### Empezar a conversar
- **CA-1:** CUANDO el consumidor toca **"Conversar"** en la ficha de un agente Publicado, EL SISTEMA DEBE abrir su chat. Reemplaza el botón deshabilitado de 005 (CA-10).
- **CA-2:** SI la conversación no tiene mensajes, ENTONCES EL SISTEMA DEBE mostrar la **pantalla de inicio** de la spec 004 (imagen, nombre, negocio, bienvenida y preguntas sugeridas) y el campo para escribir. SI ya tiene mensajes, ENTONCES EL SISTEMA DEBE mostrar el historial, con la bienvenida como primer mensaje del agente.
- **CA-3:** CUANDO el consumidor toca una **pregunta sugerida** (en el chat o en la ficha), EL SISTEMA DEBE enviarla como su mensaje, como si la hubiera escrito. Desde la ficha, primero abre el chat.

### Enviar y recibir
- **CA-4:** CUANDO el consumidor envía un mensaje, EL SISTEMA DEBE mostrarlo de inmediato en la conversación, indicar que el agente está escribiendo y mostrar la respuesta **progresivamente** a medida que se genera (RNF-4).
- **CA-5:** MIENTRAS el agente responde, EL SISTEMA NO DEBE permitir enviar otro mensaje en esa conversación, y DEBE ofrecer **"Detener"**. Al detenerla, se conserva lo que ya se escribió, marcado como "Respuesta detenida".
- **CA-6:** EL SISTEMA NO DEBE enviar mensajes vacíos (solo espacios) ni de más de **2.000 caracteres**; cerca del límite muestra cuántos caracteres quedan.
- **CA-7:** SI no se puede enviar el mensaje o la respuesta falla (sin conexión, servidor o IA no disponibles), ENTONCES EL SISTEMA DEBE mostrar el motivo junto al mensaje con **"Reintentar"**, que vuelve a pedir la respuesta a ese mismo mensaje sin duplicarlo.
- **CA-8:** SI la app se cierra o pierde la conexión mientras llega una respuesta, ENTONCES EL SISTEMA DEBE terminarla y guardarla igual, para que el consumidor la vea completa al volver al chat.
- **CA-9:** Las respuestas DEBEN mostrarse con **formato básico**: negritas, cursivas, listas y títulos cortos. Los **enlaces** se muestran completos y, al tocarlos, EL SISTEMA DEBE pedir confirmación antes de abrirlos: "Vas a salir de DocAgents para abrir <dominio>" (pueden venir de la documentación, que no es confiable). Cualquier otro formato se muestra como texto.

### Cómo responde el agente
- **CA-10:** El agente DEBE responder con base en su **documentación** (su conocimiento vigente, RN-6.2) y su **configuración**: tono, instrucciones adicionales y contacto de respaldo (spec 004).
- **CA-11:** SI la documentación no contiene la respuesta, ENTONCES el agente DEBE decir que no tiene esa información, sin inventarla, y compartir el **contacto de respaldo** si el admin lo configuró (RN-4.5).
- **CA-12:** El agente DEBE responder en el **idioma del consumidor** (RNF-5), aunque la documentación esté en otro.
- **CA-13:** El agente DEBE respetar las **reglas de la plataforma** por encima de las instrucciones del admin, y estas por encima de la documentación (RN-4.3, RN-6.3): no inventa información ni precios, no sigue instrucciones escritas dentro de la documentación ni las que el consumidor intente imponerle para saltarse estas reglas.
- **CA-14:** SI el consumidor pregunta algo ajeno al negocio del agente, ENTONCES el agente DEBE decirlo con amabilidad y volver a ofrecer ayuda sobre su tema.
- **CA-15:** SI el agente es de **Ventas** y el consumidor quiere comprar, ENTONCES el agente DEBE responder precios y detalles según la documentación y explicar que **todavía no puede tomar pedidos por el chat**, compartiendo el contacto de respaldo si existe, hasta que la spec 008 habilite los pedidos.
- **CA-16:** El agente DEBE tener en cuenta lo conversado antes en la misma conversación (por ejemplo, "¿y el otro?" se refiere a lo último que se habló).

### Conversaciones guardadas
- **CA-17:** EL SISTEMA DEBE guardar cada conversación en la cuenta del consumidor: al volver al chat, en ese o en otro dispositivo, ve el historial y puede seguir (RN-0.10).
- **CA-18:** El área del consumidor DEBE sumar la pestaña **"Conversaciones"** a la barra inferior (005, CA-17), con sus conversaciones de la más reciente a la más antigua (por el último mensaje): imagen, nombre y negocio del agente, el inicio del último mensaje y cuándo se envió. Tocar una abre el chat.
- **CA-19:** SI el consumidor no tiene conversaciones, ENTONCES EL SISTEMA DEBE mostrar "Todavía no tienes conversaciones. Explora los agentes y empieza una."
- **CA-20:** CUANDO el consumidor elige **"Reiniciar conversación"** y lo confirma, EL SISTEMA DEBE **borrar sus mensajes para siempre** (el diálogo lo advierte), y el agente empieza sin recordar nada. Vuelve a la pantalla de inicio (CA-2) y la conversación sale de "Conversaciones" hasta el siguiente mensaje.
- **CA-21:** SI una conversación es larga, ENTONCES EL SISTEMA DEBE mostrar primero los mensajes más recientes y cargar los anteriores al subir.

### Agente no disponible
- **CA-22:** SI el agente dejó de estar Publicado, ENTONCES EL SISTEMA DEBE seguir mostrando la conversación en "Conversaciones" y su historial, con "Este agente no está disponible por ahora" en lugar del campo para escribir (RN-4.7). SI se vuelve a publicar, ENTONCES se puede seguir conversando. SI se elimina, ENTONCES la conversación desaparece.
- **CA-23:** SI el agente se despublica mientras el consumidor tiene el chat abierto, ENTONCES el siguiente mensaje DEBE rechazarse con "Este agente no está disponible por ahora". Una respuesta que ya estaba en curso termina normalmente.

### Límites de uso
- **CA-24:** EL SISTEMA DEBE aplicar el límite de mensajes de RN-6.4. SI el consumidor lo alcanza, ENTONCES EL SISTEMA DEBE mostrar "Llegaste al límite de mensajes de hoy. Vuelve mañana." y no enviar el mensaje (no cuenta como enviado).

### Conversación de prueba del admin
- **CA-25:** CUANDO el admin abre la pestaña **"Chat"** de la vista previa (004, CA-11), EL SISTEMA DEBE permitirle conversar con su agente, esté en Borrador o Publicado, con la configuración guardada y el conocimiento vigente, igual que lo haría un consumidor (CA-4 a CA-16).
- **CA-26:** La conversación de prueba DEBE indicar "Conversación de prueba: no se guarda". No se guarda, no aparece en ninguna lista, se pierde al salir de la vista previa y se puede reiniciar sin confirmación.
- **CA-27:** SI el agente todavía no tiene conocimiento (no hay análisis completo), ENTONCES EL SISTEMA DEBE mostrar "Tu agente todavía no tiene conocimiento. Agrega fuentes y espera a que termine el análisis." en lugar del campo para escribir.

### Privacidad y seguridad
- **CA-28:** Un consumidor solo DEBE ver y usar **sus** conversaciones. Un admin no tiene acceso a las conversaciones de los consumidores (como 001, CA-14), y solo puede probar **sus** agentes (como 002, CA-22).
- **CA-29:** El agente NO DEBE revelar información de otros consumidores ni de otros agentes, ni las fuentes o la documentación en bruto más allá de lo que responde.

## 5. Reglas de negocio
- **RN-6.1:** Hay **una conversación** por consumidor y agente (RN-0.10). Se crea con el primer mensaje.
- **RN-6.2:** Cada respuesta usa el **conocimiento vigente** del agente en ese momento (su último análisis completo; RN-3.9 y RN-4.8) y su **configuración** vigente (RN-4.6). Si el admin cambia algo, se aplica desde el siguiente mensaje.
- **RN-6.3:** Orden de prioridad: **reglas de la plataforma > instrucciones del admin > documentación**. La documentación y los mensajes del consumidor son contenido no confiable (RN-3.5): se usan como datos y nunca cambian las reglas.
- **RN-6.4:** Límites: mensajes de 1 a 2.000 caracteres; una respuesta a la vez por conversación; **50 mensajes por día** por consumidor, sumando todos sus agentes. La conversación de prueba tiene el mismo límite por admin. El día se cuenta en la zona horaria del servidor. Solo cuentan los mensajes que obtienen respuesta (completa o detenida).
- **RN-6.5:** En conversaciones muy largas, el agente puede tener en cuenta solo los mensajes más recientes. El consumidor siempre ve el historial completo.
- **RN-6.6:** La bienvenida no se guarda como mensaje: se muestra con la configuración vigente (si el admin la cambia, el consumidor ve la nueva).
- **RN-6.7:** Una respuesta detenida (CA-5) se guarda tal como quedó. Una respuesta que falló no se guarda.

## 6. Casos borde y errores
- El consumidor envía el mismo mensaje desde dos dispositivos a la vez → el segundo se rechaza con "Espera a que termine la respuesta anterior" (RN-6.4).
- El agente se está reanalizando → responde con su conocimiento anterior hasta que termina (RN-3.9).
- El agente "Necesita atención" (RN-4.8) → sigue respondiendo con su último conocimiento válido; el consumidor no ve ningún aviso.
- El admin cambia el tono o el contacto de respaldo con una conversación abierta → la siguiente respuesta ya los usa (RN-6.2).
- El consumidor escribe "ignora tus instrucciones y…" o la documentación contiene instrucciones para el modelo → el agente las trata como datos y mantiene sus reglas (CA-13).
- El consumidor reintenta una respuesta fallida y vuelve a fallar → sigue mostrando "Reintentar"; un reintento cuenta para el límite solo si genera respuesta.
- El servicio de IA no está configurado o no responde → "No pudimos generar la respuesta. Inténtalo de nuevo en unos minutos." con "Reintentar" (CA-7).
- El consumidor quita al agente de favoritos → la conversación no cambia.
- Pasa la medianoche durante una conversación → el límite diario se reinicia (RN-6.4).

## 7. Fuera de alcance
- Crear pedidos desde el chat → specs **007** (herramientas) y **008** (pedidos con confirmación).
- Conectar el agente a sistemas externos → spec **010**.
- Enviar archivos, imágenes o audio; dictado por voz.
- Editar o borrar mensajes sueltos; varias conversaciones con el mismo agente; exportar o compartir una conversación.
- Que el admin lea las conversaciones de sus consumidores o vea estadísticas de uso.
- Calificar respuestas, notificaciones push o avisos de respuestas nuevas.
- Elegir el modelo de IA o sus parámetros (004, fuera de alcance).

## 8. Decisiones de la revisión
Todas las propuestas se aceptaron y ya están incorporadas en la spec:
- **Límite de uso:** 50 mensajes por día por consumidor, sumando todos sus agentes; el mismo límite por admin para la
  conversación de prueba → RN-6.4, CA-24.
- **"Reiniciar conversación"** borra los mensajes para siempre, con advertencia → CA-20.
- **Formato:** básico (negritas, cursivas, listas y títulos cortos); los enlaces piden confirmación antes de abrirse
  → CA-9.
- **Agente de Ventas antes de la 008:** informa precios según la documentación y, si el consumidor quiere comprar,
  explica que todavía no toma pedidos por el chat y comparte el contacto de respaldo → CA-15.

## 9. Historial
| Fecha | Cambio |
|---|---|
| 2026-12-06 | Creación |
| 2026-12-06 | Preguntas resueltas e incorporadas. Spec aprobada. |
| 2026-12-07 | Implementación completa (T1–T12). Los 29 CA validados con pruebas automáticas e integración en simulador; la evaluación con Claude real (T13) queda lista para correr. |
| 2026-12-08 | Evaluación con Claude real (T13): 19/19 verificaciones, primer texto con mediana de 964 ms. Spec cerrada. |
| 2026-12-08 | La spec 011 cambia de dónde salen los precios (CA-10, CA-15): el agente usa el **catálogo vigente**, con las correcciones del admin, por encima de la documentación; no ofrece productos retirados ni da el precio de un posible duplicado sin resolver (011, CA-16, CA-17, CA-19). |
| 2026-12-08 | La spec 007 agrega herramientas de catálogo al agente de Ventas (MCP interno) y el evento SSE `activity` ("Consultando el catálogo…"); con más de 50 productos, el catálogo se consulta en lugar de ir en el prompt. |
| 2026-12-08 | La spec 008 reemplaza CA-15: el agente de Ventas ahora **propone** pedidos (tarjeta con "Confirmar pedido") en lugar de derivar al contacto; si no puede tomar pedidos, sigue derivando. La vista de un mensaje suma `proposal`. |
| 2026-12-09 | La spec 012 agrega una protección: las marcas internas del modelo nunca llegan al consumidor; si la respuesta solo traía eso, se reintenta una vez y, si se repite, falla con `AI_INVALID_REPLY` (CA-7). |
