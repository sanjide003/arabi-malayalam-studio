import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../engine/arabi_malayalam_engine.dart';

enum _KeyTone { number, vowel, letter, symbol }

class _KeyItem {
  final String char;
  final String label;
  final String hint;
  final _KeyTone tone;
  const _KeyItem(
    this.char,
    this.label,
    this.hint, {
    this.tone = _KeyTone.letter,
  });
}

enum _KeyboardLayer { letters, symbols }

class ArabiKeyboard extends StatefulWidget {
  final bool arabicDigits;
  final ValueChanged<String> onInsert;
  final VoidCallback onBackspace;

  const ArabiKeyboard({
    super.key,
    required this.arabicDigits,
    required this.onInsert,
    required this.onBackspace,
  });

  @override
  State<ArabiKeyboard> createState() => _ArabiKeyboardState();
}

class _ArabiKeyboardState extends State<ArabiKeyboard> {
  _KeyboardLayer _layer = _KeyboardLayer.letters;

  static const List<_KeyItem> _arabicNumberRow = [
    _KeyItem('١', '١', '1', tone: _KeyTone.number),
    _KeyItem('٢', '٢', '2', tone: _KeyTone.number),
    _KeyItem('٣', '٣', '3', tone: _KeyTone.number),
    _KeyItem('٤', '٤', '4', tone: _KeyTone.number),
    _KeyItem('٥', '٥', '5', tone: _KeyTone.number),
    _KeyItem('٦', '٦', '6', tone: _KeyTone.number),
    _KeyItem('٧', '٧', '7', tone: _KeyTone.number),
    _KeyItem('٨', '٨', '8', tone: _KeyTone.number),
    _KeyItem('٩', '٩', '9', tone: _KeyTone.number),
    _KeyItem('٠', '٠', '0', tone: _KeyTone.number),
  ];

  static const List<_KeyItem> _englishNumberRow = [
    _KeyItem('1', '1', '١', tone: _KeyTone.number),
    _KeyItem('2', '2', '٢', tone: _KeyTone.number),
    _KeyItem('3', '3', '٣', tone: _KeyTone.number),
    _KeyItem('4', '4', '٤', tone: _KeyTone.number),
    _KeyItem('5', '5', '٥', tone: _KeyTone.number),
    _KeyItem('6', '6', '٦', tone: _KeyTone.number),
    _KeyItem('7', '7', '٧', tone: _KeyTone.number),
    _KeyItem('8', '8', '٨', tone: _KeyTone.number),
    _KeyItem('9', '9', '٩', tone: _KeyTone.number),
    _KeyItem('0', '0', '٠', tone: _KeyTone.number),
  ];

