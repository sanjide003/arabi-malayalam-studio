import 'dart:ui' show FontFeature;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'engine/arabi_malayalam_engine.dart';
import 'engine/manglish_engine.dart';
import 'engine/suggestion_engine.dart';
import 'services/update_service.dart';
import 'widgets/arabi_keyboard.dart';
import 'widgets/handwriting_pad.dart';

void main() {
  runApp(const ArabiMalayalamApp());
}

class ArabiMalayalamApp extends StatelessWidget {
  const ArabiMalayalamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arabi-Malayalam Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF064E3B),
          surface: const Color(0xFFF6F5F0),
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F5F0),
      ),
      home: const StudioHomePage(),
    );
  }
}

class StudioHomePage extends StatefulWidget {
  const StudioHomePage({super.key});

  @override
  State<StudioHomePage> createState() => _StudioHomePageState();
}

class _StudioHomePageState extends State<StudioHomePage> {
  final TextEditingController _arabiController = TextEditingController();
  final TextEditingController _manglishController = TextEditingController();
  final TextEditingController _malayalamController = TextEditingController();
  final FocusNode _arabiFocusNode = FocusNode();

  int _tabIndex = 0;
  double _outputFontSize = 30;
  bool _useFa = false;
  bool _arabicDigits = true;
  bool _showGuide = false;
  String _committedPrefix = '';
  String _mlPreview = '';
  List<WordSuggestion> _suggestions = [];
  AppUpdateInfo? _pendingUpdate;
  AppUpdateInfo? _webApkStatus;

  @override
  void initState() {
    super.initState();
    _refreshSuggestions();
    _checkUpdatesSilently();
  }

  @override
  void dispose() {
    _arabiFocusNode.dispose();
    _arabiController.dispose();
    _manglishController.dispose();
    _malayalamController.dispose();
    super.dispose();
  }

  Future<void> _checkUpdatesSilently() async {
    final info = await UpdateService.checkForUpdate(includeCurrentForWeb: kIsWeb);
    if (!mounted || info == null) return;
    if (kIsWeb) {
      setState(() => _webApkStatus = info);
      return;
    }
    setState(() => _pendingUpdate = info);
    _showUpdateDialog(info);
  }

