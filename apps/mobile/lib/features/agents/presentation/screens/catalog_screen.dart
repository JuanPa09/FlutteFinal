import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/formatters.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/message_banner.dart';
import '../../domain/entities/catalog.dart';
import '../agent_messages.dart';
import '../controllers/catalog_controller.dart';

/// Catálogo completo del agente (spec 003, CA-11).
class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({required this.agentId, super.key});

  final String agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider(agentId));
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
          onRetry: () => ref.invalidate(catalogProvider(agentId)),
        ),
        data: (catalog) => catalog.items.isEmpty
            ? const _EmptyCatalog()
            : RefreshIndicator(
                onRefresh: () => ref.refresh(catalogProvider(agentId).future),
                child: _CatalogList(catalog: catalog),
              ),
      ),
    );
  }
}

class _CatalogList extends StatelessWidget {
  const _CatalogList({required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final hasDuplicates = catalog.review.duplicates > 0;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (catalog.currency == null) ...[
          const MessageBanner(
            kind: MessageBannerKind.info,
            message:
                'La documentación no indica la moneda. Elígela en el detalle del agente.',
          ),
          const SizedBox(height: 12),
        ],
        if (hasDuplicates) ...[
          const MessageBanner(
            kind: MessageBannerKind.info,
            message:
                'Hay productos repetidos con precios distintos. Corrige la documentación '
                'y vuelve a procesarla para que el agente use el precio correcto.',
          ),
          const SizedBox(height: 12),
        ],
        for (final product in catalog.items) ...[
          _ProductCard(
            product: product,
            currency: product.currency ?? catalog.currency,
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.currency});

  final CatalogItem product;
  final String? currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card.outlined(
      margin: EdgeInsets.zero,
      shape: product.review == CatalogItemReview.duplicate
          ? RoundedRectangleBorder(
              side: BorderSide(color: colors.error),
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(product.name, style: theme.textTheme.titleMedium),
                ),
                const SizedBox(width: 12),
                Text(
                  product.price == null
                      ? 'Por confirmar'
                      : formatPrice(product.price!, currency),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (product.review == CatalogItemReview.duplicate) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.warning_amber, size: 16, color: colors.error),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Posible duplicado con otro precio',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (product.description case final description?) ...[
              const SizedBox(height: 8),
              Text(description),
            ],
            if (product.uses case final uses?) ...[
              const SizedBox(height: 8),
              _Detail(icon: Icons.lightbulb_outline, label: 'Usos', text: uses),
            ],
            if (product.precautions case final precautions?) ...[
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
