# Spec 001 — Autenticación y registro

- **Estado:** Aprobada · **Implementada y validada** ([validation.md](./validation.md))
- **Depende de:** 000 (Aprobada)
- **Última actualización:** 2026-11-30

> Esta spec describe QUÉ y POR QUÉ. No menciona tecnologías, librerías ni endpoints. Eso va en `plan.md`.

## 1. Contexto y objetivo
DocAgents tiene dos tipos de usuario con experiencias distintas: administradores (crean agentes) y consumidores
(conversan con ellos). Esta feature permite crear una cuenta eligiendo el rol, iniciar sesión, mantener la sesión
abierta entre usos y cerrarla. Al entrar, cada usuario llega a la zona de la app que corresponde a su rol.

## 2. Actores
- **Visitante:** persona sin sesión. Puede registrarse o iniciar sesión.
- **Administrador:** usuario con rol admin. Al entrar llega al panel de administración.
- **Consumidor:** usuario con rol consumidor. Al entrar llega al catálogo de agentes.

## 3. Historias de usuario
- **HU-1:** Como visitante, quiero crear una cuenta eligiendo si soy administrador o consumidor, para usar la app según mi necesidad.
- **HU-2:** Como usuario registrado, quiero iniciar sesión con mi usuario y contraseña, para acceder a mi información.
- **HU-3:** Como usuario, quiero que la app recuerde mi sesión, para no escribir mis credenciales cada vez que la abro.
- **HU-4:** Como usuario, quiero cerrar sesión, para que nadie más use mi cuenta en este dispositivo.
- **HU-5:** Como usuario, quiero llegar directamente a la zona de mi rol, para no ver opciones que no me corresponden.

## 4. Criterios de aceptación (formato EARS)

### Registro
- **CA-1:** CUANDO el visitante abre el registro, EL SISTEMA DEBE pedir: nombre completo, correo electrónico, contraseña, confirmación de contraseña y rol (Administrador o Consumidor).
- **CA-2:** SI el rol elegido es Administrador, ENTONCES EL SISTEMA DEBE pedir además el **nombre del negocio** (obligatorio).
- **CA-3:** CUANDO el visitante envía el formulario con datos válidos, EL SISTEMA DEBE crear la cuenta, iniciar sesión automáticamente y llevarlo a la zona de su rol (CA-13).
- **CA-4:** SI el correo ya está registrado, ENTONCES EL SISTEMA DEBE mostrar "Ya existe una cuenta con este correo" y no crear la cuenta.
- **CA-5:** SI algún campo no cumple RN-1.2 a RN-1.4, ENTONCES EL SISTEMA DEBE mostrar el error junto al campo correspondiente **antes** de enviar el formulario.
- **CA-6:** MIENTRAS se procesa el envío, EL SISTEMA DEBE mostrar un indicador de carga y evitar envíos duplicados.

### Inicio de sesión
- **CA-7:** CUANDO el usuario envía correo y contraseña correctos, EL SISTEMA DEBE iniciar sesión y llevarlo a la zona de su rol (CA-13).
- **CA-8:** SI el correo o la contraseña son incorrectos, ENTONCES EL SISTEMA DEBE mostrar "Correo o contraseña incorrectos", sin indicar cuál de los dos falló.
- **CA-9:** SI una cuenta acumula 5 intentos fallidos seguidos, ENTONCES EL SISTEMA DEBE bloquear el inicio de sesión de esa cuenta durante 15 minutos y avisar al usuario cuánto falta.
- **CA-10:** MIENTRAS se valida el inicio de sesión, EL SISTEMA DEBE mostrar un indicador de carga y evitar envíos duplicados.

