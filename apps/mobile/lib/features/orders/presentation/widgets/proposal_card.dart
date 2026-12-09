import 'package:flutter/material.dart';

import '../../../../core/presentation/formatters.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../domain/entities/order_entities.dart';
import '../orders_messages.dart';

/// Propuesta de pedido en el chat (spec 008, CA-2, CA-5, CA-7, CA-9 a CA-11, CA-21).
class ProposalCard extends StatelessWidget {
  const ProposalCard({
    required this.proposal,
    required this.onConfirm,
    required this.onDiscard,
    this.onOpenOrder,
    this.busy = false,
    super.key,
  });

  final OrderProposal proposal;
  final VoidCallback onConfirm;
  final VoidCallback onDiscard;
  final VoidCallback? onOpenOrder;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    String money(String value) => formatPrice(value, proposal.currency);
    final open = proposal.status == ProposalStatus.open;

    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.88,
      ),
      margin: const EdgeInsets.only(top: 6, bottom: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(
          color: open ? colors.primary : colors.outlineVariant,
        ),
        borderRadius: BorderRadius.circular(14),
        color: colors.surface,
      ),
      child: Opacity(
        opacity: open || proposal.status == ProposalStatus.confirmed ? 1 : 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.shopping_bag_outlined, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(proposalTitle, style: theme.textTheme.titleSmall),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final line in proposal.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        '${line.quantity} × ${line.name}\n'
                        '${money(line.unitPrice)} c/u',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(money(line.subtotal)),
                  ],
                ),
              ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: Text('Total', style: theme.textTheme.titleSmall),
                ),
                Text(money(proposal.total), style: theme.textTheme.titleSmall),
              ],
            ),
            if (open && proposal.changeNote != null) ...[
              const SizedBox(height: 10),
              MessageBanner(
                kind: MessageBannerKind.info,
                message: proposal.changeNote!,
              ),
            ],
            const SizedBox(height: 10),
            if (open)
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: busy ? null : onDiscard,
                    child: const Text(discardProposalLabel),
                  ),
                  FilledButton(
                    onPressed: busy ? null : onConfirm,
                    child: busy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(confirmOrderLabel),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Icon(
                    proposal.status == ProposalStatus.confirmed
                        ? Icons.check_circle
                        : Icons.info_outline,
                    size: 18,
                    color: proposal.status == ProposalStatus.confirmed
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: Text(proposalStatusMessage(proposal))),
                  if (proposal.status == ProposalStatus.confirmed &&
                      onOpenOrder != null)
                    TextButton(
                      onPressed: onOpenOrder,
                      child: const Text(viewOrderLabel),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
