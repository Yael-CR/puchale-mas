import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../models/auction_model.dart';

class AuctionCard extends StatelessWidget {
  final AuctionModel auction;

  const AuctionCard({
    super.key,
    required this.auction,
  });

  static const Color _brandColor = Color(0xFFA3FF00);

  static final NumberFormat _moneyFormat = NumberFormat.currency(
    locale: 'es_MX',
    symbol: '\$',
    decimalDigits: 2,
  );

  String get _statusLabel {
    switch (auction.status) {
      case 'scheduled':
        return 'Programada';
      case 'active':
        return 'En curso';
      case 'closing':
        return 'Cerrando';
      case 'finished':
        return 'Finalizada';
      case 'no_winner':
        return 'Sin ganador';
      default:
        return auction.status;
    }
  }

  Color get _statusColor {
    switch (auction.status) {
      case 'active':
        return _brandColor;
      case 'closing':
        return Colors.orange;
      case 'finished':
        return Colors.blueGrey;
      case 'no_winner':
        return Colors.redAccent;
      default:
        return Colors.blue;
    }
  }

  String get _priceLabel {
    switch (auction.status) {
      case 'scheduled':
        return 'Precio inicial';
      case 'finished':
        return 'Precio final';
      default:
        return 'Precio actual';
    }
  }

  String get _typeLabel =>
      auction.type == 'express' ? 'Express' : 'Estándar';

  String _formatMoney(double amount) =>
      '${_moneyFormat.format(amount)} ${auction.currency}';

  String? get _imageUrl {
    final images = auction.product.images;
    if (images.isEmpty) return null;

    // Sin ordenar toda la lista: solo buscamos la de menor posición.
    final first = images.reduce(
      (a, b) => a.position <= b.position ? a : b,
    );
    return first.url;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final condition = auction.product.condition;
    final hasCondition = condition != null && condition.isNotEmpty;

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/subastas/${auction.id}'),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: theme.dividerColor.withValues(alpha: 0.15),
            ),
          ),
          padding: const EdgeInsets.all(12),
          // La imagen se estira a la altura del contenido.
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ProductImage(imageUrl: _imageUrl),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _InfoChip(label: _typeLabel, color: _brandColor),
                          _InfoChip(
                            label: _statusLabel,
                            color: _statusColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        auction.product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (hasCondition) ...[
                        const SizedBox(height: 2),
                        Text(
                          condition,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                      const Spacer(),
                      const SizedBox(height: 10),
                      Text(
                        _priceLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 2),
                      // Evita overflow con montos grandes.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _formatMoney(auction.currentPrice),
                          maxLines: 1,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: _brandColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Incremento: ${_formatMoney(auction.incrementAmount)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String? imageUrl;

  const _ProductImage({required this.imageUrl});

  static const double _width = 104;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: SizedBox(
        width: _width,
        // Altura mínima por si el contenido es corto.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 132),
          child: url != null && url.isNotEmpty
              ? Image.network(
                  url,
                  fit: BoxFit.cover,
                  // Decodifica a tamaño real, no al original.
                  cacheWidth: (_width * dpr).round(),
                  loadingBuilder: (context, child, progress) =>
                      progress == null ? child : _placeholder(context),
                  errorBuilder: (_, _, _) => _placeholder(context),
                )
              : _placeholder(context),
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Container(
      color: color.withValues(alpha: 0.06),
      alignment: Alignment.center,
      child: Icon(
        Icons.inventory_2_outlined,
        size: 38,
        color: color.withValues(alpha: 0.4),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final Color color;

  const _InfoChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}