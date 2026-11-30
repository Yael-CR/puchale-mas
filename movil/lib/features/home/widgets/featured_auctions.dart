
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../auctions/models/auction_model.dart';
import '../../auctions/viewmodels/auctions_viewmodel.dart';
import '../../auctions/widgets/auction_card.dart';

class FeaturedAuctions extends StatefulWidget {
  const FeaturedAuctions({
    super.key,
    required this.onViewAll,
  });

  final VoidCallback onViewAll;

  @override
  State<FeaturedAuctions> createState() => _FeaturedAuctionsState();
}

class _FeaturedAuctionsState extends State<FeaturedAuctions> {
  static const int _maxFeaturedAuctions = 4;

  static const Map<String, int> _statusPriority = {
    'active': 0,
    'closing': 1,
    'scheduled': 2,
  };

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final viewModel = context.read<AuctionsViewModel>();

      if (!viewModel.hasLoaded) {
        viewModel.loadAuctions();
      }
    });
  }

  List<AuctionModel> _getFeaturedAuctions(
    List<AuctionModel> auctions,
  ) {
    final featured = auctions
        .where((auction) => _statusPriority.containsKey(auction.status))
        .toList();

    featured.sort((a, b) {
      final priorityA = _statusPriority[a.status]!;
      final priorityB = _statusPriority[b.status]!;

      return priorityA.compareTo(priorityB);
    });

    return featured.take(_maxFeaturedAuctions).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuctionsViewModel>(
      builder: (context, viewModel, child) {
        final featuredAuctions = _getFeaturedAuctions(
          viewModel.auctions,
        );

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),

              const SizedBox(height: 18),

              if (viewModel.isLoading && !viewModel.hasLoaded)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(28),
                    child: CircularProgressIndicator(
                      color: AppTheme.brand,
                    ),
                  ),
                )
              else if (viewModel.error != null &&
                  featuredAuctions.isEmpty)
                _buildError(viewModel)
              else if (featuredAuctions.isEmpty)
                _buildEmptyState()
              else
                _buildAuctionList(featuredAuctions),

              const SizedBox(height: 20),

              _buildViewAllButton(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Subastas destacadas',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          'Descubre oportunidades y participa en las pujas.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade400,
              ),
        ),
      ],
    );
  }

  Widget _buildAuctionList(List<AuctionModel> auctions) {
    return Column(
      children: [
        for (int i = 0; i < auctions.length; i++) ...[
          AuctionCard(auction: auctions[i]),
          if (i != auctions.length - 1)
            const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildError(AuctionsViewModel viewModel) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 36,
            color: Colors.redAccent,
          ),
          const SizedBox(height: 10),
          const Text(
            'No pudimos cargar las subastas',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            viewModel.error!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: viewModel.loadAuctions,
            icon: const Icon(Icons.refresh),
            label: const Text('Intentar nuevamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.gavel_outlined,
            size: 38,
            color: Colors.grey.shade600,
          ),
          const SizedBox(height: 12),
          const Text(
            'No hay subastas destacadas',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pronto encontrarás nuevas oportunidades aquí.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewAllButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: widget.onViewAll,
        icon: const Icon(Icons.arrow_forward_rounded),
        label: const Text('Ver todas las subastas'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.brand,
          side: BorderSide(
            color: AppTheme.brand.withValues(alpha: 0.4),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
