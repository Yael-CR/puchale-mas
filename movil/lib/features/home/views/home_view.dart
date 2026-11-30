import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../auctions/views/auctions_view.dart';
import '../../profile/views/profile_view.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/featured_auctions.dart';
import '../widgets/home_hero.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  static const List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Inicio',
    ),
    NavigationDestination(
      icon: Icon(Icons.gavel_outlined),
      selectedIcon: Icon(Icons.gavel_rounded),
      label: 'Subastas',
    ),
    NavigationDestination(
      icon: Icon(Icons.grid_view_outlined),
      selectedIcon: Icon(Icons.grid_view_rounded),
      label: 'Catálogo',
    ),
    NavigationDestination(
      icon: Badge(
        smallSize: 8,
        // Cambia a `isLabelVisible: viewModel.hasUnread` cuando exista.
        isLabelVisible: false,
        child: Icon(Icons.notifications_outlined),
      ),
      selectedIcon: Icon(Icons.notifications_rounded),
      label: 'Avisos',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline_rounded),
      selectedIcon: Icon(Icons.person_rounded),
      label: 'Perfil',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedIndex =
        context.select<HomeViewModel, int>((vm) => vm.selectedTabIndex);
    final viewModel = context.read<HomeViewModel>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        bottom: false, // la NavigationBar ya respeta el inset inferior
        child: IndexedStack(
          index: selectedIndex,
          children: const [
            _HomeContent(),
            AuctionsView(),
            _ComingSoonView(
              title: 'Catálogo',
              icon: Icons.grid_view_rounded,
            ),
            _ComingSoonView(
              title: 'Notificaciones',
              icon: Icons.notifications_rounded,
            ),
            ProfileView(),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            height: 68,
            elevation: 0,
            backgroundColor: const Color(0xFF171717),
            surfaceTintColor: Colors.transparent,
            indicatorColor: AppTheme.brand.withValues(alpha: 0.15),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppTheme.brand : Colors.white70,
              );
            }),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return IconThemeData(
                size: 24,
                color: selected ? AppTheme.brand : Colors.white70,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: viewModel.selectTab,
            destinations: _destinations,
          ),
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  static const double _maxContentWidth = 720;
  static const double _sectionGap = 28;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<HomeViewModel>();

    return RefreshIndicator(
      color: AppTheme.brand,
      onRefresh: () async {
        // TODO: conectar con la recarga real del viewModel.
        await Future<void>.delayed(const Duration(milliseconds: 600));
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HomeHero(
                      onExploreAuctions: () => viewModel.selectTab(1),
                      onExploreCatalog: () => viewModel.selectTab(2),
                    ),
                    const SizedBox(height: _sectionGap),
                    FeaturedAuctions(
                      onViewAll: () => viewModel.selectTab(1),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Espacio final para que el último elemento respire.
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _ComingSoonView extends StatelessWidget {
  const _ComingSoonView({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.brand.withValues(alpha: 0.12),
              ),
              child: Icon(icon, size: 40, color: AppTheme.brand),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Estamos preparando esta sección.\nMuy pronto estará disponible.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white60,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}