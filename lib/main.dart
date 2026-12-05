import 'dart:ui' show FontFeature;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'engine/arabi_malayalam_engine.dart';
import 'engine/manglish_engine.dart';
import 'engine/suggestion_engine.dart';
import 'services/update_service.dart';
import 'widgets/arabi_keyboard.dart';

void main() {
  runApp(const ArabiMalayalamApp());
}

class ArabiMalayalamApp extends StatefulWidget {
  const ArabiMalayalamApp({super.key});

  @override
  State<ArabiMalayalamApp> createState() => _ArabiMalayalamAppState();
}

class _ArabiMalayalamAppState extends State<ArabiMalayalamApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arabi-Malayalam Studio',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF064E3B),
          surface: const Color(0xFFF6F5F0),
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F5F0),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          brightness: Brightness.dark,
          surface: const Color(0xFF0F172A),
        ),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
      ),
      home: StudioHomePage(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class StudioHomePage extends StatefulWidget {
  final bool isDark;
  final VoidCallback? onToggleTheme;

  const StudioHomePage({
    super.key,
    this.isDark = false,
    this.onToggleTheme,
  });

  @override
  State<StudioHomePage> createState() => _StudioHomePageState();
}

class _StudioHomePageState extends State<StudioHomePage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _arabiController = TextEditingController();
  final TextEditingController _manglishController = TextEditingController();
  final TextEditingController _malayalamController = TextEditingController();
  final ScrollController _arabiScrollController = ScrollController();
  final FocusNode _arabiFocusNode = FocusNode();
  final FocusNode _manglishFocusNode = FocusNode();
  final FocusNode _malayalamFocusNode = FocusNode();
  late final AnimationController _caretBlinkController;

  static const double _outputFontSize = 22;
  static const bool _useFa = false;
  static const bool _arabicDigits = true;
  static const String _shareUrl = 'https://arabi-malayalam-studio.vercel.app';

  int _tabIndex = 0;
  bool _showGuide = false;
  String _anchorBefore = '';
  String _anchorAfter = '';
  String _mlPreview = '';
  List<WordSuggestion> _suggestions = [];
  AppUpdateInfo? _pendingUpdate;
  AppUpdateInfo? _webApkStatus;

  void _onCaretViewChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _caretBlinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 530),
    )..repeat(reverse: true);
    _arabiFocusNode.addListener(_onCaretViewChanged);
    _arabiScrollController.addListener(_onCaretViewChanged);
    _arabiController.addListener(_onCaretViewChanged);
    _refreshSuggestions();
    _checkUpdatesSilently();
  }

  @override
  void dispose() {
    _caretBlinkController.dispose();
    _arabiFocusNode.removeListener(_onCaretViewChanged);
    _arabiScrollController.removeListener(_onCaretViewChanged);
    _arabiController.removeListener(_onCaretViewChanged);
    _arabiFocusNode.dispose();
    _manglishFocusNode.dispose();
    _malayalamFocusNode.dispose();
    _arabiScrollController.dispose();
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

  Widget _buildAppLogo({double size = 34}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.24),
      child: Image.asset(
        'assets/icon/app_icon.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: size,
          height: size,
          color: const Color(0xFF023B68),
          alignment: Alignment.center,
          child: const Icon(Icons.menu_book_rounded, color: Color(0xFF38BDF8), size: 20),
        ),
      ),
    );
  }

  Future<void> _shareApp() async {
    try {
      await Share.share(
        'Arabi-Malayalam Studio — Write Arabi-Malayalam from Manglish, Malayalam, or Keyboard:\n$_shareUrl',
        subject: 'Arabi-Malayalam Studio',
      );
    } catch (_) {
      await Clipboard.setData(const ClipboardData(text: _shareUrl));
      if (mounted) _showSnack('App link copied to clipboard');
    }
  }

  void _showApkStatusDialog() {
    final info = _webApkStatus;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            _buildAppLogo(size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'App Updates',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Version ${info?.version ?? UpdateService.currentVersion}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF78716C)),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: Text(
          info == null
              ? 'Checking for the latest Android APK...'
              : 'Version ${info.version} is ready for direct Android APK download.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _shareApp();
            },
            icon: const Icon(Icons.share_rounded, size: 16),
            label: const Text('Share App'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF064E3B)),
            onPressed: () async {
              Navigator.pop(ctx);
              await _checkUpdatesSilently();
              if (mounted) _showSnack('Checked for updates');
            },
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Check Updates'),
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
              _buildAppLogo(size: 38),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Update Available',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Version ${info.version}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF064E3B), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(info.releaseNotes, style: const TextStyle(fontSize: 13)),
              if (downloading) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress > 0 ? progress : null,
                  color: const Color(0xFF064E3B),
                ),
                const SizedBox(height: 6),
                Text(
                  progress > 0
                      ? 'Downloading update... ${(progress * 100).round()}%'
                      : 'Preparing download...',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF57534E)),
                ),
              ],
              if (errorMsg != null) ...[
                const SizedBox(height: 8),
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

  (String, int) _joinSplitDraft(String before, String converted, String after) {
    if (converted.isEmpty) {
      return (before + after, before.length);
    }
    final needsLeftSpace = before.isNotEmpty &&
        !RegExp(r'\s$').hasMatch(before) &&
        !RegExp(r'^\s').hasMatch(converted);
    final left = needsLeftSpace ? '$before ' : before;

    final needsRightSpace = after.isNotEmpty &&
        !RegExp(r'\s$').hasMatch(converted) &&
        !RegExp(r'^\s').hasMatch(after);
    final right = needsRightSpace ? ' $after' : after;

    return (left + converted + right, left.length + converted.length);
  }

  void _switchTab(int nextTab) {
    if (nextTab == _tabIndex) return;
    final text = _arabiController.text;
    final selStart = _arabiController.selection.start;
    final safePos = selStart < 0 ? text.length : selStart.clamp(0, text.length);
    setState(() {
      _anchorBefore = text.substring(0, safePos);
      _anchorAfter = text.substring(safePos);
      _manglishController.clear();
      _malayalamController.clear();
      _mlPreview = '';
      _tabIndex = nextTab;
      _refreshSuggestions();
    });
  }

  void _handleOutputTap() {
    if (_tabIndex == 2) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final text = _arabiController.text;
      final sel = _arabiController.selection;
      if (!sel.isCollapsed) return;
      final pos = (sel.start < 0 ? text.length : sel.start).clamp(0, text.length);
      setState(() {
        _anchorBefore = text.substring(0, pos);
        _anchorAfter = text.substring(pos);
        _manglishController.clear();
        _malayalamController.clear();
        _mlPreview = '';
        _refreshSuggestions();
      });
      if (_tabIndex == 0) {
        _manglishFocusNode.requestFocus();
      } else if (_tabIndex == 1) {
        _malayalamFocusNode.requestFocus();
      }
    });
  }

  double _lastOutputContentWidth = 280;

  TextStyle _outputTextStyle(bool isDark) {
    return GoogleFonts.amiri(
      fontSize: _outputFontSize,
      height: 1.5,
      color: isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1C1917),
    ).copyWith(fontFamilyFallback: const ['Noto Naskh Arabic']);
  }

  (int, int) _findWordBounds(String text, int pos) {
    final clamped = pos.clamp(0, text.length);
    int start = clamped;
    while (start > 0 && !RegExp(r'\s').hasMatch(text[start - 1])) {
      start--;
    }
    int end = clamped;
    while (end < text.length && !RegExp(r'\s').hasMatch(text[end])) {
      end++;
    }
    return (start, end);
  }

  String _trimTail(String text, [int maxChars = 18]) {
    if (text.length <= maxChars) return text;
    final tail = text.substring(text.length - maxChars);
    final cleaned = tail.replaceFirst(RegExp(r'^\S*\s+'), '');
    return '…${cleaned.isEmpty ? tail : cleaned}';
  }

  String _trimHead(String text, [int maxChars = 18]) {
    if (text.length <= maxChars) return text;
    final head = text.substring(0, maxChars);
    final cleaned = head.replaceFirst(RegExp(r'\s+\S*$'), '');
    return '${cleaned.isEmpty ? head : cleaned}…';
  }

  void _scrollOutputToCaret(int caret, String text) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_arabiScrollController.hasClients) return;
      final maxExtent = _arabiScrollController.position.maxScrollExtent;
      if (maxExtent <= 0) return;
      if (caret >= text.length || text.isEmpty) {
        _arabiScrollController.jumpTo(maxExtent);
        return;
      }
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: _outputTextStyle(widget.isDark),
        ),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
      )..layout(
          minWidth: _lastOutputContentWidth,
          maxWidth: _lastOutputContentWidth,
        );
      final lineH = painter.preferredLineHeight;
      final caretPoint = painter.getOffsetForCaret(
        TextPosition(
          offset: caret.clamp(0, text.length),
          affinity: TextAffinity.downstream,
        ),
        Rect.fromLTWH(0, 0, 2, lineH),
      );
      final viewport = _arabiScrollController.position.viewportDimension;
      final cur = _arabiScrollController.offset;
      if (caretPoint.dy < cur) {
        _arabiScrollController.jumpTo(caretPoint.dy.clamp(0.0, maxExtent));
      } else if (caretPoint.dy + lineH > cur + viewport) {
        _arabiScrollController
            .jumpTo((caretPoint.dy + lineH - viewport).clamp(0.0, maxExtent));
      }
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
      if (_tabIndex != 2) {
        _anchorBefore = text.substring(0, nextPos);
        _anchorAfter = text.substring(nextPos);
        _manglishController.clear();
        _malayalamController.clear();
        _mlPreview = '';
      }
      _arabiController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: nextPos),
      );
      _refreshSuggestions();
    });
    if (_tabIndex == 2) {
      _arabiFocusNode.requestFocus();
    }
    _scrollOutputToCaret(nextPos, text);
  }

  void _syncFromManglish() {
    final ml = ManglishEngine.toMalayalam(_manglishController.text);
    final converted = ArabiMalayalamEngine.malayalamToArabi(
      ml,
      useFa: _useFa,
      arabicDigits: _arabicDigits,
    );
    final (full, caret) = _joinSplitDraft(_anchorBefore, converted, _anchorAfter);
    setState(() {
      _mlPreview = ml;
      _arabiController.value = TextEditingValue(
        text: full,
        selection: TextSelection.collapsed(offset: caret),
      );
      _refreshSuggestions();
    });
    _scrollOutputToCaret(caret, full);
  }

  void _syncFromMalayalam() {
    final converted = ArabiMalayalamEngine.malayalamToArabi(
      _malayalamController.text,
      useFa: _useFa,
      arabicDigits: _arabicDigits,
    );
    final (full, caret) = _joinSplitDraft(_anchorBefore, converted, _anchorAfter);
    setState(() {
      _arabiController.value = TextEditingValue(
        text: full,
        selection: TextSelection.collapsed(offset: caret),
      );
      _refreshSuggestions();
    });
    _scrollOutputToCaret(caret, full);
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
      final text = _arabiController.text;
      final selStart = _arabiController.selection.start;
      final safePos = selStart < 0 ? text.length : selStart.clamp(0, text.length);
      final beforeCaret = text.substring(0, safePos);
      final afterCaret = text.substring(safePos);
      String baseBefore;
      if (sug.isContinuation || beforeCaret.isEmpty || beforeCaret.endsWith(' ') || beforeCaret.endsWith('\n')) {
        baseBefore = beforeCaret;
      } else {
        final idx = beforeCaret.lastIndexOf(RegExp(r'\s'));
        baseBefore = idx == -1 ? '' : beforeCaret.substring(0, idx + 1);
      }
      final (next, caret) = _joinSplitDraft(baseBefore, '${sug.arabi} ', afterCaret);
      setState(() {
        _anchorBefore = next.substring(0, caret);
        _anchorAfter = next.substring(caret);
        _arabiController.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: caret),
        );
        _refreshSuggestions();
      });
      _scrollOutputToCaret(caret, next);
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
      _anchorBefore = updated.substring(0, pos);
      _anchorAfter = updated.substring(pos);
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
    _scrollOutputToCaret(pos, updated);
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
      _anchorBefore = updated.substring(0, pos);
      _anchorAfter = updated.substring(pos);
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
    _scrollOutputToCaret(pos, updated);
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

  void _openUpdatesDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        bool checking = false;
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            final latestVersion = kIsWeb
                ? _webApkStatus?.version
                : _pendingUpdate?.version;
            final hasUpdate = kIsWeb
                ? (_webApkStatus?.hasApkAsset ?? false)
                : _pendingUpdate != null;

            return AlertDialog(
              title: Row(
                children: [
                  _buildAppLogo(size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'App Updates',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Version ${UpdateService.currentVersion}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF78716C),
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              content: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      checking
                          ? 'Checking for updates...'
                          : hasUpdate
                              ? 'New version v$latestVersion available'
                              : 'You are on the latest version',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF064E3B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      checking
                          ? 'Please wait while checking GitHub Releases.'
                          : hasUpdate
                              ? 'Tap below to install the latest release.'
                              : 'Current build v${UpdateService.currentVersion} is up to date.',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF57534E)),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _shareApp();
                  },
                  icon: const Icon(Icons.share_rounded, size: 16),
                  label: const Text('Share App'),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF064E3B)),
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
                  icon: const Icon(Icons.system_update_rounded, size: 16),
                  label: Text(checking ? 'Checking...' : 'Check Updates'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildOutputCard() {
    final isDark = widget.isDark;
    return Card(
      elevation: 0,
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE7E5E4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Output',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? const Color(0xFF34D399)
                        : const Color(0xFF064E3B),
                  ),
                ),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: () =>
                          _copyText(_arabiController.text, 'Copied to clipboard'),
                      style: FilledButton.styleFrom(
                        backgroundColor: isDark
                            ? const Color(0xFF059669)
                            : const Color(0xFF064E3B),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 2),
                        minimumSize: const Size(0, 28),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 13),
                      label: const Text('Copy', style: TextStyle(fontSize: 11.5)),
                    ),
                    const SizedBox(width: 6),
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _anchorBefore = '';
                          _anchorAfter = '';
                          _arabiController.clear();
                          _manglishController.clear();
                          _malayalamController.clear();
                          _mlPreview = '';
                          _refreshSuggestions();
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? const Color(0xFFE2E8F0)
                            : const Color(0xFF44403C),
                        side: BorderSide(
                          color: isDark
                              ? const Color(0xFF475569)
                              : const Color(0xFFD6D3D1),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 2),
                        minimumSize: const Size(0, 28),
                      ),
                      child: const Text('Clear', style: TextStyle(fontSize: 11.5)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            LayoutBuilder(
              builder: (context, constraints) {
                final outputStyle = _outputTextStyle(isDark);
                final text = _arabiController.text;
                final selStart = _arabiController.selection.start;
                final caretOffset = selStart < 0
                    ? text.length
                    : selStart.clamp(0, text.length);
                final contentWidth =
                    (constraints.maxWidth - 24).clamp(1.0, double.infinity);
                _lastOutputContentWidth = contentWidth;
                final painter = TextPainter(
                  text: TextSpan(
                    text: text.isEmpty ? '\u200b' : text,
                    style: outputStyle,
                  ),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                )..layout(minWidth: contentWidth, maxWidth: contentWidth);

                final lineH = painter.preferredLineHeight;
                final barH = (lineH * 0.82).clamp(18.0, 32.0);
                final caretPoint = text.isEmpty
                    ? Offset(contentWidth, 0)
                    : painter.getOffsetForCaret(
                        TextPosition(
                          offset: caretOffset,
                          affinity: TextAffinity.downstream,
                        ),
                        Rect.fromLTWH(0, 0, 2, lineH),
                      );
                final scrollY = _arabiScrollController.hasClients
                    ? _arabiScrollController.offset
                    : 0.0;
                final left = (11.0 + caretPoint.dx).clamp(
                  4.0,
                  (constraints.maxWidth - 6.0).clamp(4.0, double.infinity),
                );
                final top =
                    7.0 + caretPoint.dy - scrollY + (lineH - barH) / 2.0;

                final (wordStart, wordEnd) =
                    _tabIndex != 2 && text.isNotEmpty
                        ? _findWordBounds(text, caretOffset)
                        : (0, 0);
                final highlightBoxes = wordStart < wordEnd
                    ? painter.getBoxesForSelection(
                        TextSelection(
                            baseOffset: wordStart, extentOffset: wordEnd),
                      )
                    : const <TextBox>[];

                return Stack(
                  children: [
                    TextField(
                      controller: _arabiController,
                      scrollController: _arabiScrollController,
                      focusNode: _arabiFocusNode,
                      readOnly: _tabIndex != 2,
                      showCursor: true,
                      keyboardType: TextInputType.none,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      maxLines: 2,
                      minLines: 1,
                      onTap: _handleOutputTap,
                      onChanged: (val) {
                        final selPos = _arabiController.selection.start < 0
                            ? val.length
                            : _arabiController.selection.start;
                        setState(() {
                          _anchorBefore = val.substring(0, selPos);
                          _anchorAfter = val.substring(selPos);
                          if (_tabIndex == 0) {
                            _manglishController.clear();
                            _mlPreview = '';
                          } else if (_tabIndex == 1) {
                            _malayalamController.clear();
                          }
                          _refreshSuggestions();
                        });
                        _scrollOutputToCaret(selPos, val);
                      },
                      style: outputStyle,
                      decoration: InputDecoration(
                        hintText: 'Arabi-Malayalam output...',
                        hintTextDirection: TextDirection.ltr,
                        hintStyle: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? const Color(0xFF64748B)
                              : const Color(0xFFA8A29E),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        isDense: true,
                        filled: true,
                        fillColor: isDark
                            ? const Color(0xFF0F172A)
                            : const Color(0xFFF0FDF4),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: isDark
                                ? const Color(0xFF065F46)
                                : const Color(0xFFA7F3D0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: isDark
                                ? const Color(0xFF065F46)
                                : const Color(0xFFA7F3D0),
                          ),
                        ),
                      ),
                    ),
                    if (highlightBoxes.isNotEmpty)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ClipRect(
                            child: Stack(
                              children: highlightBoxes.map((box) {
                                final boxLeft = (10.0 + box.left - 2.0)
                                    .clamp(2.0, constraints.maxWidth - 4.0);
                                final boxTop = 6.0 + box.top - scrollY;
                                final boxWidth = (box.right - box.left + 4.0)
                                    .clamp(0.0, constraints.maxWidth - boxLeft);
                                return Positioned(
                                  left: boxLeft,
                                  top: boxTop,
                                  width: boxWidth,
                                  height: (box.bottom - box.top).clamp(0.0, 60.0),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: (isDark
                                              ? const Color(0xFF10B981)
                                              : const Color(0xFFF59E0B))
                                          .withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    if (!_arabiFocusNode.hasFocus)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ClipRect(
                            child: Stack(
                              children: [
                                Positioned(
                                  left: left,
                                  top: top,
                                  child: AnimatedBuilder(
                                    animation: _caretBlinkController,
                                    builder: (_, __) => Opacity(
                                      opacity:
                                          _caretBlinkController.value > 0.45
                                              ? 1.0
                                              : 0.0,
                                      child: Container(
                                        width: 2,
                                        height: barH,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF34D399)
                                              : const Color(0xFF064E3B),
                                          borderRadius:
                                              BorderRadius.circular(1),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 4),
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
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF78716C),
                        fontFeatures: const [FontFeature.tabularFigures()],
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
    final isDark = widget.isDark;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFFAFAF9),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            width: 40,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color:
                    isDark ? const Color(0xFF334155) : const Color(0xFFE7E5E4),
              ),
            ),
            child: Icon(
              icon,
              size: 17,
              color:
                  isDark ? const Color(0xFFE2E8F0) : const Color(0xFF44403C),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionsStrip() {
    final isDark = widget.isDark;
    if (_suggestions.isEmpty) {
      return SizedBox(
        height: 28,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'No matching dictionary suggestions',
            style: TextStyle(
              fontSize: 11,
              color: isDark
                  ? const Color(0xFF94A3B8)
                  : const Color(0xFF78716C),
            ),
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
                ? (isDark ? const Color(0xFF422006) : const Color(0xFFFFFBEB))
                : sug.isContinuation
                    ? (isDark
                        ? const Color(0xFF064E3B)
                        : const Color(0xFFECFDF5))
                    : (isDark ? const Color(0xFF1E293B) : Colors.white),
            side: BorderSide(
              color: sug.isLiveWord
                  ? (isDark
                      ? const Color(0xFFB45309)
                      : const Color(0xFFFDE68A))
                  : sug.isContinuation
                      ? (isDark
                          ? const Color(0xFF059669)
                          : const Color(0xFF6EE7B7))
                      : (isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFD6D3D1)),
            ),
            visualDensity: VisualDensity.compact,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  sug.arabi,
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.amiri(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFF34D399)
                        : const Color(0xFF064E3B),
                  ).copyWith(fontFamilyFallback: const ['Noto Naskh Arabic']),
                ),
                const SizedBox(width: 5),
                Text(
                  sug.manglish,
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF78716C),
                  ),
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
            : ArabiKeyboard(
                arabicDigits: _arabicDigits,
                onInsert: _insertSmart,
                onBackspace: _backspaceSmart,
              );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: widget.isDark
            ? const Color(0xFF0B1120)
            : const Color(0xFF064E3B),
        foregroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 52,
        title: Row(
          children: [
            _buildAppLogo(size: 32),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Arabi-Malayalam Studio',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
              ),
            ),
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
                  minimumSize: const Size(0, 32),
                ),
                icon: const Icon(Icons.download_rounded, size: 15),
                label: Text(
                  _webApkStatus?.hasApkAsset == true
                      ? 'APK v${_webApkStatus!.version}'
                      : 'APK',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            )
          else if (_pendingUpdate != null)
            IconButton(
              tooltip: 'Install Update',
              icon: const Icon(Icons.system_update_rounded,
                  color: Colors.amberAccent),
              onPressed: () => _showUpdateDialog(_pendingUpdate!),
            ),
          if (widget.onToggleTheme != null)
            IconButton(
              tooltip:
                  widget.isDark ? 'Switch to light mode' : 'Switch to dark mode',
              icon: Icon(
                widget.isDark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                color: widget.isDark ? Colors.amberAccent : Colors.white,
              ),
              onPressed: widget.onToggleTheme,
            ),
          IconButton(
            tooltip: 'App Updates',
            icon: const Icon(Icons.tune_rounded),
            onPressed: _openUpdatesDialog,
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
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildOutputCard(),
                              const SizedBox(height: 8),
                              _buildSuggestionsStrip(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 7,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildInputTabs(),
                              const SizedBox(height: 8),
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
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildOutputCard(),
                  const SizedBox(height: 6),
                  _buildSuggestionsStrip(),
                  const SizedBox(height: 6),
                  _buildInputTabs(),
                  const SizedBox(height: 6),
                  Expanded(child: _buildActivePanel()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSpotReviewBox(String activeInsert) {
    final isDark = widget.isDark;
    final beforeTail = _trimTail(_anchorBefore);
    final afterHead = _trimHead(_anchorAfter);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF065F46) : const Color(0xFFA7F3D0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'OUTPUT SPOT REVIEW',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color:
                  isDark ? const Color(0xFF34D399) : const Color(0xFF064E3B),
            ),
          ),
          const SizedBox(height: 2),
          Directionality(
            textDirection: TextDirection.rtl,
            child: RichText(
              textAlign: TextAlign.right,
              text: TextSpan(
                style: GoogleFonts.amiri(
                  fontSize: 19,
                  height: 1.45,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF57534E),
                ).copyWith(fontFamilyFallback: const ['Noto Naskh Arabic']),
                children: [
                  TextSpan(text: beforeTail),
                  TextSpan(
                    text: activeInsert.isEmpty ? ' | ' : ' $activeInsert ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? const Color(0xFF6EE7B7)
                          : const Color(0xFF064E3B),
                      backgroundColor: (isDark
                              ? const Color(0xFF10B981)
                              : const Color(0xFFF59E0B))
                          .withValues(alpha: 0.25),
                    ),
                  ),
                  TextSpan(text: afterHead),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManglishPanel() {
    final isDark = widget.isDark;
    final convertedInsert = ArabiMalayalamEngine.malayalamToArabi(
      _mlPreview,
      useFa: _useFa,
      arabicDigits: _arabicDigits,
    );
    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE7E5E4),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Type in Manglish',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () => setState(() => _showGuide = !_showGuide),
                    child: Text(_showGuide ? 'Hide Guide' : 'Typing Guide'),
                  ),
                ],
              ),
              TextField(
                controller: _manglishController,
                focusNode: _manglishFocusNode,
                maxLines: 3,
                minLines: 2,
                onChanged: (_) => _syncFromManglish(),
                decoration: InputDecoration(
                  hintText:
                      'Type Manglish... e.g. assalamu alaikum, ente naadu',
                  filled: isDark,
                  fillColor: isDark ? const Color(0xFF0F172A) : null,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color:
                      isDark ? const Color(0xFF0F172A) : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFFB45309)
                        : const Color(0xFFFDE68A),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MALAYALAM PREVIEW',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? const Color(0xFFFCD34D)
                                  : const Color(0xFF92400E),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _mlPreview.isEmpty
                                ? 'Live Malayalam preview'
                                : _mlPreview,
                            style: TextStyle(
                              fontSize: 15,
                              color: _mlPreview.isEmpty
                                  ? (isDark
                                      ? const Color(0xFF64748B)
                                      : const Color(0xFFA8A29E))
                                  : (isDark
                                      ? const Color(0xFFF1F5F9)
                                      : const Color(0xFF1C1917)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: isDark
                            ? const Color(0xFFFCD34D)
                            : const Color(0xFF92400E),
                      ),
                      onPressed: () =>
                          _copyText(_mlPreview, 'Copied Malayalam preview'),
                    ),
                  ],
                ),
              ),
              if (_arabiController.text.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildSpotReviewBox(convertedInsert),
              ],
              if (_showGuide) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0F172A)
                        : const Color(0xFFFAFAF9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE7E5E4),
                    ),
                  ),
                  child: const Text(
                    'a/aa (അ/ആ) • i/ee (ഇ/ഈ) • u/oo (ഉ/ഊ) • e/E (എ/ഏ) • o/O (ഒ/ഓ)\n'
                    'kh/gh/chh (ഖ/ഘ/ഛ) • T/D/N (ട/ഡ/ണ) • th/dh/bh (ത/ധ/ഭ)\n'
                    'ng/nj/zh (ങ/ഞ/ഴ) • sh/Sh (ശ/ഷ) • L/R/tt (ള/റ/റ്റ) • nt/ksh (ന്റ/ക്ഷ) • H (ഃ)',
                    style: TextStyle(
                        fontSize: 11, fontFamily: 'monospace', height: 1.5),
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
    final isDark = widget.isDark;
    final convertedInsert = ArabiMalayalamEngine.malayalamToArabi(
      _malayalamController.text,
      useFa: _useFa,
      arabicDigits: _arabicDigits,
    );
    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE7E5E4),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Type or Paste Malayalam',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _malayalamController,
                focusNode: _malayalamFocusNode,
                maxLines: 5,
                minLines: 4,
                onChanged: (_) => _syncFromMalayalam(),
                decoration: InputDecoration(
                  hintText: 'Type or paste Malayalam text here...',
                  filled: isDark,
                  fillColor: isDark ? const Color(0xFF0F172A) : null,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              if (_arabiController.text.isNotEmpty) ...[
                const SizedBox(height: 10),
                _buildSpotReviewBox(convertedInsert),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
