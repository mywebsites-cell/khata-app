import 'package:drift/drift.dart';

import '../../features/account/domain/account_repository.dart';
import 'khata_database.dart';
import 'local_database_error_mapper.dart';

class LocalAccountRepository implements AccountRepository {
  LocalAccountRepository(this._database);

  final KhataDatabase _database;

  @override
  Future<void> ensureAccountExists(String accountId) {
    return LocalDatabaseErrorMapper.protect<void>(
      operation: 'local_account.ensure',
      fallbackMessage: 'Unable to prepare this shop on this device.',
      action: () async {
        await _database
            .into(_database.shops)
            .insert(
              ShopsCompanion.insert(id: accountId, updatedAtUtcMicros: 0),
              mode: InsertMode.insertOrIgnore,
            );
      },
    );
  }
}
