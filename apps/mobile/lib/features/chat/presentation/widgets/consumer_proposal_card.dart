import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/router/app_routes.dart';
import '../../../orders/domain/entities/order_entities.dart';
import '../../../orders/presentation/controllers/orders_controller.dart';
import '../../../orders/presentation/orders_messages.dart';
import '../../../orders/presentation/providers/orders_usecase_providers.dart';
import '../../../orders/presentation/widgets/delivery_sheet.dart';
import '../../../orders/presentation/widgets/proposal_card.dart';
import '../controllers/conversation_controller.dart';

/// La propuesta de pedido en el chat del consumidor (spec 008, CA-6 a CA-11): confirmar con
/// los datos de entrega, descartar y abrir el pedido confirmado.
class ConsumerProposalCard extends ConsumerStatefulWidget {
  const ConsumerProposalCard({
    required this.agentId,
    required this.proposal,
    super.key,
  });

  final String agentId;
  final OrderProposal proposal;

  @override
  ConsumerState<ConsumerProposalCard> createState() =>
      _ConsumerProposalCardState();
}

class _ConsumerProposalCardState extends ConsumerState<ConsumerProposalCard> {
  bool _busy = false;

  ConversationController get _conversation =>
      ref.read(conversationProvider(widget.agentId).notifier);

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// CA-7, CA-9, CA-20: la tarjeta muestra cómo quedó la propuesta y por qué.
  void _outdated(ProposalOutdated reason) {
    if (reason.proposal case final proposal?) {
      _conversation.replaceProposal(proposal);
    }
    _snack(reason.message);
  }

  Future<void> _confirm() async {
    final result = await showDeliverySheet(context, widget.proposal);
    if (!mounted) return;
    switch (result) {
      case DeliveryConfirmed(:final order):
        _conversation.replaceProposal(
          widget.proposal.copyWith(
            status: ProposalStatus.confirmed,
            orderId: order.summary.id,
            orderNumber: order.summary.number,
            changeNote: null,
          ),
        );
        ref.invalidate(ordersProvider);
        _snack(orderConfirmedMessage(order.summary.number));
      case DeliveryOutdated(:final reason):
        _outdated(reason);
      case null:
        break;
    }
  }

  Future<void> _discard() async {
    setState(() => _busy = true);
    try {
      _conversation.replaceProposal(
        await ref.read(discardProposalProvider)(widget.proposal.id),
      );
    } on ProposalOutdated catch (reason) {
      _outdated(reason);
    } on Failure catch (failure) {
      _snack(failureMessage(failure));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ProposalCard(
    proposal: widget.proposal,
    busy: _busy,
    onConfirm: _confirm,
    onDiscard: _discard,
    onOpenOrder: switch (widget.proposal.orderId) {
      final id? => () => context.push(AppRoutes.consumerOrder(id)),
      null => null,
    },
  );
}
