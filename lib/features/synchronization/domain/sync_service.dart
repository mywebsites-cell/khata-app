import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:uuid/uuid.dart';

import '../../../core/logging/app_logger.dart';
import '../../authentication/domain/membership_repository.dart';
import '../../authentication/domain/shop_membership.dart';
import 'coordination_signal.dart';
import 'event_ledger_repository.dart';
import 'key_exchange_repository.dart';
import 'peer_sync_engine.dart';
import 'peer_transport.dart';
import 'remote_coordination_service.dart';
import 'shop_key_manager.dart';
import 'sync_relay_service.dart';
import 'sync_session.dart';
import 'sync_status.dart';

/// Orchestrates peer discovery, dialing, inbound offer handling, retry with
/// exponential backoff, and user-facing synchronization status for one shop.
///
/// The service is intentionally single-shop: instantiate one per shop the
/// current device is a member of.
class SyncService {
  SyncService({
    required this.shopId,
    required this.deviceId,
    required this.ledger,
    required this.keyManager,
    required this.keyExchangeRepository,
    required this.coordination,
    required this.transportFactory,
    this.relayService,
    this.membershipRepository,
    this.isAdministrator = false,
    Uuid uuid = const Uuid(),
    Duration minBackoff = const Duration(seconds: 2),
    Duration maxBackoff = const Duration(minutes: 2),
    Duration pollInterval = const Duration(seconds: 30),
  }) : _uuid = uuid,
       _minBackoff = minBackoff,
       _maxBackoff = maxBackoff,
       _pollInterval = pollInterval;

  final String shopId;
  final String deviceId;

  /// Whether this device belongs to a shop administrator. Administrators can
  /// publish key wraps; members cannot.
  final bool isAdministrator;
  final EventLedgerRepository ledger;
  final ShopKeyManager keyManager;
  final KeyExchangeRepository keyExchangeRepository;
  final RemoteCoordinationService coordination;
  final PeerTransportFactory transportFactory;
  final SyncRelayService? relayService;
  final MembershipRepository? membershipRepository;
  final Uuid _uuid;
  final Duration _minBackoff;
  final Duration _maxBackoff;
  final Duration _pollInterval;

  final _status = StreamController<SyncStatus>.broadcast();
  final _activeSessions = <String, Future<void>>{};
  final _sharedKeyDeviceIds = <String>{};
  StreamSubscription<CoordinationSignal>? _signalSub;
  StreamSubscription<void>? _relaySub;
  StreamSubscription<void>? _eventSub;
  Timer? _retryTimer;
  Timer? _pollTimer;
  SyncStatus _current = SyncStatus.offline;
  int _attempt = 0;
  bool _stopped = false;
  bool _syncing = false;

  Stream<SyncStatus> get status => _status.stream;

  SyncStatus get currentStatus => _current;

  Future<void> start() async {
    if (_signalSub != null) return;
    _stopped = false;
    final relay = relayService;
    if (relay != null) {
      _relaySub = relay
          .watchShopEvents(shopId)
          .listen(
            (_) => unawaited(syncNow()),
            onError: (Object error, StackTrace stackTrace) {
              AppLogger.error(
                operation: 'sync_relay.watch',
                error: error,
                stackTrace: stackTrace,
              );
            },
          );
    }
    _eventSub = ledger
        .watchEventAppends(shopId)
        .listen(
          (_) => unawaited(syncNow()),
          onError: (Object error, StackTrace stackTrace) {
            AppLogger.error(
              operation: 'sync_event.watch',
              error: error,
              stackTrace: stackTrace,
            );
          },
        );
    _signalSub = coordination
        .watchSignals(shopId: shopId, deviceId: deviceId)
        .listen(
          _onSignal,
          onError: (Object error) {
            _setStatus(
              _current.copyWith(phase: SyncStatusPhase.error, error: error),
            );
          },
        );
    unawaited(syncNow());
    _pollTimer = Timer.periodic(_pollInterval, (_) {
      if (!_stopped) unawaited(syncNow());
    });
  }

  Future<void> stop() async {
    _stopped = true;
    _retryTimer?.cancel();
    _retryTimer = null;
    _pollTimer?.cancel();
    _pollTimer = null;
    await _signalSub?.cancel();
    _signalSub = null;
    await _relaySub?.cancel();
    _relaySub = null;
    await _eventSub?.cancel();
    _eventSub = null;
  }

