
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auction_repository.dart';

class AuctionBidPollingService {
  final AuctionRepository _repository;

  AuctionBidPollingService({
    required this._repository,
  });

  static const Duration pollingInterval =
      Duration(milliseconds: 800);

  static const int maxPollingAttempts = 45;

  bool _disposed = false;
  bool _requestInProgress = false;

  bool get isRequestInProgress => _requestInProgress;

  // ============================================================
  // CONSULTAR ESTADO DE SOLICITUD
  // ============================================================

  Future<String?> pollBidRequestStatus({
    required String requestId,
    required bool Function() isPending,
    required ValueChanged<String?> onStatusChanged,
    required ValueChanged<String> onMessage,
    required Future<void> Function() onTerminalStatus,
  }) async {
    if (_disposed ||
        requestId.isEmpty ||
        _requestInProgress) {
      return null;
    }

    _requestInProgress = true;

    String? currentStatus;

    try {
      for (var attempt = 0;
          attempt < maxPollingAttempts;
          attempt++) {
        if (_disposed || !isPending()) break;

        await Future.delayed(pollingInterval);

        if (_disposed || !isPending()) break;

        final response = await _repository.getBidRequestStatus(
          requestId,
        );

        if (_disposed) break;

        currentStatus = response['status']?.toString();

        debugPrint(
          'BID REQUEST STATUS: $currentStatus '
          '(intento ${attempt + 1})',
        );

        onStatusChanged(currentStatus);

        if (!isPending()) {
          await onTerminalStatus();
          break;
        }
      }

      if (!_disposed && isPending()) {
        onMessage(
          'La solicitud sigue procesándose. '
          'Puedes consultar su estado nuevamente.',
        );
      }

      return currentStatus;
    } catch (exception, stackTrace) {
      if (_disposed) return currentStatus;

      debugPrint('========== BID STATUS ERROR ==========');
      debugPrint('Error: $exception');
      debugPrint('StackTrace: $stackTrace');
      debugPrint('======================================');

      onMessage(
        'No se pudo consultar el estado de la puja. '
        'Intenta actualizarlo.',
      );

      return currentStatus;
    } finally {
      _requestInProgress = false;
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  void dispose() {
    _disposed = true;
  }
}
