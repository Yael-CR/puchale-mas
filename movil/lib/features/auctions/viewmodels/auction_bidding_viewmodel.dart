
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../data/repositories/auction_repository.dart';
import '../models/auction_bid_model.dart';
import '../services/auction_bid_polling_service.dart';
import '../services/auction_bid_realtime_service.dart';
import '../utils/uuid_generator.dart';

class AuctionBiddingViewModel extends ChangeNotifier {
  final AuctionRepository _repository;
  final SupabaseClient _supabase;
  final String auctionId;

  late final AuctionBidRealtimeService _realtimeService;
  late final AuctionBidPollingService _pollingService;

  AuctionBiddingViewModel({
    required this._repository,
    required this._supabase,
    required this.auctionId,
  }) {
    _realtimeService = AuctionBidRealtimeService(
      supabase: _supabase,
    );

    _pollingService = AuctionBidPollingService(
      repository: _repository,
    );
  }

  // ============================================================
  // HISTORIAL DE PUJAS
  // ============================================================

  final List<AuctionBidModel> _bids = [];

  List<AuctionBidModel> get bids => List.unmodifiable(_bids);

  bool _historyLoading = false;
  bool get historyLoading => _historyLoading;

  String? _historyError;
  String? get historyError => _historyError;

  bool _hasLoadedHistory = false;
  bool _historyRequestInProgress = false;

  // ============================================================
  // REALTIME
  // ============================================================

  AuctionRealtimeStatus _realtimeStatus =
      AuctionRealtimeStatus.connecting;

  AuctionRealtimeStatus get realtimeStatus => _realtimeStatus;

  String? _lastRealtimeBidId;
  String? get lastRealtimeBidId => _lastRealtimeBidId;

  // ============================================================
  // ENVÍO Y SEGUIMIENTO DE PUJAS
  // ============================================================

  bool _isSubmittingBid = false;
  bool get isSubmittingBid => _isSubmittingBid;

  String? _bidRequestId;
  String? get bidRequestId => _bidRequestId;

  String? _bidRequestStatus;
  String? get bidRequestStatus => _bidRequestStatus;

  String? _bidMessage;
  String? get bidMessage => _bidMessage;

  bool get isBidPending =>
      _bidRequestStatus == 'queued' ||
      _bidRequestStatus == 'processing';

  bool get canSubmitBid =>
      !_isSubmittingBid && !isBidPending;

  bool get bidAccepted => _bidRequestStatus == 'accepted';

  bool get bidRejected => _bidRequestStatus == 'rejected';

  bool get bidExpired => _bidRequestStatus == 'expired';

  // ============================================================
  // ESTADO GENERAL
  // ============================================================

  bool _disposed = false;

  String? get currentUserId => _supabase.auth.currentUser?.id;

  bool isOwnBid(AuctionBidModel bid) {
    return currentUserId != null &&
        bid.bidderId == currentUserId;
  }

  // ============================================================
  // INICIALIZACIÓN
  // ============================================================

  Future<void> initialize() async {
    debugPrint('========== BID INITIALIZATION ==========');
    debugPrint('Auction ID: $auctionId');

    await _subscribeToBids();

    if (_disposed) return;

    await refreshHistory();

    debugPrint('========================================');
  }

  // ============================================================
  // HISTORIAL
  // ============================================================

  Future<void> refreshHistory() async {
    if (_disposed ||
        auctionId.isEmpty ||
        _historyRequestInProgress) {
      debugPrint(
        'BID HISTORY: solicitud omitida. '
        'Disposed: $_disposed, '
        'Auction ID vacío: ${auctionId.isEmpty}, '
        'En progreso: $_historyRequestInProgress',
      );
      return;
    }

    _historyRequestInProgress = true;

    if (!_hasLoadedHistory) {
      _historyLoading = true;
      _notify();
    }

    debugPrint('========== BID HISTORY REQUEST ==========');
    debugPrint('Auction ID: $auctionId');
    debugPrint('Usuario: $currentUserId');

    try {
      final result = await _repository.getAuctionBids(auctionId);

      if (_disposed) return;

      debugPrint('Respuesta recibida correctamente.');
      debugPrint('Cantidad de pujas: ${result.length}');

      _mergeBids(result);

      _historyError = null;
      _hasLoadedHistory = true;

      debugPrint('Pujas integradas correctamente.');
      debugPrint('Total en pantalla: ${_bids.length}');
    } catch (exception, stackTrace) {
      if (_disposed) return;

      debugPrint('========== BID HISTORY ERROR ==========');
      debugPrint('Tipo: ${exception.runtimeType}');
      debugPrint('Error: $exception');
      debugPrint('StackTrace: $stackTrace');
      debugPrint('=======================================');

      _historyError =
          'No fue posible actualizar el historial de pujas.';
    } finally {
      _historyRequestInProgress = false;

      if (!_disposed) {
        _historyLoading = false;
        _notify();
      }

      debugPrint('========== BID HISTORY FINISHED ==========');
    }
  }

  // ============================================================
  // ENVIAR PUJA
  // ============================================================

