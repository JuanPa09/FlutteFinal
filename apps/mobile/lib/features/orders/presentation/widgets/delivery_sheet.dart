import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../domain/delivery_validators.dart';
import '../../domain/entities/order_entities.dart';
import '../orders_messages.dart';
import '../providers/orders_usecase_providers.dart';

/// Cómo terminó la hoja de datos de entrega.
sealed class DeliveryResult {
  const DeliveryResult();
}

/// CA-6: se creó el pedido.
final class DeliveryConfirmed extends DeliveryResult {
  const DeliveryConfirmed(this.order);
  final Order order;
}

/// CA-7, CA-9, CA-20, RN-8.6: la propuesta ya no se puede confirmar como estaba.
final class DeliveryOutdated extends DeliveryResult {
  const DeliveryOutdated(this.reason);
  final ProposalOutdated reason;
}

/// Hoja "Datos de entrega" (spec 008, CA-6, CA-6b). null si se cerró sin confirmar.
Future<DeliveryResult?> showDeliverySheet(
  BuildContext context,
  OrderProposal proposal,
) => showModalBottomSheet<DeliveryResult>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  // Como en la 011: se cierra con "Cancelar" o el botón atrás, que confirman si hay cambios.
  enableDrag: false,
  isDismissible: false,
  builder: (_) => _DeliverySheet(proposal: proposal),
);

class _DeliverySheet extends ConsumerStatefulWidget {
  const _DeliverySheet({required this.proposal});

  final OrderProposal proposal;

  @override
  ConsumerState<_DeliverySheet> createState() => _DeliverySheetState();
}

class _DeliverySheetState extends ConsumerState<_DeliverySheet> {
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _note = TextEditingController();
  Map<String, String> _fieldErrors = const {};
  String? _error;
  bool _sending = false;
  ({String phone, String address}) _initial = (phone: '', address: '');

  @override
  void initState() {
    super.initState();
    _loadDefaults();
  }

  /// CA-6: los datos del último pedido. Si no se pueden cargar, se escriben a mano.
  Future<void> _loadDefaults() async {
    try {
      final defaults = await ref.read(getDeliveryDefaultsProvider)();
      if (!mounted) return;
      if (_phone.text.isEmpty) _phone.text = defaults.phone ?? '';
      if (_address.text.isEmpty) _address.text = defaults.address ?? '';
      _initial = (phone: _phone.text, address: _address.text);
    } on Failure {
      // Sin datos previos: no pasa nada.
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _address.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _dirty =>
      _phone.text != _initial.phone ||
      _address.text != _initial.address ||
      _note.text.isNotEmpty;

  Future<void> _submit() async {
    final local = <String, String>{
      'phone': ?validatePhone(_phone.text),
      'address': ?validateAddress(_address.text),
      'note': ?validateNote(_note.text),
    };
    setState(() {
      _fieldErrors = local;
      _error = null;
    });
    if (local.isNotEmpty) return;
    setState(() => _sending = true);
    try {
      final order = await ref.read(confirmProposalProvider)(
        widget.proposal.id,
        DeliveryDetails(
          phone: _phone.text,
          address: _address.text,
          note: _note.text,
        ),
      );
      if (mounted) Navigator.of(context).pop(DeliveryConfirmed(order));
    } on ProposalOutdated catch (reason) {
      if (mounted) Navigator.of(context).pop(DeliveryOutdated(reason));
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        switch (failure) {
          case ValidationFailure(:final fieldErrors)
              when fieldErrors.isNotEmpty:
            _fieldErrors = {
              for (final MapEntry(:key, :value) in fieldErrors.entries)
                if (value.isNotEmpty) key: value.first,
            };
          default:
            _error = failureMessage(failure);
        }
      });
    }
  }

  Future<void> _cancel() async {
    if (_dirty) {
      final discard = await showConfirmDialog(
        context,
        title: discardDeliveryTitle,
        message: discardDeliveryMessage,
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
    InputDecoration decoration(String label, String field) => InputDecoration(
      labelText: label,
      errorText: _fieldErrors[field],
      border: const OutlineInputBorder(),
    );
    return PopScope(
      canPop: !_dirty && !_sending,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_sending) _cancel();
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
              Text(deliveryTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: _phone,
                enabled: !_sending,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: decoration(phoneLabel, 'phone'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _address,
                enabled: !_sending,
                minLines: 1,
                maxLines: 3,
                maxLength: maxAddressLength,
                decoration: decoration(addressLabel, 'address'),
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _note,
                enabled: !_sending,
                minLines: 1,
                maxLines: 3,
                maxLength: maxNoteLength,
                decoration: decoration(noteLabel, 'note'),
              ),
              if (_error case final error?) ...[
                const SizedBox(height: 8),
                MessageBanner(message: error),
              ],
              const SizedBox(height: 12),
              // Wrap: en pantallas angostas los botones bajan de línea.
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: _sending ? null : _cancel,
                    child: const Text('Cancelar'),
                  ),
                  FilledButton(
                    onPressed: _sending ? null : _submit,
                    child: _sending
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(confirmOrderLabel),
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
