
import 'package:flutter/material.dart';

class AuctionPriceCard extends StatelessWidget {
  final String currentPrice;
  final String increment;

  const AuctionPriceCard({
    super.key,
    required this.currentPrice,
    required this.increment,
  });

  static const Color _brandColor = Color(0xFFA3FF00);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1B1B1B),
            Color(0xFF303030),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: _brandColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PRECIO ACTUAL',
            style: theme.textTheme.labelLarge?.copyWith(
              color: Colors.white70,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),

          // Precio actualizado recibido desde AuctionDetailContent.
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              currentPrice,
              key: ValueKey(currentPrice),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: _brandColor,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              const Icon(
                Icons.trending_up,
                color: _brandColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Incremento: $increment',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