### Sesión
- **CA-11:** CUANDO un usuario con sesión activa abre la app, EL SISTEMA DEBE llevarlo a la zona de su rol sin pedir credenciales.
- **CA-12:** SI la sesión expiró (RN-1.6) o dejó de ser válida, ENTONCES EL SISTEMA DEBE llevar al usuario al inicio de sesión con el mensaje "Tu sesión expiró, vuelve a iniciar sesión".
- **CA-13:** CUANDO un usuario entra a la app, EL SISTEMA DEBE llevar al **administrador** al panel de administración y al **consumidor** al catálogo de agentes.
- **CA-14:** SI un usuario intenta acceder a una pantalla de otro rol, ENTONCES EL SISTEMA DEBE impedirlo y llevarlo a la zona de su rol. Esta regla aplica tanto en la app como en el servidor.
- **CA-15:** CUANDO el usuario elige "Cerrar sesión" y lo confirma, EL SISTEMA DEBE invalidar la sesión, borrar sus datos de sesión del dispositivo y mostrar el inicio de sesión.

### Errores generales
- **CA-16:** SI no hay conexión a internet o el servidor no responde, ENTONCES EL SISTEMA DEBE mostrar "No pudimos conectarnos. Revisa tu conexión e inténtalo de nuevo" y conservar los datos escritos en el formulario.

## 5. Reglas de negocio
- **RN-1.1:** El **correo electrónico** es el usuario de la cuenta. Es único y no distingue mayúsculas de minúsculas (`Ana@x.com` y `ana@x.com` son la misma cuenta).
- **RN-1.2:** La contraseña tiene mínimo 8 caracteres e incluye al menos una letra y un número. La confirmación debe coincidir.
- **RN-1.3:** El nombre completo tiene entre 2 y 80 caracteres.
- **RN-1.4:** El nombre del negocio (solo admin) tiene entre 2 y 80 caracteres.
- **RN-1.5:** El rol se elige al registrarse y **no se puede cambiar** después (MVP).
- **RN-1.6:** La sesión se mantiene mientras el usuario use la app y expira tras **30 días sin uso**.
- **RN-1.7:** Las contraseñas nunca se guardan ni se muestran en texto plano, ni siquiera a los administradores del sistema.
- **RN-1.8:** Cualquier visitante puede registrarse como Administrador (sin aprobación previa en el MVP).

## 6. Casos borde y errores
- El correo tiene espacios al inicio o al final → se eliminan antes de validar.
- El usuario cierra la app a mitad del registro → no se crea nada. Al volver, el formulario está vacío.
- La contraseña se muestra oculta por defecto, con opción de verla mientras se escribe.
- El usuario toca "Atrás" en la pantalla principal de su rol → la app no vuelve al login (se sale de la app).
- La sesión expira mientras el usuario usa la app → se aplica CA-12 en la siguiente acción que requiera el servidor.

## 7. Fuera de alcance
- Recuperación de contraseña, verificación del correo e inicio de sesión con Google, Apple u otros.
- Editar perfil, cambiar contraseña o eliminar la cuenta.
- Cambiar de rol o tener ambos roles en una misma cuenta.
- Aprobación de administradores por parte de un superadmin.
- Biometría (huella o Face ID).

## 8. Decisiones de la revisión
Todas las preguntas abiertas se resolvieron y quedaron incorporadas en la spec:
- El usuario de la cuenta es el **correo** → RN-1.1.
- Se pide el **nombre del negocio** al admin, y es el nombre que verán los consumidores junto a sus agentes → CA-2, RN-1.4.
- Cualquiera puede registrarse como admin en el MVP → RN-1.8 (riesgo aceptado; en producción habría que aprobarlos).
- Bloqueo: 5 intentos fallidos, 15 minutos → CA-9. Sesión: 30 días sin uso → RN-1.6.
- **RN-1.9:** Mientras no existan las features 002 y 005, el panel del admin y el catálogo del consumidor son **pantallas de bienvenida** con el nombre del usuario (y del negocio, si es admin) y el botón "Cerrar sesión".

## 9. Historial
| Fecha | Cambio |
|---|---|
| 2026-11-19 | Creación |
| 2026-11-19 | Preguntas resueltas (RN-1.9 agregada). Spec aprobada. |
| 2026-11-30 | Implementación completa (T1–T19). Los 16 CA validados con pruebas automáticas, incluida la integración en simulador. |