  // Strictly 10 keys per row — all vowels, diacritics, Arabi-Malayalam consonants, and classical Arabic letters
  static const List<List<_KeyItem>> _fullLetterRows = [
    // Row 2: Core Vowels & Diacritics (10)
    [
      _KeyItem(ArabiMalayalamEngine.fatha, 'ـَ', 'a', tone: _KeyTone.vowel),
      _KeyItem(ArabiMalayalamEngine.kasra, 'ـِ', 'i', tone: _KeyTone.vowel),
      _KeyItem(ArabiMalayalamEngine.damma, 'ـُ', 'u', tone: _KeyTone.vowel),
      _KeyItem(ArabiMalayalamEngine.shortE, 'ـٚ', 'e', tone: _KeyTone.vowel),
      _KeyItem(ArabiMalayalamEngine.shortO, 'ـٗ', 'o', tone: _KeyTone.vowel),
      _KeyItem(ArabiMalayalamEngine.sukun, 'ـْ', 'stop', tone: _KeyTone.vowel),
      _KeyItem(ArabiMalayalamEngine.shadda, 'ـّ', 'dbl', tone: _KeyTone.vowel),
      _KeyItem('\u0627', 'ا', 'aa', tone: _KeyTone.vowel),
      _KeyItem('\u0622', 'آ', 'Aa', tone: _KeyTone.vowel),
      _KeyItem('\u0621', 'ء', 'hmz', tone: _KeyTone.vowel),
    ],
    // Row 3: Tanween, Alif/Hamza & Maddah Forms (10)
    [
      _KeyItem('\u064B', 'ـً', 'an', tone: _KeyTone.vowel),
      _KeyItem('\u064D', 'ـٍ', 'in', tone: _KeyTone.vowel),
      _KeyItem('\u064C', 'ـٌ', 'un', tone: _KeyTone.vowel),
      _KeyItem('\u0670', 'ـٰ', 'aa', tone: _KeyTone.vowel),
      _KeyItem('\u0653', 'ـٓ', 'mad', tone: _KeyTone.vowel),
      _KeyItem('أ', 'أ', 'a', tone: _KeyTone.vowel),
      _KeyItem('إ', 'إ', 'i', tone: _KeyTone.vowel),
      _KeyItem('ؤ', 'ؤ', 'u', tone: _KeyTone.vowel),
      _KeyItem('ئ', 'ئ', 'i', tone: _KeyTone.vowel),
      _KeyItem('ى', 'ى', 'aa', tone: _KeyTone.vowel),
    ],
    // Row 4: Velars & Palatals (10)
    [
      _KeyItem('ک', 'ک', 'ka'),
      _KeyItem('کھ', 'کھ', 'kha'),
      _KeyItem('گ', 'گ', 'ga'),
      _KeyItem('گھ', 'گھ', 'gha'),
      _KeyItem('غ', 'غ', 'nga'),
      _KeyItem('چ', 'چ', 'cha'),
      _KeyItem('چھ', 'چھ', 'chha'),
      _KeyItem('ج', 'ج', 'ja'),
      _KeyItem('جھ', 'جھ', 'jha'),
      _KeyItem('ڿ', 'ڿ', 'nja'),
    ],
    // Row 5: Retroflex & Dentals (10)
    [
      _KeyItem('ڊ', 'ڊ', 'Ta'),
      _KeyItem('ڊھ', 'ڊھ', 'Tha'),
      _KeyItem('ڗ', 'ڗ', 'Da'),
      _KeyItem('ڗھ', 'ڗھ', 'Dha'),
      _KeyItem('ڹ', 'ڹ', 'Na'),
      _KeyItem('ت', 'ت', 'tha'),
      _KeyItem('تھ', 'تھ', 'thha'),
      _KeyItem('د', 'د', 'da'),
      _KeyItem('دھ', 'دھ', 'dha'),
      _KeyItem('ن', 'ن', 'na'),
    ],
    // Row 6: Labials, Liquids & Ha (10)
    [
      _KeyItem('پ', 'پ', 'pa'),
      _KeyItem('پھ', 'پھ', 'pha'),
      _KeyItem('ب', 'ب', 'ba'),
      _KeyItem('بھ', 'بھ', 'bha'),
      _KeyItem('م', 'م', 'ma'),
      _KeyItem('ي', 'ي', 'ya'),
      _KeyItem('ڔ', 'ڔ', 'ra'),
      _KeyItem('ل', 'ل', 'la'),
      _KeyItem('و', 'و', 'va'),
      _KeyItem('ه', 'ه', 'ha'),
    ],
    // Row 7: Sibilants, Ra & Core Arabic (10)
    [
      _KeyItem('ش', 'ش', 'sha'),
      _KeyItem('ۺ', 'ۺ', 'Sha'),
      _KeyItem('س', 'س', 'sa'),
      _KeyItem('ض', 'ض', 'La'),
      _KeyItem('ژ', 'ژ', 'zha'),
      _KeyItem('ر', 'ر', 'Ra'),
      _KeyItem('ع', 'ع', 'ain'),
      _KeyItem('ف', 'ف', 'fa'),
      _KeyItem('ق', 'ق', 'qa'),
      _KeyItem('ث', 'ث', 'th'),
    ],
    // Row 8: Remaining Classical Arabic Letters (10)
    [
      _KeyItem('ح', 'ح', 'H'),
      _KeyItem('خ', 'خ', 'kh'),
      _KeyItem('ذ', 'ذ', 'dh'),
      _KeyItem('ز', 'ز', 'z'),
      _KeyItem('ص', 'ص', 'S'),
      _KeyItem('ط', 'ط', 'T'),
      _KeyItem('ظ', 'ظ', 'Z'),
      _KeyItem('ك', 'ك', 'k'),
      _KeyItem('ة', 'ة', 't'),
      _KeyItem('لا', 'لا', 'laa'),
    ],
  ];

