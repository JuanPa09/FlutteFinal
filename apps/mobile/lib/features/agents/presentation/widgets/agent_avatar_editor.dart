import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../data/agents_data_providers.dart';
import '../../domain/entities/agent.dart';
import '../agent_messages.dart';
import '../controllers/agent_detail_controller.dart';
import 'agent_avatar_view.dart';

enum _AvatarAction { change, remove }

/// Imagen del agente en su detalle: al tocarla se puede cambiar o quitar
/// (spec 004, CA-8 a CA-10).
class AgentAvatarEditor extends ConsumerStatefulWidget {
  const AgentAvatarEditor({required this.agent, this.size = 72, super.key});

  final AgentDetail agent;
  final double size;

  @override
  ConsumerState<AgentAvatarEditor> createState() => _AgentAvatarEditorState();
}

class _AgentAvatarEditorState extends ConsumerState<AgentAvatarEditor> {
  bool _busy = false;

  AgentDetailController get _controller =>
      ref.read(agentDetailProvider(widget.agent.id).notifier);

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openMenu() async {
    final hasImage = widget.agent.avatarVersion != null;
    final action = await showModalBottomSheet<_AvatarAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Cambiar imagen'),
              subtitle: const Text('JPG, PNG o WebP de hasta 5 MB'),
              onTap: () => Navigator.of(context).pop(_AvatarAction.change),
            ),
            if (hasImage)
              ListTile(
                leading: const Icon(Icons.hide_image_outlined),
                title: const Text('Quitar imagen'),
                subtitle: const Text('Se mostrarán las iniciales del agente'),
                onTap: () => Navigator.of(context).pop(_AvatarAction.remove),
              ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case _AvatarAction.change:
        await _change();
      case _AvatarAction.remove:
        await _run(_controller.removeAvatar, 'Imagen quitada');
      case null:
        break;
    }
  }

  Future<void> _change() async {
    try {
      final image = await ref
          .read(imagePickerServiceProvider)
          .pickSquareImage();
      if (image == null || !mounted) return; // canceló
      await _run(() => _controller.changeAvatar(image), 'Imagen actualizada');
    } on Failure catch (failure) {
      if (mounted) _showMessage(agentFailureMessage(failure));
    }
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) _showMessage(done);
    } on Failure catch (failure) {
      if (mounted) _showMessage(agentFailureMessage(failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final agent = widget.agent;
    // Nodo propio: sin `container`, el lector de pantalla lo mezclaba con el estado,
    // la fecha y la descripción del encabezado y lo leía todo como un botón.
    return Semantics(
      container: true,
      button: true,
      label: 'Cambiar imagen del agente',
      onTap: _busy ? null : _openMenu,
      excludeSemantics: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _busy ? null : _openMenu,
        child: SizedBox.square(
          dimension: widget.size,
          child: Stack(
            children: [
              AgentAvatarView(
                agentId: agent.id,
                name: agent.name,
                avatarVersion: agent.avatarVersion,
                size: widget.size,
              ),
              if (_busy)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.scrim.withValues(alpha: 0.4),
                    ),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                ),
              Positioned(
                right: 0,
                bottom: 0,
                child: ExcludeSemantics(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.surface, width: 2),
                    ),
                    child: Icon(
                      Icons.photo_camera_outlined,
                      size: 14,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
