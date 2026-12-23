import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/core/security/app_lock_controller.dart';
import 'package:khata_app/core/security/secret_store.dart';

void main() {
  test('app lock is enabled only after device authentication', () async {
    final authenticator = _FakeAuthenticator();
    final controller = AppLockController(
      secretStore: InMemorySecretStore(),
      authenticator: authenticator,
    );

    authenticator.result = false;
    expect(await controller.enable(), isFalse);
    expect(controller.isEnabled, isFalse);

    authenticator.result = true;
    expect(await controller.enable(), isTrue);
    expect(controller.isEnabled, isTrue);
  });

  test('disabling app lock also requires device authentication', () async {
    final authenticator = _FakeAuthenticator()..result = true;
    final controller = AppLockController(
      secretStore: InMemorySecretStore(),
      authenticator: authenticator,
    );
    await controller.enable();

    authenticator.result = false;
    expect(await controller.disable(), isFalse);
    expect(controller.isEnabled, isTrue);

    authenticator.result = true;
    expect(await controller.disable(), isTrue);
    expect(controller.isEnabled, isFalse);
  });
}

class _FakeAuthenticator implements DeviceAuthenticator {
  bool supported = true;
  bool result = true;

  @override
  Future<bool> authenticate() async => result;

  @override
  Future<bool> isSupported() async => supported;
}
