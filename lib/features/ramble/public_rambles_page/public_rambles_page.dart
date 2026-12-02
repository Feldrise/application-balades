import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/public_rambles_page/providers/public_rambles_provider.dart';
import 'package:balade/features/ramble/public_rambles_page/widgets/public_rambles_filters.dart';
import 'package:balade/features/ramble/public_rambles_page/widgets/ramble_public_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PublicRamblesPage extends ConsumerStatefulWidget {
  const PublicRamblesPage({super.key});

  @override
  ConsumerState<PublicRamblesPage> createState() => _PublicRamblesPageState();
}

class _PublicRamblesPageState extends ConsumerState<PublicRamblesPage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    ref.read(publicRamblesProvider.notifier).updateSearch(_searchController.text);
  }

  void _onRambleDetails(int rambleId) {
    context.go('/balades/$rambleId');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(publicRamblesProvider);
    final screenWidth = MediaQuery.of(context).size.width;

    // Responsive breakpoints
    final isMobile = screenWidth < 768;
    final isDesktop = screenWidth >= 1200;

    return PublicPage(
      controller: _scrollController,
      children: [
        _buildHeader(isMobile),
        PublicGrid(
          child: isDesktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 320, child: PublicRamblesFilters()),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [_buildResultsHeader(state), _buildRambles(state, crossAxisCount: 3)],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!isMobile) ...[const PublicRamblesFilters(), const SizedBox(height: 8)],
                    _buildResultsHeader(state),
                    _buildRambles(state, crossAxisCount: isMobile ? 1 : 2),
                  ],
                ),
        ),
      ],
    );
  }

  /// The title of the catalogue, with its search field.
  Widget _buildHeader(bool isMobile) {
    return PublicPageHeader(
      title: 'Balades EcoLogiques',
      actions: [
        IconButton(tooltip: 'Offrir un bon cadeau', onPressed: () => context.go('/bon-cadeau'), icon: const Icon(Icons.card_giftcard)),
        if (isMobile) IconButton(tooltip: 'Filtres', onPressed: _showFiltersBottomSheet, icon: const Icon(Icons.filter_list)),
        IconButton(tooltip: 'Actualiser', onPressed: () => ref.read(publicRamblesProvider.notifier).refresh(), icon: const Icon(Icons.refresh)),
      ],
      bottom: TextField(
        controller: _searchController,
        decoration: const InputDecoration(hintText: 'Rechercher une balade...', prefixIcon: Icon(Icons.search)),
      ),
    );
  }

  Widget _buildResultsHeader(PublicRamblesState state) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          if (state.isLoading)
            const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
          else
            Text(
              '${state.rambles.length} balade${state.rambles.length != 1 ? 's' : ''} trouvée${state.rambles.length != 1 ? 's' : ''}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          const Spacer(),
          if (state.filterState.hasActiveFilters)
            TextButton.icon(
              onPressed: () => ref.read(publicRamblesProvider.notifier).clearFilters(),
              icon: const Icon(Icons.clear, size: 16),
              label: const Text('Effacer filtres'),
            ),
        ],
      ),
    );
  }

  /// The balades found: a grid of [crossAxisCount] columns, or a list on a phone. It scrolls with the page.
  Widget _buildRambles(PublicRamblesState state, {required int crossAxisCount}) {
    if (state.isLoading && state.rambles.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.error != null) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 64, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text('Erreur: ${state.error}'),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => ref.read(publicRamblesProvider.notifier).refresh(), child: const Text('Réessayer')),
          ],
        ),
      );
    }

    if (state.rambles.isEmpty) {
      return _buildEmptyState();
    }

    if (crossAxisCount == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final ramble in state.rambles)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: RamblePublicCard(ramble: ramble, expand: false, onTap: () => _onRambleDetails(ramble.id)),
            ),
        ],
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: crossAxisCount, crossAxisSpacing: 16, mainAxisSpacing: 16, mainAxisExtent: 420),
      itemCount: state.rambles.length,
      itemBuilder: (context, index) {
        final ramble = state.rambles[index];
        return RamblePublicCard(ramble: ramble, onTap: () => _onRambleDetails(ramble.id));
      },
    );
  }

  Widget _buildEmptyState() {
    final hasFilters = ref.read(publicRamblesProvider).filterState.hasActiveFilters;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(hasFilters ? Icons.search_off : Icons.explore_off, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(
            hasFilters ? 'Aucune balade ne correspond à vos critères' : 'Aucune balade disponible pour le moment',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters ? 'Essayez de modifier vos filtres' : 'De nouvelles balades seront bientôt disponibles',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          if (hasFilters) ...[
            const SizedBox(height: 16),
            ElevatedButton(onPressed: () => ref.read(publicRamblesProvider.notifier).clearFilters(), child: const Text('Effacer les filtres')),
          ],
        ],
      ),
    );
  }

  void _showFiltersBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Text('Filtres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close)),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(controller: scrollController, padding: const EdgeInsets.all(16), child: const PublicRamblesFilters()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