  /// Performs one anti-entropy pass with an available peer, if any.
  Future<SyncSessionResult?> syncNow() async {
    if (_syncing) return null;
    _syncing = true;
    _setStatus(
      const SyncStatus(
        phase: SyncStatusPhase.discovering,
        message: 'Looking for a peer device…',
      ),
    );
    try {
      var sentCount = 0;
      var receivedCount = 0;
      var appliedCount = 0;
      var snapshotApplied = false;
      Object? relayError;
      if (relayService != null) {
        try {
          final counts = await relayService!.runOnce(
            shopId: shopId,
            deviceId: deviceId,
          );
          sentCount = counts.sent;
          receivedCount = counts.received;
          appliedCount = counts.applied;
          snapshotApplied = counts.snapshotApplied;
        } catch (error, stackTrace) {
          relayError = error;
          AppLogger.error(
            operation: 'sync_relay.run',
            error: error,
            stackTrace: stackTrace,
          );
        }
      }
      if (relayError == null &&
          relayService != null &&
          membershipRepository != null) {
        final accessState = await membershipRepository!.getMemberAccessState(
          shopId,
        );
        if (accessState == ShopMemberAccessState.removalPending) {
          final pendingEvents = await ledger.pendingEvents(shopId, limit: 1);
          if (pendingEvents.isEmpty) {
            await membershipRepository!.acknowledgeMemberRemovalSync(
              shopId: shopId,
              deviceId: deviceId,
            );
          }
        }
      }

      final peers = await keyExchangeRepository.fetchApprovedDeviceKeys(shopId);
      if (isAdministrator) {
        unawaited(_shareShopKeyWithPeers(peers));
      }
      final candidates = peers.entries
          .where(
            (entry) =>
                entry.key != deviceId && deviceId.compareTo(entry.key) < 0,
          )
          .toList(growable: false);
      if (candidates.isEmpty) {
        _attempt = 0;
        if (relayError == null && relayService != null) {
          _setStatus(
            SyncStatus(
              phase: SyncStatusPhase.upToDate,
              message:
                  'Relay synced — sent $sentCount, received $receivedCount, '
                  'applied $appliedCount'
                  '${snapshotApplied ? ', snapshot updated' : ''}',
              lastSyncedAt: DateTime.now().toUtc(),
            ),
          );
        } else {
          _setStatus(
            SyncStatus(
              phase: relayError == null
                  ? SyncStatusPhase.waitingForPeer
                  : SyncStatusPhase.error,
              message: relayError == null
                  ? 'No approved peer devices yet.'
                  : 'Relay sync failed.',
              error: relayError,
            ),
          );
        }
        return null;
      }

      final myPublicKey = await keyManager.currentEd25519PublicKey();
      Object? lastError;
      for (final entry in candidates) {
        final result = await _dialPeer(
          peerDeviceId: entry.key,
          peerPublicKey: entry.value.ed25519PublicKey,
          myPublicKey: myPublicKey,
        );
        if (result != null && result.isSuccessful) {
          _attempt = 0;
          _setStatus(
            SyncStatus(
              phase: SyncStatusPhase.upToDate,
              message:
                  'Synced — sent '
                  '${sentCount + result.sentCount}, received '
                  '${receivedCount + result.receivedCount}, applied '
                  '${appliedCount + result.appliedCount}'
                  '${snapshotApplied ? ', snapshot updated' : ''}',
              lastSyncedAt: DateTime.now().toUtc(),
            ),
          );
          return result;
        }
        lastError = result?.error;
      }
      if (relayError == null && relayService != null) {
        _setStatus(
          SyncStatus(
            phase: SyncStatusPhase.upToDate,
            message:
                'Relay synced — sent $sentCount, received $receivedCount, '
                'applied $appliedCount'
                '${snapshotApplied ? ', snapshot updated' : ''}. '
                'Direct sync will retry.',
            lastSyncedAt: DateTime.now().toUtc(),
            error: lastError,
          ),
        );
        _scheduleRetry();
        return null;
      }
      _attempt++;
      _setStatus(
        SyncStatus(
          phase: SyncStatusPhase.error,
          message: 'Sync failed. Will retry shortly.',
          error: relayError ?? lastError,
        ),
      );
      _scheduleRetry();
      return null;
    } catch (error, stackTrace) {
      AppLogger.error(
        operation: 'sync.discover',
        error: error,
        stackTrace: stackTrace,
      );
      _attempt++;
      _setStatus(
        SyncStatus(
          phase: SyncStatusPhase.error,
          message: 'Sync failed.',
          error: error,
        ),
      );
      _scheduleRetry();
      return null;
    } finally {
      _syncing = false;
    }
  }

