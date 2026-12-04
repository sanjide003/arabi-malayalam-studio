import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'engine/arabi_malayalam_engine.dart';
import 'engine/manglish_engine.dart';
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

  int _tabIndex = 0; // 0: Manglish, 1: Malayalam, 2: Keyboard, 3: Handwriting
  double _outputFontSize = 32;
  bool _useFa = false;
  bool _arabicDigits = true;
  bool _showGuide = false;
  String _mlPreview = '';

  @override
  void initState() {
    super.initState();
    _manglishController.text = 'arabimalayalam';
    _syncFromManglish();
  }

  @override
  void dispose() {
    _arabiController.dispose();
    _manglishController.dispose();
    _malayalamController.dispose();
    super.dispose();
  }

  void _syncFromManglish() {
    final ml = ManglishEngine.toMalayalam(_manglishController.text);
    final arabi = ArabiMalayalamEngine.malayalamToArabi(
      ml,
      useFa: _useFa,
      arabicDigits: _arabicDigits,
    );
    setState(() {
      _mlPreview = ml;
      _arabiController.text = arabi;
    });
  }

  void _syncFromMalayalam() {
    final arabi = ArabiMalayalamEngine.malayalamToArabi(
      _malayalamController.text,
      useFa: _useFa,
      arabicDigits: _arabicDigits,
    );
    setState(() {
      _arabiController.text = arabi;
    });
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
      _arabiController.value = TextEditingValue(
        text: updated,
        selection: TextSelection.collapsed(offset: pos),
      );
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
      _arabiController.value = TextEditingValue(
        text: updated,
        selection: TextSelection.collapsed(offset: pos),
      );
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
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  void _openSettingsDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        bool localFa = _useFa;
        bool localDigits = _arabicDigits;
        return StatefulBuilder(
          builder: (ctx, setLocal) => AlertDialog(
            title: const Text('Converter Settings'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use Arabic ف for Pha (ഫ)'),
                  subtitle: const Text('Off = traditional Arabi-Malayalam پھ'),
                  value: localFa,
                  onChanged: (v) => setLocal(() => localFa = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use Arabic-Indic Digits (٠-٩)'),
                  value: localDigits,
                  onChanged: (v) => setLocal(() => localDigits = v),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  setState(() {
                    _useFa = localFa;
                    _arabicDigits = localDigits;
                  });
                  if (_tabIndex == 0) _syncFromManglish();
                  if (_tabIndex == 1) _syncFromMalayalam();
                  Navigator.pop(ctx);
                },
                child: const Text('Apply'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openTestSuiteDialog() {
    final results = ArabiMalayalamEngine.unitTestCases.map((tc) {
      final actual = ArabiMalayalamEngine.malayalamToArabi(tc.$1);
      return (tc.$1, actual, actual == tc.$2);
    }).toList();
    final passed = results.where((r) => r.$3).length;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Accuracy Check ($passed/${results.length} Passed)'),
        content: SizedBox(
          width: double.maxFinite,
          height: 380,
          child: ListView.separated(
            itemCount: results.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, idx) {
              final item = results[idx];
              return ListTile(
                dense: true,
                leading: Icon(
                  item.$3 ? Icons.check_circle : Icons.error,
                  color: item.$3 ? const Color(0xFF047857) : Colors.red,
                ),
                title: Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                trailing: Text(
                  item.$2,
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.notoNaskhArabic(fontSize: 22),
                ),
              );
            },
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF064E3B),
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Arabi-Malayalam Studio', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text('Manglish • Malayalam • Keyboard • Handwriting', style: TextStyle(fontSize: 11, color: Color(0xFFA7F3D0))),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Run Accuracy Tests',
            icon: const Icon(Icons.verified_outlined),
            onPressed: _openTestSuiteDialog,
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openSettingsDialog,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // Persistent Live Arabi-Malayalam Output Card
            Card(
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
                        Row(
                          children: [
                            const Text(
                              'Arabi-Malayalam Output',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF44403C)),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7E5E4),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${_arabiController.text.length}',
                                style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            FilledButton(
                              onPressed: () => _copyText(_arabiController.text, 'Copied Arabi-Malayalam text'),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF064E3B),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                minimumSize: const Size(0, 32),
                              ),
                              child: const Text('Copy', style: TextStyle(fontSize: 12)),
                            ),
                            const SizedBox(width: 6),
                            OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _arabiController.clear();
                                  _manglishController.clear();
                                  _malayalamController.clear();
                                  _mlPreview = '';
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                minimumSize: const Size(0, 32),
                              ),
                              child: const Text('Clear', style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _arabiController,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      maxLines: 3,
                      minLines: 2,
                      onChanged: (_) => setState(() {}),
                      style: GoogleFonts.notoNaskhArabic(
                        fontSize: _outputFontSize,
                        height: 1.9,
                        color: const Color(0xFF1C1917),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Arabi-Malayalam output appears here...',
                        hintTextDirection: TextDirection.ltr,
                        filled: true,
                        fillColor: const Color(0xFFF0FDF4),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFA7F3D0)),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Text('Size', style: TextStyle(fontSize: 11, color: Color(0xFF78716C))),
                        Expanded(
                          child: Slider(
                            value: _outputFontSize,
                            min: 22,
                            max: 52,
                            activeColor: const Color(0xFF064E3B),
                            onChanged: (v) => setState(() => _outputFontSize = v),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Mode Tabs
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 0, label: Text('Manglish', style: TextStyle(fontSize: 12))),
                ButtonSegment(value: 1, label: Text('Malayalam', style: TextStyle(fontSize: 12))),
                ButtonSegment(value: 2, label: Text('Keyboard', style: TextStyle(fontSize: 12))),
                ButtonSegment(value: 3, label: Text('Draw', style: TextStyle(fontSize: 12))),
              ],
              selected: {_tabIndex},
              onSelectionChanged: (v) => setState(() => _tabIndex = v.first),
            ),
            const SizedBox(height: 10),

            if (_tabIndex == 0) _buildManglishPanel(),
            if (_tabIndex == 1) _buildMalayalamPanel(),
            if (_tabIndex == 2)
              ArabiKeyboard(onInsert: _insertSmart, onBackspace: _backspaceSmart),
            if (_tabIndex == 3) HandwritingPad(onInsert: _insertSmart),
          ],
        ),
      ),
    );
  }

  Widget _buildManglishPanel() {
    const samples = ['malayalam', 'keralam', 'ente palli', 'dukkham', 'bhakthi', 'buddhi', 'koottukaar'];
    return Card(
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
                  child: Text(_showGuide ? 'Hide Guide' : 'Manglish Guide'),
                ),
              ],
            ),
            TextField(
              controller: _manglishController,
              maxLines: 3,
              minLines: 2,
              onChanged: (_) => _syncFromManglish(),
              decoration: InputDecoration(
                hintText: 'e.g. malayalam, keralam, ente, palli, bhakthi, phalam',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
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
                        Text(_mlPreview, style: const TextStyle(fontSize: 16)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 18, color: Color(0xFF92400E)),
                    onPressed: () => _copyText(_mlPreview, 'Copied Malayalam preview'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: samples.map((w) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text(w, style: const TextStyle(fontSize: 12)),
                      onPressed: () {
                        _manglishController.text = w;
                        _syncFromManglish();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            if (_showGuide) ...[
              const SizedBox(height: 8),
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
    );
  }

  Widget _buildMalayalamPanel() {
    const samples = ['അറബിമലയാളം', 'ദുഃഖം', 'ഭക്തി', 'ബുദ്ധി', 'ഖാദിം', 'എന്റെ പള്ളി', 'കൂട്ടുകാർ'];
    return Card(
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
              maxLines: 4,
              minLines: 3,
              onChanged: (_) => _syncFromMalayalam(),
              decoration: InputDecoration(
                hintText: 'Type Malayalam text here...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: samples.map((w) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text(w, style: const TextStyle(fontSize: 12)),
                      onPressed: () {
                        _malayalamController.text = w;
                        _syncFromMalayalam();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
