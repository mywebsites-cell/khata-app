import 'dart:typed_data';

import 'coordination_signal.dart';

enum PeerTransportState { connecting, connected, disconnected, failed, closed }

/// A byte-oriented, ordered, reliable peer channel.
///
/// The transport is deliberately unaware of the sync protocol and of
/// cryptography. It carries opaque [Uint8List] frames between two authorized
/// devices. Implementations must preserve ordering and deliver each frame
/// at most once.
abstract interface class PeerTransport {
  Stream<Uint8List> get messages;

  Stream<PeerTransportState> get states;

  PeerTransportState get state;

  /// Whether the connection is currently relayed through TURN rather than a
  /// direct peer path. Used for diagnostics only.
  bool get isRelayed;

  Future<void> send(Uint8List bytes);

  Future<void> close();
}

/// Creates peer transports. Implementations own the WebRTC/signaling details;
/// the rest of the application only depends on [PeerTransport].
abstract interface class PeerTransportFactory {
  /// Initiates a connection to [remoteDeviceId] as the offerer.
  Future<PeerTransport> connect({
    required String shopId,
    required String localDeviceId,
    required String remoteDeviceId,
    required String sessionId,
  });

  /// Builds the responder side of a connection from an incoming offer.
  ///
  /// Returns `null` when the offer cannot or should not be handled (for
  /// example, an expired or duplicate session).
  Future<PeerTransport?> acceptOffer(CoordinationSignal offer);
}
