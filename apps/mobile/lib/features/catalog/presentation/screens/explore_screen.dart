import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/presentation/failure_messages.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/widgets/account_menu_button.dart';
import '../catalog_messages.dart';
import '../controllers/explore_controller.dart';
import '../widgets/catalog_card_tile.dart';
import '../widgets/favorite_button.dart';

/// Explorar (spec 005, CA-1 a CA-8, CA-18).
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();

  ExploreController get _controller =>
      ref.read(exploreControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// CA-3: carga más al acercarse al final. Después de un error no se reintenta sola
  /// (sin red sería un pedido por cada desplazamiento): se espera a "Reintentar" (CA-18).
  void _onScroll() {
    final state = ref.read(exploreControllerProvider).value;
    if (state == null || state.loadMoreError != null) return;
    if (_scroll.hasClients && _scroll.position.extentAfter < 400) {
      _controller.loadMore();
    }
  }

  void _clear() {
    _search.clear();
    _controller.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final explore = ref.watch(exploreControllerProvider);
    final takesOrders = explore.value?.query.takesOrders ?? false;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explorar'),
        actions: const [AccountMenuButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SearchBar(
              controller: _search,
              hintText: 'Buscar por nombre, negocio o tema',
              leading: const Icon(Icons.search),
              onChanged: (text) {
                _controller.setSearch(text);
                setState(() {}); // muestra u oculta el botón de borrar
              },
              trailing: [
                if (_search.text.isNotEmpty)
                  IconButton(
                    tooltip: 'Borrar búsqueda',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _search.clear();
                      _controller.setSearch('');
                      setState(() {});
                    },
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilterChip(
                label: const Text('Toman pedidos'),
                avatar: const Icon(Icons.shopping_bag_outlined, size: 18),
                selected: takesOrders,
                onSelected: _controller.setTakesOrders,
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _controller.refresh,
              child: explore.when(
                skipLoadingOnRefresh: true,
                data: _list,
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _Scrollable(
                  child: ErrorView(
                    error: error,
                    describe: failureMessage,
                    onRetry: _controller.refresh,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(ExploreState state) {
    if (state.items.isEmpty) {
      return _Scrollable(
        child: state.query.isFiltered
            ? _Message(
                icon: Icons.search_off,
                text: noResultsMessage(state.query),
                action: TextButton(
                  onPressed: _clear,
                  child: const Text('Limpiar búsqueda'),
                ),
              )
            : const _Message(
                icon: Icons.storefront_outlined,
                text: emptyCatalogMessage,
              ),
      );
    }
    // Si la página no llena la pantalla no habrá desplazamiento: se pide la siguiente igual.
    if (state.hasMore && !state.loadingMore && state.loadMoreError == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onScroll();
      });
    }
    return ListView.separated(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: state.items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index < state.items.length) {
          final card = state.items[index];
          return CatalogCardTile(
            card: card,
            trailing: FavoriteButton(
              agentId: card.id,
              isFavoriteOnServer: card.isFavorite,
            ),
          );
        }
        return _Footer(state: state, onRetry: _controller.loadMore);
      },
    );
  }
}

/// Final de la lista: cargando más, error con reintentar, o nada.
class _Footer extends StatelessWidget {
  const _Footer({required this.state, required this.onRetry});

  final ExploreState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.loadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.loadMoreError case final Failure failure) {
      return Column(
        children: [
          Text(failureMessage(failure), textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      );
    }
    return const SizedBox(height: 8);
  }
}

/// Permite deslizar para actualizar aunque no haya lista (CA-5).
class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(child: child),
      ),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          if (action case final action?) ...[const SizedBox(height: 8), action],
        ],
      ),
    );
  }
}
