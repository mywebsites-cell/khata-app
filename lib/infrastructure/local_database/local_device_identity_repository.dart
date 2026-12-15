import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/errors/app_exception.dart';
import '../../features/synchronization/domain/device_identity.dart';
import '../../features/synchronization/domain/device_identity_repository.dart';
import 'khata_database.dart';
import 'local_database_error_mapper.dart';

class LocalDeviceIdentityRepository implements DeviceIdentityRepository {
  LocalDeviceIdentityRepository(this._database);

  static const _uuid = Uuid();
  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );
  static const _storageKey = 'khata.installation.device_id';

  final KhataDatabase _database;

  @override
  Future<DeviceIdentity> loadOrCreateIdentity() {
    return LocalDatabaseErrorMapper.protect<DeviceIdentity>(
      operation: 'local_device_identity.load',
      fallbackMessage: 'Unable to initialize this device.',
      action: () async {
        return _database.transaction(() async {
          String? secureId;
          var secureStorageAvailable = true;
          try {
            secureId = await _secureStorage.read(key: _storageKey);
          } catch (_) {
            secureStorageAvailable = false;
          }
          var identity = await (_database.select(
            _database.localDeviceIdentities,
          )..where((row) => row.id.equals(1))).getSingleOrNull();
          if (secureId == null || secureId.isEmpty) {
            secureId = identity?.deviceId ?? _uuid.v4();
            if (secureStorageAvailable) {
              try {
                await _secureStorage.write(key: _storageKey, value: secureId);
              } catch (_) {
                secureStorageAvailable = false;
              }
            }
          }
          if (identity == null) {
            await _database
                .into(_database.localDeviceIdentities)
                .insert(
                  LocalDeviceIdentitiesCompanion.insert(
                    id: const Value(1),
                    deviceId: secureId,
                    createdAtUtcMicros: DateTime.now()
                        .toUtc()
                        .microsecondsSinceEpoch,
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
            identity = await (_database.select(
              _database.localDeviceIdentities,
            )..where((row) => row.id.equals(1))).getSingle();
          }
          if (secureStorageAvailable && identity.deviceId != secureId) {
            throw const AppException(
              AppErrorCategory.authorization,
              'This installation identity changed. Sign-in requires administrator review.',
            );
          }
          return DeviceIdentity(id: identity.deviceId);
        });
      },
    );
  }
}
