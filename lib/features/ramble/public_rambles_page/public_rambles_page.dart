import 'package:balade/features/admin/design/design.dart';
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
    final isTablet = screenWidth >= 768 && screenWidth < 1200;
    final isDesktop = screenWidth >= 1200;

    return Theme(
      data: managementTheme(Theme.of(context)),
      child: Scaffold(
        body: Column(
          children: [
            _buildHeader(isMobile),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (isDesktop) {
                    return _buildDesktopLayout(state);
                  } else if (isTablet) {
                    return _buildTabletLayout(state);
                  } else {
                    return _buildMobileLayout(state);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The green header of the page, with the search field of the catalogue.
  Widget _buildHeader(bool isMobile) {
    return ManagementPageHeader(
      title: 'Balades EcoLogiques',
      linkToPublicSite: false,
      actions: [
        IconButton(
          tooltip: 'Offrir un bon cadeau',
          onPressed: () => context.go('/bon-cadeau'),
          icon: const Icon(Icons.card_giftcard, color: Colors.white),
        ),
        if (isMobile)
          IconButton(
            tooltip: 'Filtres',
            onPressed: _showFiltersBottomSheet,
            icon: const Icon(Icons.filter_list, color: Colors.white),
          ),
        IconButton(
          tooltip: 'Actualiser',
          onPressed: () => ref.read(publicRamblesProvider.notifier).refresh(),
          icon: const Icon(Icons.refresh, color: Colors.white),
        ),
      ],
      bottom: ManagementHeaderSearchField(hint: 'Rechercher une balade...', controller: _searchController),
    );
  }

  Widget _buildDesktopLayout(PublicRamblesState state) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sidebar with filters
        SizedBox(
          width: 320,
          child: Column(
            children: [
              const SizedBox(height: 16),
              const Expanded(
                child: SingleChildScrollView(padding: EdgeInsets.all(16), child: PublicRamblesFilters()),
              ),
            ],
          ),
        ),

        // Main content
        Expanded(
          child: Column(
            children: [
              _buildResultsHeader(state),
              Expanded(child: _buildRamblesGrid(state, crossAxisCount: 3)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabletLayout(PublicRamblesState state) {
    return Column(
      children: [
        const PublicRamblesFilters(),
        const SizedBox(height: 8),
        _buildResultsHeader(state),
        Expanded(child: _buildRamblesGrid(state, crossAxisCount: 2)),
      ],
    );
  }

  Widget _buildMobileLayout(PublicRamblesState state) {
    return Column(
      children: [
        _buildResultsHeader(state),
        Expanded(child: _buildRamblesList(state)),
      ],
    );
  }

  Widget _buildResultsHeader(PublicRamblesState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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

  Widget _buildRamblesGrid(PublicRamblesState state, {required int crossAxisCount}) {
    if (state.isLoading && state.rambles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64),
            const SizedBox(height: 16),
            Text('Erreur: ${state.error}'),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: () => ref.read(publicRamblesProvider.notifier).refresh(), child: const Text('Réessayer')),
          ],
        ),
      );
    }

    if (state.rambles.isEmpty) {
      return _buildEmptyState();
    }

    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 12 / 10,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 350,
      ),
      itemCount: state.rambles.length,
      itemBuilder: (context, index) {
        final ramble = state.rambles[index];
        return RamblePublicCard(ramble: ramble, onTap: () => _onRambleDetails(ramble.id));
      },
    );
  }

  Widget _buildRamblesList(PublicRamblesState state) {
    if (state.isLoading && state.rambles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64),
            const SizedBox(height: 16),
            Text('Erreur: ${state.error}'),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: () => ref.read(publicRamblesProvider.notifier).refresh(), child: const Text('Réessayer')),
          ],
        ),
      );
    }

    if (state.rambles.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: state.rambles.length,
      itemBuilder: (context, index) {
        final ramble = state.rambles[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: RamblePublicCard(ramble: ramble, expand: false, onTap: () => _onRambleDetails(ramble.id)),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final hasFilters = ref.read(publicRamblesProvider).filterState.hasActiveFilters;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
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
