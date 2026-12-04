import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../engine/arabi_malayalam_engine.dart';

class _KeyItem {
  final String char;
  final String label;
  final String hint;
  const _KeyItem(this.char, this.label, this.hint);
}

class ArabiKeyboard extends StatefulWidget {
  final ValueChanged<String> onInsert;
  final VoidCallback onBackspace;

  const ArabiKeyboard({
    super.key,
    required this.onInsert,
    required this.onBackspace,
  });

  @override
  State<ArabiKeyboard> createState() => _ArabiKeyboardState();
}

class _ArabiKeyboardState extends State<ArabiKeyboard> {
  int _layer = 1;

  static const List<_KeyItem> _diacritics = [
    _KeyItem(ArabiMalayalamEngine.fatha, 'ـَ', 'a'),
    _KeyItem(ArabiMalayalamEngine.kasra, 'ـِ', 'i'),
    _KeyItem(ArabiMalayalamEngine.damma, 'ـُ', 'u'),
    _KeyItem(ArabiMalayalamEngine.shortE, 'ـٚ', 'e'),
    _KeyItem(ArabiMalayalamEngine.shortO, 'ـٗ', 'o'),
    _KeyItem(ArabiMalayalamEngine.sukun, 'ـْ', 'stop'),
    _KeyItem(ArabiMalayalamEngine.shadda, 'ـّ', 'dbl'),
    _KeyItem('\u0627', 'ا', 'aa'),
    _KeyItem('\u0622', 'آ', 'Aa'),
    _KeyItem('\u064A', 'ي', 'ee'),
    _KeyItem('\u0648', 'و', 'oo'),
    _KeyItem('\u0621', 'ء', 'hamza'),
  ];

  static const List<List<_KeyItem>> _layer1 = [
    [
      _KeyItem('ک', 'ک', 'ka'), _KeyItem('کھ', 'کھ', 'kha'),
      _KeyItem('گ', 'گ', 'ga'), _KeyItem('گھ', 'گھ', 'gha'), _KeyItem('غ', 'غ', 'nga'),
    ],
    [
      _KeyItem('چ', 'چ', 'cha'), _KeyItem('چھ', 'چھ', 'chha'),
      _KeyItem('ج', 'ج', 'ja'), _KeyItem('جھ', 'جھ', 'jha'), _KeyItem('ڿ', 'ڿ', 'nja'),
    ],
    [
      _KeyItem('ڊ', 'ڊ', 'Ta'), _KeyItem('ڊھ', 'ڊھ', 'Tha'),
      _KeyItem('ڗ', 'ڗ', 'Da'), _KeyItem('ڗھ', 'ڗھ', 'Dha'), _KeyItem('ڹ', 'ڹ', 'Na'),
    ],
    [
      _KeyItem('ت', 'ت', 'tha'), _KeyItem('تھ', 'تھ', 'thha'),
      _KeyItem('د', 'د', 'da'), _KeyItem('دھ', 'دھ', 'dha'), _KeyItem('ن', 'ن', 'na'),
    ],
    [
      _KeyItem('پ', 'پ', 'pa'), _KeyItem('پھ', 'پھ', 'pha'),
      _KeyItem('ب', 'ب', 'ba'), _KeyItem('بھ', 'بھ', 'bha'), _KeyItem('م', 'م', 'ma'),
    ],
    [
      _KeyItem('ي', 'ي', 'ya'), _KeyItem('ڔ', 'ڔ', 'ra'),
      _KeyItem('ل', 'ل', 'la'), _KeyItem('و', 'و', 'va'), _KeyItem('ش', 'ش', 'sha'),
    ],
    [
      _KeyItem('ۺ', 'ۺ', 'Sha'), _KeyItem('س', 'س', 'sa'), _KeyItem('ه', 'ه', 'ha'),
      _KeyItem('ض', 'ض', 'La'), _KeyItem('ژ', 'ژ', 'zha'), _KeyItem('ر', 'ر', 'Ra'),
    ],
  ];

