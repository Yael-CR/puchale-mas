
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
      icon: Icon(Icons.notifications_outlined),
      selectedIcon: Icon(Icons.notifications_rounded),
      label: 'Avisos',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline_rounded),
      selectedIcon: Icon(Icons.person_rounded),
      label: 'Perfil',
    ),
  ];

  static const List<String> _sectionTitles = [
    'Inicio',
    'Subastas',
    'Catálogo',
    'Notificaciones',
    'Perfil',
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeViewModel>(
      builder: (context, viewModel, child) {
        final selectedIndex = viewModel.selectedTabIndex;

        return Scaffold(
          body: SafeArea(
            child: IndexedStack(
              index: selectedIndex,
              children: [
                const _HomeContent(),
                const AuctionsView(),
                _ComingSoonView(title: _sectionTitles[2]),
                _ComingSoonView(title: _sectionTitles[3]),
                const ProfileView(),
              ],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: viewModel.selectTab,
            destinations: _destinations,
            backgroundColor: const Color(0xFF171717),
            indicatorColor: AppTheme.brand.withValues(alpha: 0.15),
            labelBehavior:
                NavigationDestinationLabelBehavior.alwaysShow,
          ),
        );
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeHero(
            onExploreAuctions: () {
              context.read<HomeViewModel>().selectTab(1);
            },
            onExploreCatalog: () {
              context.read<HomeViewModel>().selectTab(2);
            },
          ),

          FeaturedAuctions(
            onViewAll: () {
              context.read<HomeViewModel>().selectTab(1);
            },
          ),
        ],
      ),
    );
  }
}

class _ComingSoonView extends StatelessWidget {
  const _ComingSoonView({
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
