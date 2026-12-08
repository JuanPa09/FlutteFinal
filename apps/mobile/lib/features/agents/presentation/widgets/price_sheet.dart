import 'package:flutter/material.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/formatters.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../domain/entities/catalog.dart';
import '../agent_messages.dart';
import '../catalog_messages.dart';

/// Guarda el precio ya normalizado; lanza `Failure` si el servidor lo rechaza.
typedef SavePrice = Future<void> Function(String price);

/// Hoja "Corregir precio" (spec 011, CA-3, CA-4, CA-6, CA-8). Devuelve true si se guardó.
Future<bool> showPriceSheet(
  BuildContext context, {
  required CatalogItem item,
  required String? currency,
  required SavePrice onSave,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    // Arrastrar o tocar fuera cerrarían la hoja sin pasar por la confirmación de CA-6:
    // se cierra con "Cancelar" o con el botón atrás, que sí la respetan.
    enableDrag: false,
    isDismissible: false,
    builder: (_) => _PriceSheet(item: item, currency: currency, onSave: onSave),
  );
  return saved ?? false;
}

class _PriceSheet extends StatefulWidget {
  const _PriceSheet({
    required this.item,
    required this.currency,
    required this.onSave,
  });

  final CatalogItem item;
  final String? currency;
  final SavePrice onSave;

  @override
  State<_PriceSheet> createState() => _PriceSheetState();
}

class _PriceSheetState extends State<_PriceSheet> {
  late final TextEditingController _controller;
  late final String _initial;
  String? _fieldError;
  String? _error;
  bool _saving = false;

  CatalogItem get _item => widget.item;

  /// CA-8: en un duplicado o un conflicto con varios precios se elige entre los encontrados.
  bool get _choosing => _item.documentPrices.length > 1;

  @override
  void initState() {
    super.initState();
    _initial =
        _item.price ??
        (_item.documentPrices.length == 1 ? _item.documentPrices.single : '');
    _controller = TextEditingController(text: _initial)
      ..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _dirty => _controller.text.trim() != _initial;

  Future<void> _save() async {
    final price = parsePriceInput(_controller.text);
    if (price == null) {
      setState(() => _fieldError = invalidPriceMessage);
      return;
    }
    setState(() {
      _saving = true;
      _fieldError = null;
      _error = null;
    });
    try {
      await widget.onSave(price);
      if (mounted) Navigator.of(context).pop(true);
    } on Failure catch (failure) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        switch (failure) {
          case ValidationFailure(:final fieldErrors)
              when fieldErrors['price']?.isNotEmpty ?? false:
            _fieldError = fieldErrors['price']!.first;
          default:
            _error = agentFailureMessage(failure);
        }
      });
    }
  }

  /// CA-6: sin cambios se cierra; con cambios, se confirma.
  Future<void> _cancel() async {
    if (_dirty) return _confirmDiscard();
    Navigator.of(context).pop(false);
  }

  /// CA-6
  Future<void> _confirmDiscard() async {
    final discard = await showConfirmDialog(
      context,
      title: discardPriceTitle,
      message: discardPriceMessage,
      confirmLabel: 'Descartar',
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final symbol = widget.currency == null
        ? null
        : formatPrice('0', widget.currency).split(' ').first;
    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmDiscard();
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _choosing ? 'Elegir el precio' : 'Corregir precio',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(_item.name, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            if (_item.documentPrices.isNotEmpty) ...[
              Text(
                _choosing
                    ? 'Precios en tu documentación'
                    : 'Precio en tu documentación',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final price in _item.documentPrices)
                    ChoiceChip(
                      label: Text(formatPrice(price, widget.currency)),
                      selected: parsePriceInput(_controller.text) == price,
                      onSelected: _saving
                          ? null
                          : (_) => setState(() {
                              _controller.text = price;
                              _fieldError = null;
                            }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              controller: _controller,
              enabled: !_saving,
              autofocus: !_choosing,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: _choosing ? 'Otro precio' : 'Precio',
                prefixText: symbol == null ? null : '$symbol ',
                errorText: _fieldError,
                border: const OutlineInputBorder(),
              ),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 12),
              MessageBanner(message: error),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _saving ? null : _cancel,
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
