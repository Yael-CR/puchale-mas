
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/auction_bid_model.dart';

enum AuctionRealtimeStatus {
  connecting,
  connected,
  reconnecting,
  disconnected,
}

class AuctionBidRealtimeService {
  final SupabaseClient _supabase;

  RealtimeChannel? _channel;

  AuctionBidRealtimeService({
    required this._supabase,
  });

  AuctionRealtimeStatus _status =
      AuctionRealtimeStatus.disconnected;

  AuctionRealtimeStatus get status => _status;

  bool _disposed = false;

  bool get isConnected =>
      _status == AuctionRealtimeStatus.connected;

  // ============================================================
  // SUSCRIPCIÓN
  // ============================================================

  Future<void> subscribe({
    required String auctionId,
    required ValueChanged<AuctionBidModel> onNewBid,
    required ValueChanged<AuctionRealtimeStatus> onStatusChanged,
  }) async {
    if (_disposed || auctionId.isEmpty) return;

    await unsubscribe();

    if (_disposed) return;

    _updateStatus(
      AuctionRealtimeStatus.connecting,
      onStatusChanged,
    );

    try {
      debugPrint('========== BID REALTIME ==========');
      debugPrint('Suscribiendo a subasta: $auctionId');

      final channel = _supabase.channel(
        'auction-bids-$auctionId',
      );

      _channel = channel;

      channel
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'bids',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'auction_id',
              value: auctionId,
            ),
            callback: (payload) {
              if (_disposed) return;

              try {
                debugPrint(
                  'Nueva puja recibida por Realtime.',
                );

                final bid = AuctionBidModel.fromJson(
                  payload.newRecord,
                );

                if (bid.auctionId != auctionId) {
                  debugPrint(
                    'Puja ignorada: subasta diferente.',
                  );
                  return;
                }

                debugPrint(
                  'Puja recibida. Secuencia: ${bid.sequenceNo}',
                );

                onNewBid(bid);
              } catch (exception, stackTrace) {
                debugPrint(
                  '========== REALTIME BID ERROR ==========',
                );
                debugPrint('Error: $exception');
                debugPrint('StackTrace: $stackTrace');
                debugPrint(
                  '========================================',
                );
              }
            },
          )
          .subscribe((status, [error]) {
            if (_disposed) return;

            debugPrint('Realtime status: $status');

            if (error != null) {
              debugPrint('Realtime error: $error');
            }

            switch (status) {
              case RealtimeSubscribeStatus.subscribed:
                _updateStatus(
                  AuctionRealtimeStatus.connected,
                  onStatusChanged,
                );
                break;

              case RealtimeSubscribeStatus.channelError:
              case RealtimeSubscribeStatus.timedOut:
                _updateStatus(
                  AuctionRealtimeStatus.reconnecting,
                  onStatusChanged,
                );
                break;

              case RealtimeSubscribeStatus.closed:
                _updateStatus(
                  AuctionRealtimeStatus.disconnected,
                  onStatusChanged,
                );
                break;
            }
          });
    } catch (exception, stackTrace) {
      debugPrint(
        '========== REALTIME CONNECTION ERROR ==========',
      );
      debugPrint('Error: $exception');
      debugPrint('StackTrace: $stackTrace');

      if (_disposed) return;

      _updateStatus(
        AuctionRealtimeStatus.disconnected,
        onStatusChanged,
      );
    }
  }

  // ============================================================
  // ESTADO DE CONEXIÓN
  // ============================================================

  void _updateStatus(
    AuctionRealtimeStatus status,
    ValueChanged<AuctionRealtimeStatus> callback,
  ) {
    if (_disposed) return;

    _status = status;
    callback(status);
  }

  // ============================================================
  // CANCELAR SUSCRIPCIÓN
  // ============================================================

  Future<void> unsubscribe() async {
    final channel = _channel;

    if (channel == null) return;

    _channel = null;

    try {
      await _supabase.removeChannel(channel);

      debugPrint(
        'Suscripción Realtime cancelada correctamente.',
      );
    } catch (exception) {
      debugPrint(
        'Error cancelando suscripción Realtime: $exception',
      );
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  Future<void> dispose() async {
    if (_disposed) return;

    _disposed = true;

    await unsubscribe();

    _status = AuctionRealtimeStatus.disconnected;
  }
}
