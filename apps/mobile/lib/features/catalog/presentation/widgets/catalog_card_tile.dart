import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/agent/agent_public_card.dart';
import '../../domain/entities/catalog_entities.dart';
import 'catalog_avatar.dart';

/// Tarjeta de un agente en Explorar (CA-2): abre su ficha (CA-9).
class CatalogCardTile extends StatelessWidget {
  const CatalogCardTile({required this.card, this.trailing, super.key});

  final CatalogCard card;

  /// El botón de favorito (CA-12).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => AgentPublicCard(
    avatar: CatalogAvatar(
      agentId: card.id,
      name: card.name,
      avatarVersion: card.avatarVersion,
    ),
    name: card.name,
    businessName: card.businessName,
    description: card.description,
    takesOrders: card.takesOrders,
    trailing: trailing,
    onTap: () => context.push(AppRoutes.catalogAgent(card.id)),
  );
}
