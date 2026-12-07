# ADR-0007 — Imágenes de agentes: re-codificadas y servidas por el backend

- **Estado:** Aceptado
- **Fecha:** 2026-12-01
- **Origen:** spec 004 (CA-8 a CA-10: el admin sube el logo de su negocio)

## Contexto
La imagen del agente es la primera que sube un usuario a DocAgents, y la verán otras personas: hoy solo su admin y, desde la
spec 005, cualquier consumidor. Una foto tomada con el teléfono puede traer:
- **metadatos privados**, como la ubicación GPS o el modelo del teléfono;
- **archivos maliciosos o desproporcionados**: imágenes que se hacen enormes al decodificarlas o formatos que no corresponden a su extensión;
- **tamaños innecesarios**, de varios MB y miles de píxeles, para un ícono que se muestra a 48–96 px.

Además, el almacenamiento actual (`FileStorage`, plan 002) no sirve archivos por HTTP (RN-2.7).

## Decisión
1. **Re-codificar siempre en el servidor** con [`sharp`](https://sharp.pixelplumbing.com/) (libvips):
   - se acepta JPG, PNG o WebP de hasta 5 MB, verificando el formato por la firma del archivo;
   - se decodifica con un límite de píxeles (`limitInputPixels`), se corrige la orientación EXIF y se recorta en un
     cuadrado de **512 × 512**;
   - se guarda como **WebP**, sin metadatos (sharp no los copia si no se le pide);
   - nunca se guarda ni se sirve el archivo original.
2. **Se guarda en `FileStorage`** bajo `agents/{agentId}/avatar-{versión}.webp`. Así se borra junto con el agente sin código extra, y dos subidas simultáneas no pueden dejar desalineados el archivo y la versión guardada: la imagen anterior se borra cuando la nueva ya es la vigente.
3. **El backend sirve la imagen** por un endpoint propio, con autorización:
   - en la spec 004, solo su admin;
   - desde la spec 005 (RN-5.5), también cualquier consumidor con sesión, si el agente está Publicado; si no, 404
     como si no existiera.

   La respuesta lleva `ETag` y `Cache-Control: private`. El agente expone un `avatarVersion` (hash corto del contenido) y
   la app lo usa como clave de caché: cuando cambia, sabe que hay que pedir la imagen otra vez.
4. **La app recorta y reduce antes de subir** (`image_picker` + `image_cropper`). Es una comodidad: sube menos datos y el
   admin elige el encuadre. La seguridad no depende de la app.

## Alternativas consideradas
- **Guardar el original y redimensionar en la app:** no protege contra metadatos ni archivos maliciosos subidos con
  otro cliente.
- **Servicio externo de imágenes o CDN** (S3 + CloudFront, Cloudinary): suma credenciales e infraestructura que el MVP no
  necesita. Si hiciera falta, se cambiaría la implementación de `FileStorage` y el endpoint, no la app.
- **Íconos predefinidos sin subir imágenes:** se descartó en la revisión de la spec 004; los negocios quieren su logo.
- **Decodificar con una librería en JavaScript puro** (por ejemplo, `jimp`): sin binarios nativos, pero bastante más
  lenta y con menos formatos. `sharp` publica binarios precompilados para macOS, Linux y Windows.

## Consecuencias
- Se suma una dependencia nativa (`sharp`) al backend. Sus binarios se instalan con npm y no requieren compilar.
- Una imagen pesa unos 20–60 KB, sin importar lo que subió el admin.
- La spec 005 debe ampliar la autorización del endpoint, no crear otro.
