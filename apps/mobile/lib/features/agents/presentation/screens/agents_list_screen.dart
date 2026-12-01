import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/controllers/current_user.dart';
import '../../../auth/presentation/widgets/account_menu_button.dart';
import '../controllers/agents_list_controller.dart';
import '../widgets/agent_card.dart';
import '../widgets/empty_agents.dart';

/// "Mis agentes": home del admin (spec 002, CA-1 a CA-4).
class AgentsListScreen extends ConsumerWidget {
  const AgentsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agents = ref.watch(agentsListProvider);
    final businessName = ref.watch(currentUserProvider)?.businessName;
    final hasAgents = agents.value?.isNotEmpty ?? false;

    void openNew() => context.push(AppRoutes.newAgent);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mis agentes'),
            if (businessName != null)
              Text(businessName, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: const [AccountMenuButton()], // CA-4
      ),
      floatingActionButton: hasAgents
          ? FloatingActionButton.extended(
              onPressed: openNew,
              icon: const Icon(Icons.add),
              label: const Text('Nuevo agente'),
            )
          : null,
      body: agents.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(agentsListProvider),
        ),
        data: (list) => list.isEmpty
            ? EmptyAgents(onCreate: openNew) // CA-3
            : RefreshIndicator(
                onRefresh: () =>
                    ref.read(agentsListProvider.notifier).refresh(),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final agent = list[index];
                    return AgentCard(
                      agent: agent,
                      onTap: () =>
                          context.push(AppRoutes.agentDetail(agent.id)),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
