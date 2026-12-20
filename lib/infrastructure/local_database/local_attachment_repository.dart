import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../core/logging/app_logger.dart';
import '../../features/attachments/domain/attachment_payload.dart';
import '../../features/attachments/domain/attachment_repository.dart';
import 'local_attachment_store.dart';

class LocalAttachmentRepository
    implements AttachmentRepository, LocalAttachmentStore {
  LocalAttachmentRepository();

  static const _uuid = Uuid();

  @override
  Future<String> uploadCustomerPhoto({
    required String accountId,
    required String customerId,
    required AttachmentPayload payload,
  }) => saveAttachment(payload);

  @override
  Future<String> uploadReceipt({
    required String accountId,
    required String customerId,
    required String entryId,
    required AttachmentPayload payload,
  }) => saveAttachment(payload);

  @override
  Future<String> saveAttachment(AttachmentPayload payload) async {
    final extension = switch (payload.contentType) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => 'jpg',
    };
    return _writeBytes(
      payload.bytes,
      path.join('uploads', '${_uuid.v4()}.$extension'),
      operation: 'attachments.save_local',
    );
  }

  @override
  Future<String> saveImportedAttachment(
    List<int> bytes, {
    required String stableKey,
    String contentType = 'image/jpeg',
  }) {
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(stableKey)) {
      throw const AppException(
        AppErrorCategory.validation,
        'The imported attachment identifier is invalid.',
      );
    }
    final extension = switch (contentType) {
      'image/jpeg' => 'jpg',
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => throw const AppException(
        AppErrorCategory.validation,
        'The imported image type is not supported.',
      ),
    };
    return _writeBytes(
      bytes,
      path.join('imports', '$stableKey.$extension'),
      operation: 'attachments.import_local',
    );
  }

  Future<String> _writeBytes(
    List<int> bytes,
    String relativePath, {
    required String operation,
  }) async {
    File? temporaryFile;
    try {
      final directory = await _attachmentsDirectory();
      final target = File(path.join(directory.path, relativePath));
      await target.parent.create(recursive: true);
      temporaryFile = File('${target.path}.${_uuid.v4()}.tmp');
      await temporaryFile.writeAsBytes(bytes, flush: true);
      if (await target.exists()) await target.delete();
      await temporaryFile.rename(target.path);
      return target.path;
    } catch (error, stackTrace) {
      if (temporaryFile != null && await temporaryFile.exists()) {
        await temporaryFile.delete();
      }
      AppLogger.error(
        operation: operation,
        error: error,
        stackTrace: stackTrace,
      );
      throw AppException(
        AppErrorCategory.storage,
        operation == 'attachments.import_local'
            ? 'Unable to save an imported image on this device.'
            : 'Unable to save the image on this device.',
      );
    }
  }

  @override
  Future<void> deleteAttachment(String localPath) async {
    try {
      final directory = await _attachmentsDirectory();
      final root = path.normalize(path.absolute(directory.path));
      final targetPath = path.normalize(path.absolute(localPath));
      final relativePath = path.relative(targetPath, from: root);
      if (relativePath == '.' ||
          relativePath == '..' ||
          relativePath.startsWith('..${path.separator}')) {
        throw const AppException(
          AppErrorCategory.validation,
          'The local attachment path is invalid.',
        );
      }
      final file = File(targetPath);
      if (await file.exists()) await file.delete();
    } on AppException {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        operation: 'attachments.delete_local',
        error: error,
        stackTrace: stackTrace,
      );
      throw const AppException(
        AppErrorCategory.storage,
        'Unable to remove a local image.',
      );
    }
  }

  Future<Directory> _attachmentsDirectory() async {
    final supportDirectory = await getApplicationSupportDirectory();
    return Directory(path.join(supportDirectory.path, 'khata', 'attachments'));
  }
}
