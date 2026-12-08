import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/formatters.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../domain/entities/catalog.dart';
import '../agent_messages.dart';
import '../catalog_messages.dart';
import '../controllers/catalog_controller.dart';
import '../widgets/price_sheet.dart';

/// Catálogo vigente del agente (spec 003, CA-11) y sus correcciones (spec 011).
class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({required this.agentId, super.key});

  final String agentId;

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  /// Clave del producto con una acción en curso: sus botones se deshabilitan.
  String? _busyKey;

  CatalogController get _controller =>
      ref.read(catalogProvider(widget.agentId).notifier);

  Future<void> _run(
    String key,
    Future<void> Function() action, {
    String? done,
  }) async {
    setState(() => _busyKey = key);
    try {
      await action();
      if (done != null) _snack(done);
    } on Failure catch (failure) {
      _snack(agentFailureMessage(failure));
    } finally {
      if (mounted) setState(() => _busyKey = null);
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _editPrice(CatalogItem item, String? currency) async {
    final saved = await showPriceSheet(
      context,
      item: item,
      currency: currency,
      onSave: (price) => _controller.setPrice(item.key, price),
    );
    if (saved) _snack('Precio guardado');
  }

  _ItemActions _actionsFor(CatalogItem item, String? currency) => _ItemActions(
    busy: _busyKey != null,
    editPrice: () => _editPrice(item, currency),
    keepPrice: () => _run(
      item.key,
      () => _controller.setPrice(item.key, item.price!),
      done: 'Se mantiene tu precio',
    ),
    usePriceFromDocument: () => _run(
      item.key,
      () => _controller.usePriceFromDocument(item.key),
      done: 'Se usa el precio del documento',
    ),
    withdraw: () => _run(
      item.key,
      () => _controller.withdraw(item.key),
      done: 'Retiraste «${item.name}» del catálogo',
    ),
    offer: () => _run(
      item.key,
      () => _controller.offer(item.key),
      done: '«${item.name}» vuelve a ofrecerse',
    ),
  );

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider(widget.agentId));
    final count = catalog.value?.items.length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Catálogo'),
            if (count != null)
              Text(
                [
                  '$count ${count == 1 ? 'producto' : 'productos'}',
                  ?catalog.value?.currency,
                ].join(' · '),
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
      body: catalog.when(
        skipLoadingOnRefresh: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorView(
          error: error,
          describe: agentFailureMessage,
          onRetry: () => ref.invalidate(catalogProvider(widget.agentId)),
        ),
        data: (catalog) => catalog.items.isEmpty && catalog.waiting.isEmpty
            ? const _EmptyCatalog()
            : RefreshIndicator(
                onRefresh: () =>
                    ref.refresh(catalogProvider(widget.agentId).future),
                child: _CatalogList(
                  catalog: catalog,
                  actionsFor: _actionsFor,
                  busyKey: _busyKey,
                  onDiscard: (waiting) => _run(
                    waiting.key,
                    () => _controller.discardWaiting(waiting.key),
                    done: 'Corrección descartada',
                  ),
                ),
              ),
      ),
    );
  }
}

class _ItemActions {
  const _ItemActions({
    required this.busy,
    required this.editPrice,
    required this.keepPrice,
    required this.usePriceFromDocument,
    required this.withdraw,
    required this.offer,
  });

  final bool busy;
  final VoidCallback editPrice;
  final VoidCallback keepPrice;
  final VoidCallback usePriceFromDocument;
  final VoidCallback withdraw;
  final VoidCallback offer;
}

class _CatalogList extends StatelessWidget {
  const _CatalogList({
    required this.catalog,
    required this.actionsFor,
    required this.busyKey,
    required this.onDiscard,
  });

  final Catalog catalog;
  final _ItemActions Function(CatalogItem item, String? currency) actionsFor;
  final String? busyKey;
  final void Function(WaitingCorrection waiting) onDiscard;

