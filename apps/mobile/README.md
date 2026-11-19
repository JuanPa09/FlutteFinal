# DocAgents — app móvil

App Flutter (Android + iOS). Las reglas de arquitectura están en `/CLAUDE.md` §4
y las instrucciones para ejecutarla, en el README de la raíz.

## Código generado

Los modelos usan `freezed` / `json_serializable`. Los archivos `*.freezed.dart` y `*.g.dart`
**se versionan**, así que el proyecto compila sin pasos extra. Cada vez que cambies un modelo, regenera:

```bash
dart run build_runner build -d      # una vez
dart run build_runner watch -d      # mientras desarrollas
```
