import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../features/synchronization/domain/coordination_signal.dart';
import '../../features/synchronization/domain/peer_transport.dart';
import '../../features/synchronization/domain/remote_coordination_service.dart';
import '../../features/synchronization/domain/sync_message_codec.dart';

const _dataChannelLabel = 'khata-sync';
const _connectionTimeout = Duration(seconds: 45);

/// WebRTC DataChannel implementation of [PeerTransport].
///
/// Only the transport and signaling concerns live here. The sync engine
/// (`PeerSyncEngine`) owns the protocol, crypto, and application of events.
/// STUN servers enable NAT traversal; a TURN relay can be supplied through
/// [WebRtcPeerTransportFactory.iceServers] for symmetric-NAT fallback.
class WebRtcPeerTransport implements PeerTransport {
  WebRtcPeerTransport._(
    this._peerConnection,
    this._signalsSub,
    this._onConnected,
  ) {
    _peerConnection.onConnectionState = _onConnectionState;
    _peerConnection.onDataChannel = _onRemoteDataChannel;
  }

  final RTCPeerConnection _peerConnection;
  final StreamSubscription<CoordinationSignal> _signalsSub;
  final void Function() _onConnected;
  final _messages = StreamController<Uint8List>();
  final _states = StreamController<PeerTransportState>.broadcast();

  RTCDataChannel? _channel;
  PeerTransportState _state = PeerTransportState.connecting;
  bool _closed = false;

  @override
  Stream<Uint8List> get messages => _messages.stream;

  @override
  Stream<PeerTransportState> get states => _states.stream;

  @override
  PeerTransportState get state => _state;

  /// Diagnostic-only flag. TURN relay detection is not implemented; the app
  /// does not currently depend on this value for correctness.
  @override
  bool get isRelayed => false;

  @override
  Future<void> send(Uint8List bytes) async {
    final channel = _channel;
    if (channel == null) {
      throw const SyncProtocolException('data channel not open');
    }
    await channel.send(RTCDataChannelMessage.fromBinary(bytes));
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _signalsSub.cancel();
    final channel = _channel;
    if (channel != null) {
      try {
        await channel.close();
      } catch (_) {
        // Channel may already be closed by the remote peer.
      }
    }
    try {
      await _peerConnection.close();
    } catch (_) {
      // Ignore double-close.
    }
    try {
      await _peerConnection.dispose();
    } catch (_) {
      // Ignore platform disposal errors.
    }
    if (!_messages.isClosed) await _messages.close();
    if (!_states.isClosed) await _states.close();
  }

  void _attachChannel(RTCDataChannel channel) {
    _channel = channel;
    channel.onMessage = (message) {
      if (_messages.isClosed) return;
      if (message.isBinary) {
        _messages.add(message.binary);
      } else {
        _messages.add(Uint8List.fromList(utf8.encode(message.text)));
      }
    };
    channel.onDataChannelState = (state) {
      _setState(_mapDataChannelState(state));
      if (state == RTCDataChannelState.RTCDataChannelOpen) {
        _onConnected();
      } else if (state == RTCDataChannelState.RTCDataChannelClosed ||
          state == RTCDataChannelState.RTCDataChannelClosing) {
        if (!_messages.isClosed) _messages.close();
      }
    };
  }

  void _onRemoteDataChannel(RTCDataChannel channel) {
    _attachChannel(channel);
  }

  void _onConnectionState(RTCPeerConnectionState state) {
    if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
        state == RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
      _setState(PeerTransportState.failed);
      if (!_messages.isClosed) _messages.close();
    }
  }

  void _setState(PeerTransportState state) {
    if (_state == state) return;
    _state = state;
    if (!_states.isClosed) _states.add(state);
  }

  static PeerTransportState _mapDataChannelState(RTCDataChannelState state) {
    return switch (state) {
      RTCDataChannelState.RTCDataChannelConnecting =>
        PeerTransportState.connecting,
      RTCDataChannelState.RTCDataChannelOpen => PeerTransportState.connected,
      RTCDataChannelState.RTCDataChannelClosing ||
      RTCDataChannelState.RTCDataChannelClosed => PeerTransportState.closed,
    };
  }
}

/// Creates WebRTC peer transports, exchanging SDP/ICE through a
/// [RemoteCoordinationService].
class WebRtcPeerTransportFactory implements PeerTransportFactory {
  WebRtcPeerTransportFactory({
    required RemoteCoordinationService coordination,
    List<Map<String, dynamic>>? iceServers,
  }) : _coordination = coordination,
       _iceServers = iceServers ?? defaultIceServers;

  final RemoteCoordinationService _coordination;
  final List<Map<String, dynamic>> _iceServers;

