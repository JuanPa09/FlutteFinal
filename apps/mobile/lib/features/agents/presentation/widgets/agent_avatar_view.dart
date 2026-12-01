import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/no_retry.dart';
import '../../../../core/widgets/agent/agent_avatar.dart';
import '../providers/agents_usecase_providers.dart';

/// Imagen de un agente del admin, descargada del servidor (plan 004 §7.2).
///
/// La clave incluye la versión: una imagen nueva es otra clave y la anterior deja de
/// usarse. Se conserva en memoria mientras la app está abierta (≈ 30 KB cada una).
final agentAvatarProvider = FutureProvider.autoDispose
    .family<Uint8List, ({String agentId, String version})>(retry: noRetry, (
      ref,
      key,
    ) async {
      final bytes = await ref.watch(getAgentAvatarProvider)(key.agentId);
      ref.keepAlive();
      return bytes;
    });

/// [AgentAvatar] con la imagen del servidor. Mientras carga, si falla o si no hay
/// imagen, muestra las iniciales (CA-10).
class AgentAvatarView extends ConsumerWidget {
  const AgentAvatarView({
    required this.agentId,
    required this.name,
    required this.avatarVersion,
    this.size = 48,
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
              .watch(agentAvatarProvider((agentId: agentId, version: version)))
              .value;
    return AgentAvatar(
      name: name,
      size: size,
      image: bytes == null ? null : MemoryImage(bytes),
    );
  }
}
