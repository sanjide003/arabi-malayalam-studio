import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

class AppUpdateInfo {
  final String version;
  final int buildNumber;
  final String apkUrl;
  final String releaseNotes;

  const AppUpdateInfo({
    required this.version,
    required this.buildNumber,
    required this.apkUrl,
    required this.releaseNotes,
  });
}

class UpdateService {
  // Automatically injected by GitHub Actions on every build
  static const String currentVersion =
      String.fromEnvironment('APP_VERSION', defaultValue: '2.1.0');
  static const int currentBuildNumber =
      int.fromEnvironment('APP_BUILD_NUMBER', defaultValue: 1);
  static const String githubRepo =
      String.fromEnvironment('GITHUB_REPO', defaultValue: '');

  static String get versionJsonUrl => githubRepo.isEmpty
      ? ''
      : 'https://github.com/$githubRepo/releases/latest/download/version.json';

  static Future<AppUpdateInfo?> checkForUpdate() async {
    if (versionJsonUrl.isEmpty) return null;
    try {
      final res = await http
          .get(Uri.parse(versionJsonUrl))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final remoteBuild = (data['buildNumber'] as num?)?.toInt() ?? 0;
      final remoteVersion = (data['version'] as String?) ?? currentVersion;
      final apkUrl = (data['apkUrl'] as String?) ?? '';
      final notes = (data['releaseNotes'] as String?) ?? 'New version available.';

      if (remoteBuild > currentBuildNumber && apkUrl.isNotEmpty) {
        return AppUpdateInfo(
          version: remoteVersion,
          buildNumber: remoteBuild,
          apkUrl: apkUrl,
          releaseNotes: notes,
        );
      }
    } catch (_) {}
    return null;
  }

  static Future<String> downloadAndInstallApk(
    String apkUrl, {
    required void Function(double progress) onProgress,
  }) async {
    final client = http.Client();
    try {
      final req = http.Request('GET', Uri.parse(apkUrl));
      final streamed = await client.send(req);
      if (streamed.statusCode != 200) {
        throw Exception('Download failed (HTTP ${streamed.statusCode})');
      }
      final total = streamed.contentLength ?? 0;
      final dir = await getExternalStorageDirectory() ?? await getTemporaryDirectory();
      final file = File('${dir.path}/arabi-malayalam-studio-update.apk');
      final sink = file.openWrite();

      int received = 0;
      await for (final chunk in streamed.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) {
          onProgress((received / total).clamp(0.0, 1.0));
        }
      }
      await sink.flush();
      await sink.close();
      onProgress(1.0);

      final result = await OpenFilex.open(
        file.path,
        type: 'application/vnd.android.package-archive',
      );
      return result.message;
    } finally {
      client.close();
    }
  }
}
