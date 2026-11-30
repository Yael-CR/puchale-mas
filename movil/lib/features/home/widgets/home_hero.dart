
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'account_menu.dart';

class HomeHero extends StatelessWidget {
  const HomeHero({
    super.key,
    required this.onExploreAuctions,
    required this.onExploreCatalog,
  });

  final VoidCallback onExploreAuctions;
  final VoidCallback onExploreCatalog;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth >= 700;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Distintivo y acceso a la cuenta.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: _buildBadge(),
              ),
              const SizedBox(width: 12),
              const AccountMenu(),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'ENCUENTRA. PUJA. GANA.',
            style: TextStyle(
              color: AppTheme.brand,
              fontSize: isWide ? 14 : 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Las mejores oportunidades\nestán aquí.',
            style: TextStyle(
              fontSize: isWide ? 42 : 34,
              height: 1.12,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Participa en subastas, descubre productos '
            'y consigue eso que tanto buscas.',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 15,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 24),
          _buildActions(),
          const SizedBox(height: 28),
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AspectRatio(
              aspectRatio: isWide ? 16 / 8 : 5 / 4,
              child: Image.asset(
                'assets/images/hero.png',
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFF171717),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: Colors.white54,
                      size: 48,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppTheme.brand.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: AppTheme.brand.withValues(alpha: 0.25),
        ),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.bolt_rounded,
            color: AppTheme.brand,
            size: 16,
          ),
          SizedBox(width: 6),
          Flexible(
            child: Text(
              'TU MARKETPLACE DE SUBASTAS',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppTheme.brand,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: onExploreAuctions,
            icon: const Icon(Icons.gavel_rounded),
            label: const Text('Explorar subastas'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.brand,
              foregroundColor: Colors.black,
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 50,
          child: OutlinedButton(
            onPressed: onExploreCatalog,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(
                color: Colors.white.withValues(alpha: 0.2),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Explorar catálogo',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