  static const List<Map<String, dynamic>> defaultIceServers = [
    {'urls': 'stun:stun.l.google.com:19302'},
    {'urls': 'stun:stun1.l.google.com:19302'},
  ];

  @override
  Future<PeerTransport> connect({
    required String shopId,
    required String localDeviceId,
    required String remoteDeviceId,
    required String sessionId,
  }) {
    return _negotiate(
      shopId: shopId,
      localDeviceId: localDeviceId,
      remoteDeviceId: remoteDeviceId,
      sessionId: sessionId,
      isInitiator: true,
      remoteOffer: null,
    );
  }

  @override
  Future<PeerTransport?> acceptOffer(CoordinationSignal offer) {
    if (offer.type != 'offer') return Future.value(null);
    final sessionId = offer.sessionId;
    if (sessionId == null || sessionId.isEmpty) return Future.value(null);
    return _negotiate(
      shopId: offer.shopId,
      localDeviceId: offer.toDeviceId,
      remoteDeviceId: offer.fromDeviceId,
      sessionId: sessionId,
      isInitiator: false,
      remoteOffer: offer,
    );
  }

  Future<PeerTransport> _negotiate({
    required String shopId,
    required String localDeviceId,
    required String remoteDeviceId,
    required String sessionId,
    required bool isInitiator,
    required CoordinationSignal? remoteOffer,
  }) async {
    final peerConnection = await createPeerConnection({
      'iceServers': _iceServers,
      'sdpSemantics': 'unified-plan',
    });

    final connected = Completer<void>();
    var settled = false;
    void settle() {
      if (settled) return;
      settled = true;
      if (!connected.isCompleted) connected.complete();
    }

    late final WebRtcPeerTransport transport;

    peerConnection.onIceCandidate = (candidate) {
      final serialized = candidate.candidate;
      if (serialized == null || serialized.isEmpty) return;
      _coordination.sendSignal(
        CoordinationSignal(
          shopId: shopId,
          fromDeviceId: localDeviceId,
          toDeviceId: remoteDeviceId,
          type: 'ice',
          sessionId: sessionId,
          payload: {
            'candidate': serialized,
            'sdp_mid': candidate.sdpMid,
            'sdp_mline_index': candidate.sdpMLineIndex,
          },
        ),
      );
    };

    final sub = _coordination
        .watchSignals(shopId: shopId, deviceId: localDeviceId)
        .listen((signal) {
      if (signal.sessionId != sessionId) return;
      if (signal.fromDeviceId != remoteDeviceId) return;
      if (signal.type == 'ice') {
        final candidate = signal.payload['candidate'];
        if (candidate is! String || candidate.isEmpty) return;
        peerConnection.addCandidate(
          RTCIceCandidate(
            candidate,
            signal.payload['sdp_mid'] as String?,
            signal.payload['sdp_mline_index'] as int?,
          ),
        );
      } else if (isInitiator && signal.type == 'answer') {
        peerConnection.setRemoteDescription(
          RTCSessionDescription(
            signal.payload['sdp'] as String?,
            signal.payload['type'] as String? ?? 'answer',
          ),
        );
      }
    });

    transport = WebRtcPeerTransport._(peerConnection, sub, settle);

    try {
      if (isInitiator) {
        final channel = await peerConnection.createDataChannel(
          _dataChannelLabel,
          RTCDataChannelInit()..ordered = true,
        );
        transport._attachChannel(channel);
        final offer = await peerConnection.createOffer();
        await peerConnection.setLocalDescription(offer);
        await _coordination.sendSignal(
          CoordinationSignal(
            shopId: shopId,
            fromDeviceId: localDeviceId,
            toDeviceId: remoteDeviceId,
            type: 'offer',
            sessionId: sessionId,
            payload: {'sdp': offer.sdp, 'type': offer.type},
          ),
        );
      } else {
        final offer = remoteOffer!;
        await peerConnection.setRemoteDescription(
          RTCSessionDescription(
            offer.payload['sdp'] as String?,
            offer.payload['type'] as String? ?? 'offer',
          ),
        );
        final answer = await peerConnection.createAnswer();
        await peerConnection.setLocalDescription(answer);
        await _coordination.sendSignal(
          CoordinationSignal(
            shopId: shopId,
            fromDeviceId: localDeviceId,
            toDeviceId: remoteDeviceId,
            type: 'answer',
            sessionId: sessionId,
            payload: {'sdp': answer.sdp, 'type': answer.type},
          ),
        );
      }

      await connected.future.timeout(_connectionTimeout);
      await sub.cancel();
      return transport;
    } catch (_) {
      await sub.cancel();
      await transport.close();
      rethrow;
    }
  }
}