  void _showApkStatusDialog() {
    final info = _webApkStatus;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.android_rounded, color: Color(0xFF064E3B)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Android App v${info?.version ?? UpdateService.currentVersion}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              info == null
                  ? 'Checking GitHub Releases for the latest APK...'
                  : info.hasApkAsset
                      ? 'Direct Android APK release is available.'
                      : info.releaseNotes,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            const Text(
              'Release URL (tap Copy):',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF57534E)),
            ),
            const SizedBox(height: 4),
            SelectableText(
              (info != null && info.hasApkAsset)
                  ? info.apkUrl
                  : UpdateService.releasesPageUrl,
              style: const TextStyle(fontSize: 12, color: Color(0xFF064E3B)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _checkUpdatesSilently();
              if (mounted) _showSnack('Checked GitHub Releases');
            },
            child: const Text('Refresh'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF064E3B)),
            onPressed: () {
              final url = (info != null && info.hasApkAsset)
                  ? info.apkUrl
                  : UpdateService.releasesPageUrl;
              _copyText(url, 'Copied GitHub APK link');
              Navigator.pop(ctx);
            },
            icon: const Icon(Icons.copy_rounded, size: 15),
            label: Text((info != null && info.hasApkAsset) ? 'Copy APK Link' : 'Copy Releases Link'),
          ),
        ],
      ),
    );
  }

  void _showUpdateDialog(AppUpdateInfo info) {
    double progress = 0;
    bool downloading = false;
    String? errorMsg;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.system_update_rounded, color: Color(0xFF064E3B)),
              const SizedBox(width: 8),
              Expanded(child: Text('Update Available (v${info.version})', style: const TextStyle(fontSize: 16))),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(info.releaseNotes, style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: const Text(
                  'Tip: Enable "Allow unknown apps" when prompted. If Android says "package conflicts with an existing package", uninstall the older version once and install this APK.',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF92400E), height: 1.35),
                ),
              ),
              const SizedBox(height: 12),
              if (downloading) ...[
                LinearProgressIndicator(
                  value: progress > 0 ? progress : null,
                  color: const Color(0xFF064E3B),
                ),
                const SizedBox(height: 6),
                Text(
                  progress > 0
                      ? 'Downloading update... ${(progress * 100).round()}%'
                      : 'Connecting to server...',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF57534E)),
                ),
              ],
              if (errorMsg != null) ...[
                const SizedBox(height: 6),
                Text(errorMsg!, style: const TextStyle(fontSize: 12, color: Colors.red)),
              ],
            ],
          ),
          actions: [
            if (!downloading)
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Later'),
              ),
            if (!downloading)
              TextButton(
                onPressed: () {
                  _copyText(info.apkUrl, 'Copied APK link');
                },
                child: const Text('Copy Link'),
              ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF064E3B)),
              onPressed: downloading
                  ? null
                  : () async {
                      setLocal(() {
                        downloading = true;
                        errorMsg = null;
                        progress = 0;
                      });
                      try {
                        await UpdateService.downloadAndInstallApk(
                          info.apkUrl,
                          onProgress: (p) => setLocal(() => progress = p),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        setLocal(() {
                          downloading = false;
                          errorMsg = 'Update failed: $e';
                        });
                      }
                    },
              child: Text(downloading ? 'Downloading...' : 'Update & Install'),
            ),
          ],
        ),
      ),
    );
  }

  void _refreshSuggestions() {
    _suggestions = SuggestionEngine.getSuggestions(
      arabiText: _arabiController.text,
      manglishText: _manglishController.text,
      malayalamText: _malayalamController.text,
      activeTab: _tabIndex,
      useFa: _useFa,
      arabicDigits: _arabicDigits,
    );
  }

  String _joinPrefixAndDraft(String prefix, String converted) {
    if (prefix.isEmpty) return converted;
    if (converted.isEmpty) return prefix;
    final endsSpace = RegExp(r'\s$').hasMatch(prefix);
    final startsSpace = RegExp(r'^\s').hasMatch(converted);
    if (endsSpace || startsSpace) return prefix + converted;
    return '$prefix $converted';
  }

  void _switchTab(int nextTab) {
    if (nextTab == _tabIndex) return;
    setState(() {
      _committedPrefix = _arabiController.text;
      _manglishController.clear();
      _malayalamController.clear();
      _mlPreview = '';
      _tabIndex = nextTab;
      _refreshSuggestions();
    });
  }

  void _moveCaret(String direction) {
    final text = _arabiController.text;
    final len = text.length;
    final sel = _arabiController.selection;
    final curStart = sel.start < 0 ? len : sel.start.clamp(0, len);
    final curEnd = sel.end < 0 ? len : sel.end.clamp(0, len);
    int nextPos = curStart;

    if (direction == 'right') {
      nextPos =
          curStart != curEnd ? curStart : (curStart - 1).clamp(0, len);
    } else if (direction == 'left') {
      nextPos =
          curStart != curEnd ? curEnd : (curEnd + 1).clamp(0, len);
    } else {
      final lines = text.split('\n');
      int lineStart = 0;
      int lineIdx = 0;
      int col = 0;
      for (int i = 0; i < lines.length; i++) {
        final lineEnd = lineStart + lines[i].length;
        if (curStart <= lineEnd || i == lines.length - 1) {
          lineIdx = i;
          col = curStart - lineStart;
          break;
        }
        lineStart = lineEnd + 1;
      }

      if (direction == 'up') {
        if (lineIdx > 0) {
          int prevStart = 0;
          for (int i = 0; i < lineIdx - 1; i++) {
            prevStart += lines[i].length + 1;
          }
          final prevLen = lines[lineIdx - 1].length;
          nextPos = prevStart + (col < prevLen ? col : prevLen);
        } else {
          nextPos = 0;
        }
      } else {
        if (lineIdx < lines.length - 1) {
          int nextStart = 0;
          for (int i = 0; i <= lineIdx; i++) {
            nextStart += lines[i].length + 1;
          }
          final nextLen = lines[lineIdx + 1].length;
          nextPos = nextStart + (col < nextLen ? col : nextLen);
        } else {
          nextPos = len;
        }
      }
    }

    setState(() {
      _arabiController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: nextPos),
      );
    });
    _arabiFocusNode.requestFocus();
  }

  void _syncFromManglish() {
    final ml = ManglishEngine.toMalayalam(_manglishController.text);
    final converted = ArabiMalayalamEngine.malayalamToArabi(
      ml,
      useFa: _useFa,
      arabicDigits: _arabicDigits,
    );
    final full = _joinPrefixAndDraft(_committedPrefix, converted);
    setState(() {
      _mlPreview = ml;
      _arabiController.value = TextEditingValue(
        text: full,
        selection: TextSelection.collapsed(offset: full.length),
      );
      _refreshSuggestions();
    });
  }

  void _syncFromMalayalam() {
    final converted = ArabiMalayalamEngine.malayalamToArabi(
      _malayalamController.text,
      useFa: _useFa,
      arabicDigits: _arabicDigits,
    );
    final full = _joinPrefixAndDraft(_committedPrefix, converted);
    setState(() {
      _arabiController.value = TextEditingValue(
        text: full,
        selection: TextSelection.collapsed(offset: full.length),
      );
      _refreshSuggestions();
    });
  }

  void _applySuggestion(WordSuggestion sug) {
    if (_tabIndex == 0) {
      final cur = _manglishController.text;
      String next;
      if (sug.isContinuation || cur.isEmpty || cur.endsWith(' ') || cur.endsWith('\n')) {
        next = '${cur.trimRight()}${cur.trimRight().isEmpty ? '' : ' '}${sug.manglish} ';
      } else {
        final idx = cur.lastIndexOf(RegExp(r'\s'));
        next = idx == -1 ? '${sug.manglish} ' : '${cur.substring(0, idx + 1)}${sug.manglish} ';
      }
      _manglishController.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
      _syncFromManglish();
    } else if (_tabIndex == 1) {
      final cur = _malayalamController.text;
      String next;
      if (sug.isContinuation || cur.isEmpty || cur.endsWith(' ') || cur.endsWith('\n')) {
        next = '${cur.trimRight()}${cur.trimRight().isEmpty ? '' : ' '}${sug.malayalam} ';
      } else {
        final idx = cur.lastIndexOf(RegExp(r'\s'));
        next = idx == -1 ? '${sug.malayalam} ' : '${cur.substring(0, idx + 1)}${sug.malayalam} ';
      }
      _malayalamController.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
      _syncFromMalayalam();
    } else {
      final cur = _arabiController.text;
      String next;
      if (sug.isContinuation || cur.isEmpty || cur.endsWith(' ') || cur.endsWith('\n')) {
        next = '${cur.trimRight()}${cur.trimRight().isEmpty ? '' : ' '}${sug.arabi} ';
      } else {
        final idx = cur.lastIndexOf(RegExp(r'\s'));
        next = idx == -1 ? '${sug.arabi} ' : '${cur.substring(0, idx + 1)}${sug.arabi} ';
      }
      setState(() {
        _committedPrefix = next;
        _arabiController.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
        _refreshSuggestions();
      });
    }
  }

  void _insertSmart(String text) {
    final sel = _arabiController.selection;
    final (updated, pos) = ArabiMalayalamEngine.smartInsert(
      _arabiController.text,
      sel.start,
      sel.end,
      text,
    );
    setState(() {
      _committedPrefix = updated;
      if (_tabIndex == 0) {
        _manglishController.clear();
        _mlPreview = '';
      } else if (_tabIndex == 1) {
        _malayalamController.clear();
      }
      _arabiController.value = TextEditingValue(
        text: updated,
        selection: TextSelection.collapsed(offset: pos),
      );
      _refreshSuggestions();
    });
  }

  void _backspaceSmart() {
    final text = _arabiController.text;
    if (text.isEmpty) return;
    final sel = _arabiController.selection;
    final start = sel.start < 0 ? text.length : sel.start;
    final end = sel.end < 0 ? text.length : sel.end;
    String updated;
    int pos;
    if (start != end) {
      updated = text.substring(0, start) + text.substring(end);
      pos = start;
    } else if (start > 0) {
      updated = text.substring(0, start - 1) + text.substring(start);
      pos = start - 1;
    } else {
      return;
    }
    setState(() {
      _committedPrefix = updated;
      if (_tabIndex == 0) {
        _manglishController.clear();
        _mlPreview = '';
      } else if (_tabIndex == 1) {
        _malayalamController.clear();
      }
      _arabiController.value = TextEditingValue(
        text: updated,
        selection: TextSelection.collapsed(offset: pos),
      );
      _refreshSuggestions();
    });
  }

  void _copyText(String text, String message) {
    if (text.isEmpty) {
      _showSnack('Nothing to copy');
      return;
    }
    Clipboard.setData(ClipboardData(text: text));
    _showSnack(message);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openSettingsDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        bool localFa = _useFa;
        bool localDigits = _arabicDigits;
        double localSize = _outputFontSize;
        bool checking = false;
        return StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: const Text('Settings'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use Arabic ف for Pha (ഫ)'),
                  subtitle: const Text('Off uses traditional پھ'),
                  value: localFa,
                  onChanged: (v) => setLocal(() => localFa = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Arabic-Indic Digits (٠-٩)'),
                  value: localDigits,
                  onChanged: (v) => setLocal(() => localDigits = v),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Text('Font Size', style: TextStyle(fontSize: 13)),
                    Expanded(
                      child: Slider(
                        value: localSize,
                        min: 22,
                        max: 48,
                        activeColor: const Color(0xFF064E3B),
                        onChanged: (v) => setLocal(() => localSize = v),
                      ),
                    ),
                    Text('${localSize.round()}', style: const TextStyle(fontSize: 12)),
                  ],
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'App Version v${UpdateService.currentVersion}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    kIsWeb
                        ? (_webApkStatus?.hasApkAsset == true
                            ? 'APK v${_webApkStatus!.version} available on GitHub'
                            : 'Check GitHub Releases APK status')
                        : (_pendingUpdate != null
                            ? 'Update v${_pendingUpdate!.version} ready to install'
                            : 'Tap to check for new updates'),
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: checking
                        ? null
                        : () async {
                            setLocal(() => checking = true);
                            final info = await UpdateService.checkForUpdate(includeCurrentForWeb: kIsWeb);
                            setLocal(() => checking = false);
                            if (!mounted) return;
                            if (kIsWeb) {
                              setState(() => _webApkStatus = info);
                              if (ctx.mounted) Navigator.pop(ctx);
                              _showApkStatusDialog();
                              return;
                            }
                            if (info != null) {
                              setState(() => _pendingUpdate = info);
                              if (ctx.mounted) Navigator.pop(ctx);
                              _showUpdateDialog(info);
                            } else {
                              _showSnack('You are on the latest version');
                            }
                          },
                    child: Text(checking ? '...' : (kIsWeb ? 'APK' : 'Update'), style: const TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF064E3B)),
                onPressed: () {
                  setState(() {
                    _useFa = localFa;
                    _arabicDigits = localDigits;
                    _outputFontSize = localSize;
                  });
                  if (_tabIndex == 0) _syncFromManglish();
                  if (_tabIndex == 1) _syncFromMalayalam();
                  Navigator.pop(ctx);
                },
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOutputCard() {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE7E5E4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Arabi-Malayalam',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF064E3B)),
                ),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: () => _copyText(_arabiController.text, 'Copied to clipboard'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF064E3B),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        minimumSize: const Size(0, 30),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 14),
                      label: const Text('Copy', style: TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(width: 6),
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _committedPrefix = '';
                          _arabiController.clear();
                          _manglishController.clear();
                          _malayalamController.clear();
                          _mlPreview = '';
                          _refreshSuggestions();
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        minimumSize: const Size(0, 30),
                      ),
                      child: const Text('Clear', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _arabiController,
              focusNode: _arabiFocusNode,
              keyboardType: (_tabIndex == 2 || _tabIndex == 3)
                  ? TextInputType.none
                  : TextInputType.multiline,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              maxLines: 3,
              minLines: 2,
              onChanged: (val) {
                setState(() {
                  _committedPrefix = val;
                  if (_tabIndex == 0) {
                    _manglishController.clear();
                    _mlPreview = '';
                  } else if (_tabIndex == 1) {
                    _malayalamController.clear();
                  }
                  _refreshSuggestions();
                });
              },
              style: GoogleFonts.notoNaskhArabic(
                fontSize: _outputFontSize,
                height: 1.75,
                color: const Color(0xFF1C1917),
              ),
              decoration: InputDecoration(
                hintText: 'Arabi-Malayalam output appears here...',
                hintTextDirection: TextDirection.ltr,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                filled: true,
                fillColor: const Color(0xFFF0FDF4),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFA7F3D0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFA7F3D0)),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _arabiController,
                  builder: (_, value, __) {
                    final len = value.text.length;
                    final pos = value.selection.start < 0
                        ? len
                        : value.selection.start.clamp(0, len);
                    return Text(
                      'Cursor $pos/$len',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF78716C),
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    );
                  },
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildArrowBtn(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Step forward (toward end)',
                      onTap: () => _moveCaret('left'),
                    ),
                    const SizedBox(width: 4),
                    _buildArrowBtn(
                      icon: Icons.arrow_upward_rounded,
                      tooltip: 'Previous line',
                      onTap: () => _moveCaret('up'),
                    ),
                    const SizedBox(width: 4),
                    _buildArrowBtn(
                      icon: Icons.arrow_downward_rounded,
                      tooltip: 'Next line',
                      onTap: () => _moveCaret('down'),
                    ),
                    const SizedBox(width: 4),
                    _buildArrowBtn(
                      icon: Icons.arrow_forward_rounded,
                      tooltip: 'Step back (toward start)',
                      onTap: () => _moveCaret('right'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArrowBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xFFFAFAF9),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            width: 40,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE7E5E4)),
            ),
            child: Icon(icon, size: 17, color: const Color(0xFF44403C)),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionsStrip() {
    if (_suggestions.isEmpty) {
      return const SizedBox(
        height: 28,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'No matching dictionary suggestions',
            style: TextStyle(fontSize: 11, color: Color(0xFF78716C)),
          ),
        ),
      );
    }
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, idx) {
          final sug = _suggestions[idx];
          return ActionChip(
            backgroundColor: sug.isLiveWord
                ? const Color(0xFFFFFBEB)
                : sug.isContinuation
                    ? const Color(0xFFECFDF5)
                    : Colors.white,
            side: BorderSide(
              color: sug.isLiveWord
                  ? const Color(0xFFFDE68A)
                  : sug.isContinuation
                      ? const Color(0xFF6EE7B7)
                      : const Color(0xFFD6D3D1),
            ),
            visualDensity: VisualDensity.compact,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  sug.arabi,
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.notoNaskhArabic(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF064E3B),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  sug.manglish,
                  style: const TextStyle(fontSize: 10, color: Color(0xFF78716C)),
                ),
              ],
            ),
            onPressed: () => _applySuggestion(sug),
          );
        },
      ),
    );
  }

  Widget _buildInputTabs() {
    return SegmentedButton<int>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: 0, label: Text('Manglish', style: TextStyle(fontSize: 12))),
        ButtonSegment(value: 1, label: Text('Malayalam', style: TextStyle(fontSize: 12))),
        ButtonSegment(value: 2, label: Text('Keyboard', style: TextStyle(fontSize: 12))),
        ButtonSegment(value: 3, label: Text('Draw', style: TextStyle(fontSize: 12))),
      ],
      selected: {_tabIndex},
      onSelectionChanged: (v) => _switchTab(v.first),
    );
  }

  Widget _buildActivePanel() {
    return _tabIndex == 0
        ? _buildManglishPanel()
        : _tabIndex == 1
            ? _buildMalayalamPanel()
            : _tabIndex == 2
                ? ArabiKeyboard(
                    arabicDigits: _arabicDigits,
                    onInsert: _insertSmart,
                    onBackspace: _backspaceSmart,
                  )
                : HandwritingPad(onInsert: _insertSmart, onBackspace: _backspaceSmart);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: const Color(0xFF064E3B),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Arabi-Malayalam Studio', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text('Manglish • Malayalam • Keyboard • Draw', style: TextStyle(fontSize: 11, color: Color(0xFFA7F3D0))),
          ],
        ),
        actions: [
          if (kIsWeb)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: FilledButton.tonalIcon(
                onPressed: _showApkStatusDialog,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  foregroundColor: const Color(0xFF1C1917),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 34),
                ),
                icon: const Icon(Icons.download_rounded, size: 15),
                label: Text(
                  _webApkStatus?.hasApkAsset == true ? 'APK v${_webApkStatus!.version}' : 'APK',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            )
          else if (_pendingUpdate != null)
            IconButton(
              tooltip: 'Install Update',
              icon: const Icon(Icons.system_update_rounded, color: Colors.amberAccent),
              onPressed: () => _showUpdateDialog(_pendingUpdate!),
            ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.tune_rounded),
            onPressed: _openSettingsDialog,
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;
            if (isWide) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1140),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildOutputCard(),
                              const SizedBox(height: 10),
                              _buildSuggestionsStrip(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 7,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildInputTabs(),
                              const SizedBox(height: 10),
                              Expanded(child: _buildActivePanel()),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildOutputCard(),
                  const SizedBox(height: 8),
                  _buildSuggestionsStrip(),
                  const SizedBox(height: 8),
                  _buildInputTabs(),
                  const SizedBox(height: 8),
                  Expanded(child: _buildActivePanel()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildManglishPanel() {
    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE7E5E4)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Type in Manglish', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () => setState(() => _showGuide = !_showGuide),
                    child: Text(_showGuide ? 'Hide Guide' : 'Typing Guide'),
                  ),
                ],
              ),
              TextField(
                controller: _manglishController,
                maxLines: 3,
                minLines: 2,
                onChanged: (_) => _syncFromManglish(),
                decoration: InputDecoration(
                  hintText: 'Type Manglish... e.g. assalamu alaikum, ente naadu',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('MALAYALAM PREVIEW', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF92400E))),
                          const SizedBox(height: 2),
                          Text(
                            _mlPreview.isEmpty ? 'Live Malayalam preview' : _mlPreview,
                            style: TextStyle(
                              fontSize: 15,
                              color: _mlPreview.isEmpty ? const Color(0xFFA8A29E) : const Color(0xFF1C1917),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy_rounded, size: 18, color: Color(0xFF92400E)),
                      onPressed: () => _copyText(_mlPreview, 'Copied Malayalam preview'),
                    ),
                  ],
                ),
              ),
              if (_showGuide) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFAF9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE7E5E4)),
                  ),
                  child: const Text(
                    'a/aa (അ/ആ) • i/ee (ഇ/ഈ) • u/oo (ഉ/ഊ) • e/E (എ/ഏ) • o/O (ഒ/ഓ)\n'
                    'kh/gh/chh (ഖ/ഘ/ഛ) • T/D/N (ട/ഡ/ണ) • th/dh/bh (ത/ധ/ഭ)\n'
                    'ng/nj/zh (ങ/ഞ/ഴ) • sh/Sh (ശ/ഷ) • L/R/tt (ള/റ/റ്റ) • nt/ksh (ന്റ/ക്ഷ) • H (ഃ)',
                    style: TextStyle(fontSize: 11, fontFamily: 'monospace', height: 1.5),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMalayalamPanel() {
    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE7E5E4)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Type or Paste Malayalam', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _malayalamController,
                maxLines: 5,
                minLines: 4,
                onChanged: (_) => _syncFromMalayalam(),
                decoration: InputDecoration(
                  hintText: 'Type or paste Malayalam text here...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
