import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auction_bidding_viewmodel.dart';

class AuctionBidPanel extends StatelessWidget {
  final double currentPrice;
  final String currency;

  const AuctionBidPanel({
    super.key,
    required this.currentPrice,
    required this.currency,
  });

  static const Color _brandColor = Color(0xFFA3FF00);

  static final NumberFormat _moneyFormat = NumberFormat.currency(
    locale: 'es_MX',
    symbol: '\$',
    decimalDigits: 2,
  );

  String _money(double amount) => '${_moneyFormat.format(amount)} $currency';

  Future<void> _confirmAndSubmit(
    BuildContext context,
    AuctionBiddingViewModel vm,
    double price,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar puja'),
        content: Text(
          'El precio actual es ${_money(price)}. '
          '¿Quieres registrar tu puja?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: _brandColor,
              foregroundColor: Colors.black,
            ),
            child: const Text('Pujar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      vm.submitBid();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<AuctionBiddingViewModel>(
      builder: (context, vm, _) {
        final isPending = vm.isBidPending;
        final isProcessing = vm.isSubmittingBid;

        String buttonText;
        if (isProcessing && vm.bidRequestId == null) {
          buttonText = 'Enviando...';
        } else if (vm.bidRequestStatus == 'queued') {
          buttonText = 'En cola...';
        } else if (vm.bidRequestStatus == 'processing') {
          buttonText = 'Procesando...';
        } else {
          buttonText = 'Pujar';
        }

        IconData stateIcon = Icons.gavel;
        Color messageColor = theme.colorScheme.onSurface;

        if (vm.bidAccepted) {
          stateIcon = Icons.check_circle_outline;
          messageColor = _brandColor;
        } else if (vm.bidRejected) {
          stateIcon = Icons.cancel_outlined;
          messageColor = theme.colorScheme.error;
        } else if (vm.bidExpired) {
          stateIcon = Icons.timer_off_outlined;
          messageColor = theme.colorScheme.error;
        }

        // Puja más alta del historial, sin depender del orden de la lista.
        final bids = vm.bids;
        final topBid = bids.isEmpty
            ? null
            : bids.reduce((a, b) => a.amount >= b.amount ? a : b);

        final price = (topBid != null && topBid.amount > currentPrice)
            ? topBid.amount
            : currentPrice;

        final userId = vm.currentUserId;
        final isLeading =
            topBid != null && userId != null && topBid.bidderId == userId;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: theme.dividerColor.withValues(alpha: 0.2),
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    alignment: Alignment.topCenter,
                    child: vm.bidMessage == null
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  stateIcon,
                                  size: 18,
                                  color: messageColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    vm.bidMessage!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: messageColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (isPending && !isProcessing)
                                  TextButton(
                                    onPressed: vm.checkBidRequestStatus,
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      minimumSize: const Size(0, 28),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text('Consultar'),
                                  ),
                              ],
                            ),
                          ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.6),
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
                                      'Vas ganando',
                                      maxLines: 1,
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
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              transitionBuilder: (child, animation) =>
                                  FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                              child: FittedBox(
                                key: ValueKey(price),
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _money(price),
                                  maxLines: 1,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: _brandColor,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 5,
                        child: FilledButton.icon(
                          onPressed: vm.canSubmitBid
                              ? () => _confirmAndSubmit(context, vm, price)
                              : null,
                          icon: isProcessing && !isPending
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.black,
                                  ),
                                )
                              : const Icon(Icons.gavel, size: 18),
                          label: Text(
                            buttonText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: _brandColor,
                            foregroundColor: Colors.black,
                            disabledBackgroundColor:
                                theme.colorScheme.surfaceContainerHighest,
                            disabledForegroundColor:
                                theme.colorScheme.onSurfaceVariant,
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}