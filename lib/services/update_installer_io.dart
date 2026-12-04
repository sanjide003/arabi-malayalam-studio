import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

Future<String> downloadAndInstallApkImpl(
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
    final dir =
        await getExternalStorageDirectory() ?? await getTemporaryDirectory();
    final file = File('${dir.path}/arabi-malayalam-studio-update.apk');
    if (await file.exists()) {
      await file.delete();
    }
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

    if (!await file.exists() || await file.length() < 1024) {
      throw Exception('Downloaded APK file is incomplete. Please try again.');
    }
    onProgress(1.0);

    final result = await OpenFilex.open(
      file.path,
      type: 'application/vnd.android.package-archive',
    );
    if (result.type != ResultType.done) {
      if (result.type == ResultType.permissionDenied) {
        throw Exception(
          'Please enable "Allow unknown apps to be installed" for Arabi-Malayalam Studio in Settings and tap Update again.',
        );
      }
      throw Exception(
        result.message.isNotEmpty
            ? result.message
            : 'Could not launch Android package installer.',
      );
    }
    return result.message;
  } finally {
    client.close();
  }
}
