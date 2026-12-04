Future<String> downloadAndInstallApkImpl(
  String apkUrl, {
  required void Function(double progress) onProgress,
}) async {
  throw UnsupportedError('APK download installer is only supported on Android.');
}
