import 'package:flutter/material.dart';

import '../../models/auction_bid_model.dart';

class AuctionBidItem extends StatelessWidget {
  final AuctionBidModel bid;
  final bool isOwnBid;
  final String currency;
  final bool isLeading;

  const AuctionBidItem({
    super.key,
    required this.bid,
    required this.isOwnBid,
    required this.currency,
    this.isLeading = false,
  });

  static const Color _brandColor = Color(0xFFA3FF00);

  String _formatTime(DateTime dateTime) {
    final localDate = dateTime.toLocal();
    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final borderColor = isLeading
        ? _brandColor
        : isOwnBid
            ? _brandColor.withValues(alpha: 0.35)
            : theme.dividerColor.withValues(alpha: 0.15);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isOwnBid
            ? _brandColor.withValues(alpha: 0.07)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor,
          width: isLeading ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isOwnBid
                  ? _brandColor.withValues(alpha: 0.15)
                  : theme.colorScheme.onSurface.withValues(alpha: 0.06),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isOwnBid ? Icons.person : Icons.gavel_outlined,
              size: 16,
              color: isOwnBid
                  ? _brandColor
                  : theme.colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        isOwnBid ? 'Tu puja' : 'Participante',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (isLeading) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _brandColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Va ganando',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '#${bid.sequenceNo} · ${_formatTime(bid.acceptedAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(
                      alpha: 0.55,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '\$${bid.amount.toStringAsFixed(2)} $currency',
            maxLines: 1,
            textAlign: TextAlign.end,
            style: theme.textTheme.titleSmall?.copyWith(
              color: isOwnBid ? _brandColor : theme.colorScheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}