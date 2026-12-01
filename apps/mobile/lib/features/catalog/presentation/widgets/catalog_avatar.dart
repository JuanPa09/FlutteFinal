import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/no_retry.dart';
import '../../../../core/widgets/agent/agent_avatar.dart';
import '../providers/catalog_usecase_providers.dart';

/// Imagen de un agente Publicado (RN-5.5). La clave incluye la versión: una imagen
/// nueva es otra clave. Se conserva en memoria mientras la app está abierta.
final catalogAvatarProvider = FutureProvider.autoDispose
    .family<Uint8List, ({String agentId, String version})>(retry: noRetry, (
      ref,
      key,
    ) async {
      final bytes = await ref.watch(getCatalogAvatarProvider)(key.agentId);
      ref.keepAlive();
      return bytes;
    });

/// [AgentAvatar] con la imagen del servidor; iniciales mientras carga, si falla o si no hay.
class CatalogAvatar extends ConsumerWidget {
  const CatalogAvatar({
    required this.agentId,
    required this.name,
    required this.avatarVersion,
    this.size = 56,
    super.key,
  });

  final String agentId;
  final String name;
  final String? avatarVersion;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = avatarVersion;
    final bytes = version == null
        ? null
        : ref
              .watch(
                catalogAvatarProvider((agentId: agentId, version: version)),
              )
              .value;
    return AgentAvatar(
      name: name,
      size: size,
      image: bytes == null ? null : MemoryImage(bytes),
    );
  }
}