  static const List<List<_KeyItem>> _layer2 = [
    [
      _KeyItem('ث', 'ث', 'th'), _KeyItem('ح', 'ح', 'H'), _KeyItem('خ', 'خ', 'kh'),
      _KeyItem('ذ', 'ذ', 'dh'), _KeyItem('ز', 'ز', 'z'), _KeyItem('ص', 'ص', 'S'),
    ],
    [
      _KeyItem('ط', 'ط', 'T'), _KeyItem('ظ', 'ظ', 'Z'), _KeyItem('ع', 'ع', 'ain'),
      _KeyItem('ف', 'ف', 'f'), _KeyItem('ق', 'ق', 'q'), _KeyItem('ك', 'ك', 'k'),
    ],
    [
      _KeyItem('ة', 'ة', 't'), _KeyItem('ى', 'ى', 'a'), _KeyItem('أ', 'أ', 'a'),
      _KeyItem('إ', 'إ', 'i'), _KeyItem('ؤ', 'ؤ', 'u'), _KeyItem('ئ', 'ئ', 'i'),
    ],
    [
      _KeyItem('لا', 'لا', 'laa'), _KeyItem('ً', 'ـً', 'an'), _KeyItem('ٍ', 'ـٍ', 'in'),
      _KeyItem('ٌ', 'ـٌ', 'un'), _KeyItem('ٰ', 'ـٰ', 'aa'), _KeyItem('ٓ', 'ـٓ', 'mad'),
    ],
    [
      _KeyItem('٠', '٠', '0'), _KeyItem('١', '١', '1'), _KeyItem('٢', '٢', '2'),
      _KeyItem('٣', '٣', '3'), _KeyItem('٤', '٤', '4'),
    ],
    [
      _KeyItem('٥', '٥', '5'), _KeyItem('٦', '٦', '6'), _KeyItem('٧', '٧', '7'),
      _KeyItem('٨', '٨', '8'), _KeyItem('٩', '٩', '9'),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final rows = _layer == 1 ? _layer1 : _layer2;
    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        color: Colors.white,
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
                  Text(
                    _layer == 1 ? 'Arabi-Malayalam Keys' : 'Arabic Letters & Numerals',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF44403C),
                    ),
                  ),
                  Row(
                    children: [
                      FilledButton.tonal(
                        onPressed: () => setState(() => _layer = _layer == 1 ? 2 : 1),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFEF3C7),
                          foregroundColor: const Color(0xFF78350F),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          minimumSize: const Size(0, 30),
                        ),
                        child: Text(
                          _layer == 1 ? 'Arabic / 123' : 'Arabi-ML',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 6),
                      FilledButton.tonal(
                        onPressed: widget.onBackspace,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFEE2E2),
                          foregroundColor: const Color(0xFF991B1B),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          minimumSize: const Size(0, 30),
                        ),
                        child: const Icon(Icons.backspace_outlined, size: 16),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Directionality(
                textDirection: TextDirection.rtl,
                child: SizedBox(
                  height: 46,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _diacritics.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 4),
                    itemBuilder: (_, idx) {
                      final d = _diacritics[idx];
                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => widget.onInsert(d.char),
                        child: Container(
                          width: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                d.label,
                                style: GoogleFonts.notoNaskhArabic(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF78350F),
                                  height: 1.15,
                                ),
                              ),
                              Text(
                                d.hint,
                                style: const TextStyle(fontSize: 9, color: Color(0xFFB45309)),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  children: rows.map((row) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        children: row.map((k) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2.5),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () => widget.onInsert(k.char),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFAFAF9),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFFE7E5E4)),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        k.label,
                                        style: GoogleFonts.notoNaskhArabic(
                                          fontSize: 22,
                                          color: const Color(0xFF1C1917),
                                          height: 1.25,
                                        ),
                                      ),
                                      Text(
                                        k.hint,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF78716C),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      onPressed: () => widget.onInsert('،'),
                      child: Text('،', style: GoogleFonts.notoNaskhArabic(fontSize: 18)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 5,
                    child: FilledButton.tonal(
                      onPressed: () => widget.onInsert(' '),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFECFDF5),
                        foregroundColor: const Color(0xFF064E3B),
                      ),
                      child: const Text('Space'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      onPressed: () => widget.onInsert('؟'),
                      child: Text('؟', style: GoogleFonts.notoNaskhArabic(fontSize: 18)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: () => widget.onInsert('\n'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF064E3B),
                      ),
                      child: const Icon(Icons.keyboard_return, size: 18),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
