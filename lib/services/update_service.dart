import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'update_installer_stub.dart'
    if (dart.library.io) 'update_installer_io.dart' as installer;

class AppUpdateInfo {
  final String version;
  final int buildNumber;
  final String apkUrl;
  final String releasesPageUrl;
  final String releaseNotes;
  final bool hasApkAsset;

  const AppUpdateInfo({
    required this.version,
    required this.buildNumber,
    required this.apkUrl,
    required this.releasesPageUrl,
    required this.releaseNotes,
    required this.hasApkAsset,
  });
}

class UpdateService {
  static const String currentVersion =
      String.fromEnvironment('APP_VERSION', defaultValue: '2.1.0');
  static const int currentBuildNumber =
      int.fromEnvironment('APP_BUILD_NUMBER', defaultValue: 1);
  static const String githubRepo = String.fromEnvironment(
    'GITHUB_REPO',
    defaultValue: 'sanjide003/arabi-malayalam-studio',
  );

  static String get releasesPageUrl => 'https://github.com/$githubRepo/releases';

  static String get versionJsonUrl =>
      'https://github.com/$githubRepo/releases/latest/download/version.json';

  static String get githubApiLatestUrl =>
      'https://api.github.com/repos/$githubRepo/releases/latest';

  static Future<AppUpdateInfo?> checkForUpdate({bool includeCurrentForWeb = false}) async {
    try {
      final res = await http
          .get(Uri.parse(versionJsonUrl))
          .timeout(const Duration(seconds: 7));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final remoteBuild = (data['buildNumber'] as num?)?.toInt() ?? 0;
        final remoteVersion = (data['version'] as String?) ?? currentVersion;
        final apkUrl = (data['apkUrl'] as String?) ?? '';
        final notes =
            (data['releaseNotes'] as String?) ?? 'New version available.';

        if (apkUrl.isNotEmpty &&
            (includeCurrentForWeb || remoteBuild > currentBuildNumber)) {
          return AppUpdateInfo(
            version: remoteVersion,
            buildNumber: remoteBuild,
            apkUrl: apkUrl,
            releasesPageUrl: releasesPageUrl,
            releaseNotes: notes,
            hasApkAsset: true,
          );
        }
      }
    } catch (_) {}

    try {
      final apiRes = await http
          .get(
            Uri.parse(githubApiLatestUrl),
            headers: {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 7));
      if (apiRes.statusCode == 200) {
        final rel = jsonDecode(apiRes.body) as Map<String, dynamic>;
        final assets = (rel['assets'] as List<dynamic>?) ?? const [];
        String apkUrl = '';
        for (final item in assets) {
          if (item is Map<String, dynamic>) {
            final name = ((item['name'] as String?) ?? '').toLowerCase();
            if (name == 'arabi-malayalam-studio.apk') {
              apkUrl = (item['browser_download_url'] as String?) ?? '';
              break;
            }
            if (apkUrl.isEmpty && name.endsWith('.apk')) {
              apkUrl = (item['browser_download_url'] as String?) ?? '';
            }
          }
        }
        final tag = ((rel['tag_name'] as String?) ?? currentVersion)
            .replaceFirst(RegExp(r'^v', caseSensitive: false), '');
        if (apkUrl.isNotEmpty && includeCurrentForWeb) {
          return AppUpdateInfo(
            version: tag,
            buildNumber: currentBuildNumber,
            apkUrl: apkUrl,
            releasesPageUrl: (rel['html_url'] as String?) ?? releasesPageUrl,
            releaseNotes: (rel['body'] as String?)?.trim().isNotEmpty == true
                ? (rel['body'] as String).trim()
                : 'Direct Android APK release is ready.',
            hasApkAsset: true,
          );
        }
      }
    } catch (_) {}

    if (includeCurrentForWeb) {
      return AppUpdateInfo(
        version: currentVersion,
        buildNumber: currentBuildNumber,
        apkUrl: '',
        releasesPageUrl: releasesPageUrl,
        releaseNotes:
            'No compiled APK release is published on GitHub yet. Visit GitHub Releases to check workflow builds.',
        hasApkAsset: false,
      );
    }
    return null;
  }

  static Future<String> downloadAndInstallApk(
    String apkUrl, {
    required void Function(double progress) onProgress,
  }) {
    if (kIsWeb) {
      throw UnsupportedError('APK installation is available on Android.');
    }
    return installer.downloadAndInstallApkImpl(apkUrl, onProgress: onProgress);
  }
}
