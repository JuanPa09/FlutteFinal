import 'package:flutter/material.dart';

import '../../presentation/agent_identity.dart';

/// Imagen del agente o, si no hay, sus iniciales sobre un color derivado del nombre
/// (spec 004, CA-10). Solo presenta: quien la usa decide de dónde sale la imagen.
class AgentAvatar extends StatelessWidget {
  const AgentAvatar({
    required this.name,
    this.image,
    this.size = 48,
    super.key,
  });

  final String name;

  /// null = iniciales. Si la imagen no se puede mostrar, también se usan las iniciales.
  final ImageProvider? image;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = _Initials(name: name, size: size);
    return Semantics(
      label: 'Imagen de $name',
      image: true,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: ClipOval(
          child: switch (image) {
            null => initials,
            final image => Image(
              image: image,
              width: size,
              height: size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => initials,
            ),
          },
        ),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: avatarColorOf(name),
    child: Center(
      child: Text(
        initialsOf(name),
        maxLines: 1,
        // El tamaño sigue al del círculo y no al ajuste de letra del sistema:
        // las iniciales siempre caben.
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.4,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