  /// Best-effort: pushes this device's shop data key to every other approved
  /// device. This lets brothers sharing one account (and newly invited
  /// members) receive the encryption key automatically once their device is
  /// approved, without a manual "re-send key" step. Failures are swallowed so
  /// they never block synchronization.
  Future<void> _shareShopKeyWithPeers(
    Map<String, DevicePublicKeys> peers,
  ) async {
    try {
      final hasKey = await keyManager.hasShopDataKey(shopId);
      if (!hasKey) return;
      for (final entry in peers.entries) {
        if (entry.key == deviceId || _sharedKeyDeviceIds.contains(entry.key)) {
          continue;
        }
        try {
          final wrapped = await keyManager.wrapShopDataKey(
            shopId: shopId,
            recipientX25519PublicKey: base64Decode(entry.value.x25519PublicKey),
          );
          await keyExchangeRepository.publishKeyWrap(
            shopId: shopId,
            toDeviceId: entry.key,
            material: wrapped,
          );
          _sharedKeyDeviceIds.add(entry.key);
        } catch (_) {
          // A peer may still be mid-setup; skip and try others.
        }
      }
    } catch (_) {
      // Key sharing is best-effort and must never break synchronization.
    }
  }

  void _scheduleRetry() {
    if (_stopped || _retryTimer?.isActive == true) return;
    _retryTimer = Timer(_nextBackoff, () {
      _retryTimer = null;
      if (!_stopped) {
        unawaited(syncNow());
      }
    });
  }

  Duration get _nextBackoff {
    final base = _minBackoff.inMilliseconds * pow(2, min(_attempt, 8));
    final capped = min(base, _maxBackoff.inMilliseconds.toDouble());
    final jitter = Random().nextDouble() * 0.3 * capped;
    return Duration(milliseconds: (capped + jitter).round());
  }

  Future<SyncSessionResult?> _dialPeer({
    required String peerDeviceId,
    required String peerPublicKey,
    required String myPublicKey,
  }) async {
    final sessionId = _uuid.v4();
    _setStatus(
      const SyncStatus(
        phase: SyncStatusPhase.connecting,
        message: 'Connecting to a peer…',
      ),
    );
    final engine = PeerSyncEngine(
      shopId: shopId,
      myDeviceId: deviceId,
      myEd25519PublicKey: myPublicKey,
      peerDeviceId: peerDeviceId,
      peerEd25519PublicKey: peerPublicKey,
      ledger: ledger,
      keyManager: keyManager,
      isInitiator: true,
      sessionId: sessionId,
    );
    try {
      final transport = await transportFactory.connect(
        shopId: shopId,
        localDeviceId: deviceId,
        remoteDeviceId: peerDeviceId,
        sessionId: sessionId,
      );
      _setStatus(
        const SyncStatus(
          phase: SyncStatusPhase.authenticating,
          message: 'Securing connection…',
        ),
      );
      final result = await engine.run(transport);
      await transport.close();
      return result;
    } catch (error) {
      return SyncSessionResult(phase: SyncSessionPhase.failed, error: error);
    }
  }

  void _onSignal(CoordinationSignal signal) {
    if (_stopped) return;
    if (signal.type != 'offer') return;
    final sessionId = signal.sessionId;
    if (sessionId == null || sessionId.isEmpty) return;
    if (_activeSessions.containsKey(sessionId)) return;
    final future = _handleIncomingOffer(signal).whenComplete(() {
      _activeSessions.remove(sessionId);
    });
    _activeSessions[sessionId] = future;
  }

  Future<void> _handleIncomingOffer(CoordinationSignal offer) async {
    try {
      final myPublicKey = await keyManager.currentEd25519PublicKey();
      final peers = await keyExchangeRepository.fetchApprovedDeviceKeys(shopId);
      final peer = peers[offer.fromDeviceId];
      if (peer == null) return; // Not an approved peer.

      final transport = await transportFactory.acceptOffer(offer);
      if (transport == null) return;

      final engine = PeerSyncEngine(
        shopId: shopId,
        myDeviceId: deviceId,
        myEd25519PublicKey: myPublicKey,
        peerDeviceId: offer.fromDeviceId,
        peerEd25519PublicKey: peer.ed25519PublicKey,
        ledger: ledger,
        keyManager: keyManager,
        isInitiator: false,
        sessionId: offer.sessionId!,
      );
      _setStatus(
        const SyncStatus(
          phase: SyncStatusPhase.synchronizing,
          message: 'Receiving updates from a peer…',
        ),
      );
      final result = await engine.run(transport);
      await transport.close();
      if (result.isSuccessful) {
        _setStatus(
          SyncStatus(
            phase: SyncStatusPhase.upToDate,
            message:
                'Up to date — sent ${result.sentCount}, received '
                '${result.receivedCount}, applied ${result.appliedCount}',
            lastSyncedAt: DateTime.now().toUtc(),
          ),
        );
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        operation: 'sync.accept_offer',
        error: error,
        stackTrace: stackTrace,
      );
      _setStatus(
        SyncStatus(
          phase: SyncStatusPhase.error,
          message: 'Sync failed while receiving updates.',
          error: error,
        ),
      );
    }
  }

  void _setStatus(SyncStatus status) {
    _current = status;
    if (!_status.isClosed) _status.add(status);
  }
}
