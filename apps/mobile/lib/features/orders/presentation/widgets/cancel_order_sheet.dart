import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../domain/delivery_validators.dart';
import '../../domain/entities/order_entities.dart';
import '../business_orders_messages.dart';
import '../controllers/business_order_detail_controller.dart';

/// Spec 009 (CA-13): hoja para cancelar con motivo. Devuelve el mensaje para mostrar (cancelado
/// o el pedido ya cambió); null si se cerró sin cancelar.
Future<String?> showCancelOrderSheet(
  BuildContext context,
  Order order,
) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  // Como en la 008 y la 011: se cierra con "Volver" o atrás, que confirman si hay texto.
  enableDrag: false,
  isDismissible: false,
  builder: (_) => _CancelOrderSheet(order: order),
);

class _CancelOrderSheet extends ConsumerStatefulWidget {
  const _CancelOrderSheet({required this.order});

  final Order order;

  @override
  ConsumerState<_CancelOrderSheet> createState() => _CancelOrderSheetState();
}

class _CancelOrderSheetState extends ConsumerState<_CancelOrderSheet> {
  final _reason = TextEditingController();
  String? _fieldError;
  String? _error;
  bool _sending = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool get _dirty => _reason.text.trim().isNotEmpty;

  Future<void> _submit() async {
    final local = validateCancelReason(_reason.text);
    setState(() {
      _fieldError = local;
      _error = null;
    });
    if (local != null) return;
    setState(() => _sending = true);
    final number = widget.order.summary.number;
    try {
      final cancelled = await ref
          .read(businessOrderDetailProvider(widget.order.summary.id).notifier)
          .cancel(_reason.text);
      if (mounted) {
        Navigator.of(
          context,
        ).pop(statusChangedMessage(number, cancelled.summary.status));
      }
    } on OrderStatusChanged catch (changed) {
      if (mounted) Navigator.of(context).pop(changed.message);
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        switch (failure) {
          case ValidationFailure(:final fieldErrors)
              when fieldErrors['reason']?.isNotEmpty ?? false:
            _fieldError = fieldErrors['reason']!.first;
          default:
            _error = failureMessage(failure);
        }
      });
    }
  }

  Future<void> _back() async {
    if (_dirty) {
      final discard = await showConfirmDialog(
        context,
        title: discardReasonTitle,
        message: discardReasonMessage,
        confirmLabel: 'Descartar',
        destructive: true,
      );
      if (!discard) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return PopScope(
      canPop: !_dirty && !_sending,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_sending) _back();
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                cancelSheetTitle(widget.order.summary.number),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _reason,
                enabled: !_sending,
                autofocus: true,
                minLines: 2,
                maxLines: 4,
                maxLength: maxCancelReasonLength,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: cancelReasonLabel,
                  helperText: cancelReasonHelper,
                  errorText: _fieldError,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (_error case final error?) ...[
                const SizedBox(height: 8),
                MessageBanner(message: error),
              ],
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: _sending ? null : _back,
                    child: const Text(cancelBackLabel),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.error,
                      foregroundColor: colors.onError,
                    ),
                    onPressed: _sending ? null : _submit,
                    child: _sending
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(cancelOrderLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