  // Dedicated ?123 Numbers & Symbols layer (strictly 10 keys per row)
  static const List<List<_KeyItem>> _symbolRows = [
    _arabicNumberRow,
    _englishNumberRow,
    [
      _KeyItem('،', '،', 'ar,', tone: _KeyTone.symbol),
      _KeyItem('؟', '؟', 'ar?', tone: _KeyTone.symbol),
      _KeyItem('؛', '؛', 'ar;', tone: _KeyTone.symbol),
      _KeyItem('!', '!', 'excl', tone: _KeyTone.symbol),
      _KeyItem(':', ':', 'col', tone: _KeyTone.symbol),
      _KeyItem('(', '(', 'op', tone: _KeyTone.symbol),
      _KeyItem(')', ')', 'cl', tone: _KeyTone.symbol),
      _KeyItem('[', '[', 'lb', tone: _KeyTone.symbol),
      _KeyItem(']', ']', 'rb', tone: _KeyTone.symbol),
      _KeyItem('/', '/', 'sl', tone: _KeyTone.symbol),
    ],
    [
      _KeyItem('.', '.', 'dot', tone: _KeyTone.symbol),
      _KeyItem(',', ',', 'com', tone: _KeyTone.symbol),
      _KeyItem('-', '-', 'dsh', tone: _KeyTone.symbol),
      _KeyItem('+', '+', 'pls', tone: _KeyTone.symbol),
      _KeyItem('=', '=', 'eq', tone: _KeyTone.symbol),
      _KeyItem('@', '@', 'at', tone: _KeyTone.symbol),
      _KeyItem('#', '#', 'hsh', tone: _KeyTone.symbol),
      _KeyItem('%', '%', 'pct', tone: _KeyTone.symbol),
      _KeyItem('"', '"', 'qt', tone: _KeyTone.symbol),
      _KeyItem("'", "'", 'ap', tone: _KeyTone.symbol),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final activeNumberRow =
        widget.arabicDigits ? _arabicNumberRow : _englishNumberRow;
    final rows = _layer == _KeyboardLayer.letters
        ? [activeNumberRow, ..._fullLetterRows]
        : _symbolRows;

    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE7E5E4)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _layer == _KeyboardLayer.letters
                        ? 'Full 10-Key Keyboard · ${widget.arabicDigits ? '٠–٩' : '0–9'}'
                        : 'Numbers & Symbols (٠-٩ · 0-9)',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF44403C),
                    ),
                  ),
                  FilledButton.tonal(
                    onPressed: widget.onBackspace,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFEE2E2),
                      foregroundColor: const Color(0xFF991B1B),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(44, 32),
                    ),
                    child: const Icon(Icons.backspace_outlined, size: 16),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Column(
                children: List.generate(rows.length, (rIdx) {
                  final row = rows[rIdx];
                  final isNumberRow =
                      _layer == _KeyboardLayer.letters && rIdx == 0;
                  final isRtlRow =
                      _layer == _KeyboardLayer.letters && !isNumberRow;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Directionality(
                      textDirection:
                          isRtlRow ? TextDirection.rtl : TextDirection.ltr,
                      child: Row(
                        children: row.map((k) {
                          final isVowel = k.tone == _KeyTone.vowel;
                          final isNum = k.tone == _KeyTone.number;
                          final isArabicScript =
                              k.tone == _KeyTone.vowel ||
                              k.tone == _KeyTone.letter ||
                              (isNum &&
                                  RegExp(r'[\u0660-\u0669]').hasMatch(k.label));

                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 1),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => widget.onInsert(k.char),
                                child: Container(
                                  constraints:
                                      const BoxConstraints(minHeight: 40),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isVowel
                                        ? const Color(0xFFFFFBEB)
                                        : isNum
                                            ? const Color(0xFFECFDF5)
                                            : const Color(0xFFFAFAF9),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isVowel
                                          ? const Color(0xFFFDE68A)
                                          : isNum
                                              ? const Color(0xFFA7F3D0)
                                              : const Color(0xFFE7E5E4),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        k.label,
                                        style: isArabicScript
                                            ? GoogleFonts.notoNaskhArabic(
                                                fontSize: 16,
                                                fontWeight: isVowel || isNum
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                color: isVowel
                                                    ? const Color(0xFF78350F)
                                                    : isNum
                                                        ? const Color(0xFF064E3B)
                                                        : const Color(0xFF1C1917),
                                                height: 1.15,
                                              )
                                            : TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w600,
                                                color: isNum
                                                    ? const Color(0xFF064E3B)
                                                    : const Color(0xFF1C1917),
                                                height: 1.25,
                                              ),
                                      ),
                                      Text(
                                        k.hint,
                                        style: TextStyle(
                                          fontSize: 8.5,
                                          color: isVowel
                                              ? const Color(0xFFB45309)
                                              : isNum
                                                  ? const Color(0xFF047857)
                                                  : const Color(0xFF78716C),
                                          height: 1.05,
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
                    ),
                  );
                }),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    flex: 17,
                    child: FilledButton.tonal(
                      onPressed: () => setState(() {
                        _layer = _layer == _KeyboardLayer.letters
                            ? _KeyboardLayer.symbols
                            : _KeyboardLayer.letters;
                      }),
                      style: FilledButton.styleFrom(
                        backgroundColor: _layer == _KeyboardLayer.symbols
                            ? const Color(0xFF064E3B)
                            : const Color(0xFFFEF3C7),
                        foregroundColor: _layer == _KeyboardLayer.symbols
                            ? Colors.white
                            : const Color(0xFF78350F),
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 42),
                      ),
                      child: Text(
                        _layer == _KeyboardLayer.letters ? '?123' : 'അ/ع',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 10,
                    child: OutlinedButton(
                      onPressed: () => widget.onInsert('،'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 42),
                      ),
                      child: Text(
                        '،',
                        style: GoogleFonts.notoNaskhArabic(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 36,
                    child: FilledButton.tonal(
                      onPressed: () => widget.onInsert(' '),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFECFDF5),
                        foregroundColor: const Color(0xFF064E3B),
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 42),
                      ),
                      child: const Text('Space', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 10,
                    child: OutlinedButton(
                      onPressed: () => widget.onInsert('.'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 42),
                      ),
                      child: const Text(
                        '.',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 10,
                    child: OutlinedButton(
                      onPressed: () => widget.onInsert('؟'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 42),
                      ),
                      child: Text(
                        '؟',
                        style: GoogleFonts.notoNaskhArabic(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 15,
                    child: FilledButton(
                      onPressed: () => widget.onInsert('\n'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF064E3B),
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 42),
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
