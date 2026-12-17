import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

/// The latest version advertised by the download site.
@immutable
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.version,
    required this.downloadUrl,
    this.releaseNotes,
  });

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    return AppUpdateInfo(
      version: json['version'] as String? ?? '0.0.0',
      downloadUrl: json['downloadUrl'] as String? ?? '',
      releaseNotes: json['releaseNotes'] as String?,
    );
  }

  /// Full version, e.g. `1.0.2+3`.
  final String version;

  /// Direct APK download URL.
  final String downloadUrl;

  final String? releaseNotes;

  /// Human-friendly version without the build number, e.g. `1.0.2`.
  String get displayVersion => version.split('+').first;
}

/// Checks the download site for a newer app version.
class UpdateCheckService {
  UpdateCheckService({http.Client? client, this.manifestUrl})
    : _client = client ?? http.Client();

  final http.Client _client;

  /// Override point for tests. Defaults to the production download site.
  final String? manifestUrl;

  static const String _defaultManifestUrl =
      'https://khata-app-download-site.vercel.app/version.json';

  String get _url => manifestUrl ?? _defaultManifestUrl;

  /// Returns update info when a newer version is advertised, otherwise null.
  Future<AppUpdateInfo?> checkForUpdate() async {
    final current = await PackageInfo.fromPlatform();
    final currentVersion = '${current.version}+${current.buildNumber}';

    final latest = await _fetchLatest();
    if (latest == null || latest.downloadUrl.isEmpty) return null;
    if (_compare(currentVersion, latest.version) < 0) return latest;
    return null;
  }

  Future<AppUpdateInfo?> _fetchLatest() async {
    try {
      final response = await _client
          .get(Uri.parse(_url))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;
      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) return null;
      return AppUpdateInfo.fromJson(body);
    } catch (_) {
      // Network or parse failure: skip the prompt rather than block startup.
      return null;
    }
  }

  /// Compares two `major.minor.patch[+build]` versions.
  @visibleForTesting
  static int compare(String a, String b) => _compare(a, b);

  static int _compare(String a, String b) {
    final av = _parse(a);
    final bv = _parse(b);
    for (var i = 0; i < av.length; i++) {
      if (av[i] != bv[i]) return av[i].compareTo(bv[i]);
    }
    return 0;
  }

  static List<int> _parse(String version) {
    final segments = version.split('+');
    final core = segments[0]
        .split('.')
        .map((part) => int.tryParse(part) ?? 0)
        .toList();
    final build =
        segments.length > 1 ? (int.tryParse(segments[1]) ?? 0) : 0;
    final numbers = [0, 0, 0, build];
    for (var i = 0; i < core.length && i < 3; i++) {
      numbers[i] = core[i];
    }
    return numbers;
  }
}
