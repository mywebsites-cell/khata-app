import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

import 'secret_store.dart';

abstract interface class DeviceAuthenticator {
  Future<bool> isSupported();

  Future<bool> authenticate();
}

class LocalDeviceAuthenticator implements DeviceAuthenticator {
  LocalDeviceAuthenticator(this._localAuthentication);

  final LocalAuthentication _localAuthentication;

  @override
  Future<bool> isSupported() => _localAuthentication.isDeviceSupported();

  @override
  Future<bool> authenticate() {
    return _localAuthentication.authenticate(
      localizedReason: 'Unlock Shop Khata',
      persistAcrossBackgrounding: true,
    );
  }
}

class AppLockController extends ChangeNotifier {
  AppLockController({
    required SecretStore secretStore,
    required DeviceAuthenticator authenticator,
  }) : _secretStore = secretStore,
       _authenticator = authenticator;

  static const _enabledKey = 'app_lock.enabled.v1';

  final SecretStore _secretStore;
  final DeviceAuthenticator _authenticator;

  bool _enabled = false;
  bool _loaded = false;
  bool _authenticating = false;

  bool get isEnabled => _enabled;
  bool get isLoaded => _loaded;
  bool get isAuthenticating => _authenticating;

  Future<void> load() async {
    if (_loaded) return;
    _enabled = await _secretStore.read(_enabledKey) == 'true';
    _loaded = true;
    notifyListeners();
  }

  Future<bool> enable() async {
    await load();
    if (!await _authenticator.isSupported()) {
      throw StateError(
        'Set up a screen lock, fingerprint, or face unlock on this phone first.',
      );
    }
    if (!await authenticate()) return false;
    await _secretStore.write(_enabledKey, 'true');
    _enabled = true;
    notifyListeners();
    return true;
  }

  Future<bool> disable() async {
    await load();
    if (!_enabled || !await authenticate()) return false;
    await _secretStore.delete(_enabledKey);
    _enabled = false;
    notifyListeners();
    return true;
  }

  Future<bool> authenticate() async {
    _authenticating = true;
    notifyListeners();
    try {
      return await _authenticator.authenticate();
    } finally {
      _authenticating = false;
      notifyListeners();
    }
  }
}
