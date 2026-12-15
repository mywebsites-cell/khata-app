import 'dart:typed_data';

import '../../customers/domain/customer.dart';
import '../../settings/domain/shop_settings.dart';
import '../../transactions/domain/due_entry.dart';

class ShopSettingsSnapshot {
  const ShopSettingsSnapshot({required this.settings, required this.updatedAt});

  final ShopSettings settings;
  final DateTime updatedAt;
}

class BootstrapEntry {
  const BootstrapEntry({required this.customerId, required this.entry});

  final String customerId;
  final DueEntry entry;
}

class ShopBootstrapResult {
  const ShopBootstrapResult.completed() : isComplete = true, message = null;

  const ShopBootstrapResult.incomplete(this.message) : isComplete = false;

  final bool isComplete;
  final String? message;
}

abstract interface class ShopBootstrapService {
  Future<ShopBootstrapResult> bootstrap(String accountId);
}

abstract interface class ShopBootstrapRemoteDataSource {
  Future<ShopSettingsSnapshot?> fetchSettings(String accountId);

  Future<List<Customer>> fetchCustomersPage({
    required String accountId,
    required String? afterId,
    required int pageSize,
  });

  Future<List<BootstrapEntry>> fetchEntriesPage({
    required String accountId,
    required String? afterId,
    required int pageSize,
  });

  Future<Uint8List> downloadAttachment(String publicUrl);
}