  Future<void> submitBid() async {
    if (_disposed || !canSubmitBid) {
      debugPrint('BID SUBMIT: envío omitido.');
      return;
    }

    if (currentUserId == null) {
      _bidMessage = 'Debes iniciar sesión para pujar.';
      _notify();
      return;
    }

    _isSubmittingBid = true;
    _bidMessage = 'Enviando solicitud de puja...';
    _bidRequestStatus = null;
    _bidRequestId = null;
    _notify();

    try {
      final idempotencyKey = UuidGenerator.generateV4();

      debugPrint('========== BID SUBMIT ==========');
      debugPrint('Auction ID: $auctionId');
      debugPrint('Idempotency key: $idempotencyKey');

      final response = await _repository.createBidRequest(
        auctionId,
        idempotencyKey,
      );

      if (_disposed) return;

      debugPrint('Respuesta POST recibida: $response');

      final requestId = response['id']?.toString();

      if (requestId == null || requestId.isEmpty) {
        throw const FormatException(
          'El backend no devolvió el ID de la solicitud.',
        );
      }

      _bidRequestId = requestId;
      _bidRequestStatus = response['status']?.toString() ?? 'queued';

      debugPrint('Bid request ID: $_bidRequestId');
      debugPrint('Estado inicial: $_bidRequestStatus');

      _updateBidMessage();
      _notify();

      if (isBidPending) {
        await _pollBidRequestStatus();
      } else {
        await _handleTerminalBidStatus();
      }
    } catch (exception, stackTrace) {
      if (_disposed) return;

      debugPrint('========== BID SUBMIT ERROR ==========');
      debugPrint('Tipo: ${exception.runtimeType}');
      debugPrint('Error: $exception');
      debugPrint('StackTrace: $stackTrace');
      debugPrint('======================================');

      _bidMessage =
          'No fue posible enviar la solicitud de puja.';
    } finally {
      if (!_disposed) {
        _isSubmittingBid = false;
        _notify();
      }
    }
  }

  // ============================================================
  // CONSULTAR ESTADO DE SOLICITUD
  // ============================================================

  Future<void> checkBidRequestStatus() async {
    if (_disposed ||
        _bidRequestId == null ||
        _isSubmittingBid ||
        _pollingService.isRequestInProgress) {
      return;
    }

    _isSubmittingBid = true;
    _notify();

    try {
      await _pollBidRequestStatus();
    } finally {
      if (!_disposed) {
        _isSubmittingBid = false;
        _notify();
      }
    }
  }

  Future<void> _pollBidRequestStatus() async {
    final requestId = _bidRequestId;

    if (requestId == null ||
        _pollingService.isRequestInProgress) {
      return;
    }

    await _pollingService.pollBidRequestStatus(
      requestId: requestId,
      isPending: () => !_disposed && isBidPending,
      onStatusChanged: (status) {
        if (_disposed) return;

        _bidRequestStatus = status;
        _updateBidMessage();
        _notify();
      },
      onMessage: (message) {
        if (_disposed) return;

        _bidMessage = message;
        _notify();
      },
      onTerminalStatus: _handleTerminalBidStatus,
    );
  }

  // ============================================================
  // RESULTADO DE LA PUJA
  // ============================================================

  void _updateBidMessage() {
    switch (_bidRequestStatus) {
      case 'queued':
        _bidMessage = 'Tu solicitud está en la fila de procesamiento.';
        break;

      case 'processing':
        _bidMessage = 'Tu puja se está procesando...';
        break;

      case 'accepted':
        _bidMessage = '¡Tu puja fue aceptada!';
        break;

      case 'rejected':
        _bidMessage = 'Tu puja fue rechazada.';
        break;

      case 'expired':
        _bidMessage = 'La solicitud de puja expiró.';
        break;

      default:
        _bidMessage = 'Estado de solicitud desconocido.';
    }
  }

  Future<void> _handleTerminalBidStatus() async {
    if (_disposed) return;

    _updateBidMessage();

    if (bidAccepted) {
      debugPrint('¡PUJA ACEPTADA!');

      // Realtime también actualizará el historial.
      // Esta consulta sirve como respaldo.
      await refreshHistory();
    }

    _notify();
  }

  // ============================================================
  // SUPABASE REALTIME
  // ============================================================

  Future<void> _subscribeToBids() async {
    if (_disposed || auctionId.isEmpty) return;

    _realtimeStatus = AuctionRealtimeStatus.connecting;
    _notify();

    await _realtimeService.subscribe(
      auctionId: auctionId,
      onNewBid: (newBid) {
        if (_disposed) return;

        _mergeBids([newBid]);

        _lastRealtimeBidId = newBid.id;
        _historyError = null;

        debugPrint(
          'Puja integrada por Realtime. '
          'Secuencia: ${newBid.sequenceNo}',
        );

        _notify();
      },
      onStatusChanged: (status) {
        if (_disposed) return;

        _realtimeStatus = status;

        if (status == AuctionRealtimeStatus.connected) {
          unawaited(refreshHistory());
        }

        _notify();
      },
    );
  }

  // ============================================================
  // UTILIDADES
  // ============================================================

  void _mergeBids(List<AuctionBidModel> incoming) {
    final bidsById = <String, AuctionBidModel>{
      for (final bid in _bids) bid.id: bid,
    };

    for (final bid in incoming) {
      bidsById[bid.id] = bid;
    }

    _bids
      ..clear()
      ..addAll(bidsById.values)
      ..sort(
        (a, b) => b.sequenceNo.compareTo(a.sequenceNo),
      );
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _disposed = true;

    _pollingService.dispose();
    unawaited(_realtimeService.dispose());

    super.dispose();
  }
}