  @override
  Widget build(BuildContext context) {
    final review = catalog.review;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (catalog.currency == null)
          const _Banner(
            'La documentación no indica la moneda. Elígela en el detalle del agente.',
          ),
        if (review.duplicates > 0) _Banner(duplicatesBanner(review.duplicates)),
        if (review.conflicts > 0) _Banner(conflictsBanner(review.conflicts)),
        if (review.waiting > 0) _Banner(waitingBanner(review.waiting)),
        for (final item in catalog.items) ...[
          _ProductCard(
            item: item,
            currency: item.currency ?? catalog.currency,
            actions: actionsFor(item, item.currency ?? catalog.currency),
            busy: busyKey == item.key,
          ),
          const SizedBox(height: 12),
        ],
        if (catalog.waiting.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Correcciones en espera',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final waiting in catalog.waiting) ...[
            _WaitingCard(
              waiting: waiting,
              currency: catalog.currency,
              busy: busyKey == waiting.key,
              onDiscard: busyKey == null ? () => onDiscard(waiting) : null,
            ),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: MessageBanner(kind: MessageBannerKind.info, message: message),
  );
}

enum _MenuAction { editPrice, usePriceFromDocument, withdraw, offer }

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.item,
    required this.currency,
    required this.actions,
    required this.busy,
  });

  final CatalogItem item;
  final String? currency;
  final _ItemActions actions;
  final bool busy;

  String _price(String price) => formatPrice(price, currency);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final disabled = actions.busy;
    return Opacity(
      opacity: item.withdrawn ? 0.6 : 1,
      child: Card.outlined(
        margin: EdgeInsets.zero,
        shape: item.needsReview
            ? RoundedRectangleBorder(
                side: BorderSide(color: colors.error),
                borderRadius: BorderRadius.circular(12),
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(item.name, style: theme.textTheme.titleMedium),
                  ),
                  const SizedBox(width: 12),
                  // Flexible: un precio largo baja de línea en vez de desbordar.
                  Flexible(
                    child: Text(
                      item.price == null
                          ? pendingPriceLabel
                          : _price(item.price!),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: item.price == null
                            ? colors.error
                            : colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (busy)
                    const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    PopupMenuButton<_MenuAction>(
                      tooltip: 'Opciones de ${item.name}',
                      enabled: !disabled,
                      onSelected: (action) => switch (action) {
                        _MenuAction.editPrice => actions.editPrice(),
                        _MenuAction.usePriceFromDocument =>
                          actions.usePriceFromDocument(),
                        _MenuAction.withdraw => actions.withdraw(),
                        _MenuAction.offer => actions.offer(),
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(
                          value: _MenuAction.editPrice,
                          child: Text('Corregir precio'),
                        ),
                        if (item.corrected)
                          const PopupMenuItem(
                            value: _MenuAction.usePriceFromDocument,
                            child: Text('Usar el precio del documento'),
                          ),
                        if (item.withdrawn)
                          const PopupMenuItem(
                            value: _MenuAction.offer,
                            child: Text('Volver a ofrecer'),
                          )
                        else
                          const PopupMenuItem(
                            value: _MenuAction.withdraw,
                            child: Text('Retirar'),
                          ),
                      ],
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.withdrawn || item.corrected) ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (item.withdrawn)
                            const _Tag(
                              icon: Icons.block,
                              label: withdrawnLabel,
                            ),
                          if (item.corrected)
                            const _Tag(
                              icon: Icons.edit_outlined,
                              label: correctedLabel,
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                    ],
                    // CA-2: lo que dice la documentación de un producto corregido.
                    if (item.corrected && item.review == CatalogItemReview.none)
                      Text(
                        'Documento: ${item.documentPrices.map(_price).join(' · ')}',
                        style: theme.textTheme.bodySmall,
                      ),
                    if (!item.withdrawn)
                      ..._review(context, item, disabled: disabled),
                    if (item.description case final description?) ...[
                      const SizedBox(height: 8),
                      Text(description),
                    ],
                    if (item.uses case final uses?) ...[
                      const SizedBox(height: 8),
                      _Detail(
                        icon: Icons.lightbulb_outline,
                        label: 'Usos',
                        text: uses,
                      ),
                    ],
                    if (item.precautions case final precautions?) ...[
                      const SizedBox(height: 8),
                      _Detail(
                        icon: Icons.health_and_safety_outlined,
                        label: 'Precauciones',
                        text: precautions,
                        color: colors.error,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// CA-7, CA-13, CA-15: lo que el admin tiene que resolver.
  List<Widget> _review(
    BuildContext context,
    CatalogItem item, {
    required bool disabled,
  }) {
    final prices = item.documentPrices.map(_price).join(' · ');
    return switch (item.review) {
      CatalogItemReview.none => const [],
      CatalogItemReview.duplicate => [
        _Warning('Posible duplicado. Precios encontrados: $prices'),
        const SizedBox(height: 8),
        FilledButton.tonal(
          onPressed: disabled ? null : actions.editPrice,
          child: const Text('Elegir el precio'),
        ),
      ],
      CatalogItemReview.conflict => [
        _Warning(
          item.documentPrices.length == 1
              ? 'Tu documento ahora dice $prices. Tu precio: ${_price(item.price!)}.'
              : 'Tu documento ahora tiene varios precios: $prices. Tu precio: '
                    '${_price(item.price!)}.',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonal(
              onPressed: disabled ? null : actions.keepPrice,
              child: const Text('Mantener mi precio'),
            ),
            if (item.documentPrices.length == 1)
              OutlinedButton(
                onPressed: disabled ? null : actions.usePriceFromDocument,
                child: const Text('Usar el del documento'),
              )
            else
              OutlinedButton(
                onPressed: disabled ? null : actions.editPrice,
                child: const Text('Elegir otro precio'),
              ),
          ],
        ),
      ],
    };
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(label, style: theme.textTheme.labelMedium),
      ],
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.error;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.warning_amber, size: 16, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _WaitingCard extends StatelessWidget {
  const _WaitingCard({
    required this.waiting,
    required this.currency,
    required this.busy,
    required this.onDiscard,
  });

  final WaitingCorrection waiting;
  final String? currency;
  final bool busy;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final what = [
      if (waiting.price case final price?)
        'Tu precio: ${formatPrice(price, currency)}',
      if (waiting.withdrawn) withdrawnLabel,
    ].join(' · ');
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(waiting.name, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(waitingMessage(waiting.name)),
            if (what.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(what, style: theme.textTheme.bodySmall),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: busy
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : TextButton(
                      onPressed: onDiscard,
                      child: const Text('Descartar corrección'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.icon,
    required this.label,
    required this.text,
    this.color,
  });

  final IconData icon;
  final String label;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: color ?? theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: text),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            const Text(
              'Este agente no tiene productos con precio',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
