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

  // Strictly 10 keys per row — numbers appear only in ?123 layer
  static const List<List<_KeyItem>> _fullLetterRows = [
    [
      _KeyItem(ArabiMalayalamEngine.fatha, 'ـَ', 'അ', tone: _KeyTone.vowel),
      _KeyItem(ArabiMalayalamEngine.kasra, 'ـِ', 'ഇ', tone: _KeyTone.vowel),
      _KeyItem(ArabiMalayalamEngine.damma, 'ـُ', 'ഉ', tone: _KeyTone.vowel),
      _KeyItem(ArabiMalayalamEngine.shortE, 'ـٚ', 'എ', tone: _KeyTone.vowel),
      _KeyItem(ArabiMalayalamEngine.shortO, 'ـٗ', 'ഒ', tone: _KeyTone.vowel),
      _KeyItem(ArabiMalayalamEngine.sukun, 'ـْ', '്', tone: _KeyTone.vowel),
      _KeyItem(ArabiMalayalamEngine.shadda, 'ـّ', 'ഇരട്ട', tone: _KeyTone.vowel),
      _KeyItem('\u0627', 'ا', 'ആ', tone: _KeyTone.vowel),
      _KeyItem('\u0622', 'آ', 'ആാ', tone: _KeyTone.vowel),
      _KeyItem('\u0621', 'ء', 'അ്', tone: _KeyTone.vowel),
    ],
    [
      _KeyItem('\u064B', 'ـً', 'അൻ', tone: _KeyTone.vowel),
      _KeyItem('\u064D', 'ـٍ', 'ഇൻ', tone: _KeyTone.vowel),
      _KeyItem('\u064C', 'ـٌ', 'ഉൻ', tone: _KeyTone.vowel),
      _KeyItem('\u0670', 'ـٰ', 'ആ', tone: _KeyTone.vowel),
      _KeyItem('\u0653', 'ـٓ', 'മദ്ദ്', tone: _KeyTone.vowel),
      _KeyItem('أ', 'أ', 'അ', tone: _KeyTone.vowel),
      _KeyItem('إ', 'إ', 'ഇ', tone: _KeyTone.vowel),
      _KeyItem('ؤ', 'ؤ', 'ഉ', tone: _KeyTone.vowel),
      _KeyItem('ئ', 'ئ', 'ഇ', tone: _KeyTone.vowel),
      _KeyItem('ى', 'ى', 'ആ', tone: _KeyTone.vowel),
    ],
    [
      _KeyItem('ک', 'ک', 'ക'),
      _KeyItem('کھ', 'کھ', 'ഖ'),
      _KeyItem('گ', 'گ', 'ഗ'),
      _KeyItem('گھ', 'گھ', 'ഘ'),
      _KeyItem('غ', 'غ', 'ങ'),
      _KeyItem('چ', 'چ', 'ച'),
      _KeyItem('چھ', 'چھ', 'ഛ'),
      _KeyItem('ج', 'ج', 'ജ'),
      _KeyItem('جھ', 'جھ', 'ഝ'),
      _KeyItem('ڿ', 'ڿ', 'ഞ'),
    ],
    [
      _KeyItem('ڊ', 'ڊ', 'ട'),
      _KeyItem('ڊھ', 'ڊھ', 'ഠ'),
      _KeyItem('ڗ', 'ڗ', 'ഡ'),
      _KeyItem('ڗھ', 'ڗھ', 'ഢ'),
      _KeyItem('ڹ', 'ڹ', 'ണ'),
      _KeyItem('ت', 'ت', 'ത'),
      _KeyItem('تھ', 'تھ', 'ഥ'),
      _KeyItem('د', 'د', 'ദ'),
      _KeyItem('دھ', 'دھ', 'ധ'),
      _KeyItem('ن', 'ن', 'ന'),
    ],
    [
      _KeyItem('پ', 'پ', 'പ'),
      _KeyItem('پھ', 'پھ', 'ഫ'),
      _KeyItem('ب', 'ب', 'ബ'),
      _KeyItem('بھ', 'بھ', 'ഭ'),
      _KeyItem('م', 'م', 'മ'),
      _KeyItem('ي', 'ي', 'യ'),
      _KeyItem('ڔ', 'ڔ', 'ര'),
      _KeyItem('ل', 'ل', 'ല'),
      _KeyItem('و', 'و', 'വ'),
      _KeyItem('ه', 'ه', 'ഹ'),
    ],
    [
      _KeyItem('ش', 'ش', 'ശ'),
      _KeyItem('ۺ', 'ۺ', 'ഷ'),
      _KeyItem('س', 'س', 'സ'),
      _KeyItem('ض', 'ض', 'ള'),
      _KeyItem('ژ', 'ژ', 'ഴ'),
      _KeyItem('ر', 'ر', 'റ'),
      _KeyItem('ع', 'ع', 'ഐൻ'),
      _KeyItem('ف', 'ف', 'ഫ'),
      _KeyItem('ق', 'ق', 'ഖ്'),
      _KeyItem('ث', 'ث', 'ഥ്'),
    ],
    [
      _KeyItem('ح', 'ح', 'ഹ്'),
      _KeyItem('خ', 'خ', 'ഖ്'),
      _KeyItem('ذ', 'ذ', 'ദ്'),
      _KeyItem('ز', 'ز', 'സ്'),
      _KeyItem('ص', 'ص', 'സ്വ'),
      _KeyItem('ط', 'ط', 'ത്വ'),
      _KeyItem('ظ', 'ظ', 'ഴ്വ'),
      _KeyItem('ك', 'ك', 'ക'),
      _KeyItem('ة', 'ة', 'ത'),
      _KeyItem('لا', 'لا', 'ലാ'),
    ],
  ];

  static const List<List<_KeyItem>> _symbolPunctRows = [
    [
      _KeyItem('،', '،', 'കോമ', tone: _KeyTone.symbol),
      _KeyItem('؟', '؟', 'ചോദ്യം', tone: _KeyTone.symbol),
      _KeyItem('؛', '؛', 'വിരാമം', tone: _KeyTone.symbol),
      _KeyItem('!', '!', 'ആശ്ച', tone: _KeyTone.symbol),
      _KeyItem(':', ':', 'കോളൻ', tone: _KeyTone.symbol),
      _KeyItem('(', '(', 'തുറ', tone: _KeyTone.symbol),
      _KeyItem(')', ')', 'അട', tone: _KeyTone.symbol),
      _KeyItem('[', '[', 'തുറ', tone: _KeyTone.symbol),
      _KeyItem(']', ']', 'അട', tone: _KeyTone.symbol),
      _KeyItem('/', '/', 'വര', tone: _KeyTone.symbol),
    ],
    [
      _KeyItem('.', '.', 'കുത്ത്', tone: _KeyTone.symbol),
      _KeyItem(',', ',', 'കോമ', tone: _KeyTone.symbol),
      _KeyItem('-', '-', 'വര', tone: _KeyTone.symbol),
      _KeyItem('+', '+', 'കൂട്ടൽ', tone: _KeyTone.symbol),
      _KeyItem('=', '=', 'സമം', tone: _KeyTone.symbol),
      _KeyItem('@', '@', 'അറ്റ്', tone: _KeyTone.symbol),
      _KeyItem('#', '#', 'ഹാഷ്', tone: _KeyTone.symbol),
      _KeyItem('%', '%', 'ശത', tone: _KeyTone.symbol),
      _KeyItem('"', '"', 'ഉദ്ധ', tone: _KeyTone.symbol),
      _KeyItem("'", "'", 'കുത്ത്', tone: _KeyTone.symbol),
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final symbolRows = widget.arabicDigits
        ? [_arabicNumberRow, _englishNumberRow, ..._symbolPunctRows]
        : [_englishNumberRow, _arabicNumberRow, ..._symbolPunctRows];

    final rows = _layer == _KeyboardLayer.letters ? _fullLetterRows : symbolRows;

    return SingleChildScrollView(
      child: Card(
        elevation: 0,
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE7E5E4),
          ),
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
                        ? 'അറബി-മലയാളം കീബോർഡ്'
                        : 'അക്കങ്ങളും ചിഹ്നങ്ങളും (٠-٩ · 0-9)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? const Color(0xFFE2E8F0)
                          : const Color(0xFF44403C),
                    ),
                  ),
                  FilledButton.tonal(
                    onPressed: widget.onBackspace,
                    style: FilledButton.styleFrom(
                      backgroundColor: isDark
                          ? const Color(0xFF450A0A)
                          : const Color(0xFFFEE2E2),
                      foregroundColor: isDark
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFF991B1B),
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
                  final isRtlRow = _layer == _KeyboardLayer.letters;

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
                                      const BoxConstraints(minHeight: 42),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isVowel
                                        ? (isDark
                                            ? const Color(0xFF422006)
                                            : const Color(0xFFFFFBEB))
                                        : isNum
                                            ? (isDark
                                                ? const Color(0xFF064E3B)
                                                : const Color(0xFFECFDF5))
                                            : (isDark
                                                ? const Color(0xFF1E293B)
                                                : const Color(0xFFFAFAF9)),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isVowel
                                          ? (isDark
                                              ? const Color(0xFFB45309)
                                              : const Color(0xFFFDE68A))
                                          : isNum
                                              ? (isDark
                                                  ? const Color(0xFF059669)
                                                  : const Color(0xFFA7F3D0))
                                              : (isDark
                                                  ? const Color(0xFF334155)
                                                  : const Color(0xFFE7E5E4)),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        k.label,
                                        style: isArabicScript
                                            ? GoogleFonts.amiri(
                                                fontSize: 17,
                                                fontWeight: isVowel || isNum
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                color: isVowel
                                                    ? (isDark
                                                        ? const Color(0xFFFDE68A)
                                                        : const Color(0xFF78350F))
                                                    : isNum
                                                        ? (isDark
                                                            ? const Color(0xFF6EE7B7)
                                                            : const Color(0xFF064E3B))
                                                        : (isDark
                                                            ? const Color(0xFFF1F5F9)
                                                            : const Color(0xFF1C1917)),
                                                height: 1.15,
                                              ).copyWith(
                                                fontFamilyFallback: const [
                                                  'Noto Naskh Arabic'
                                                ],
                                              )
                                            : TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w600,
                                                color: isNum
                                                    ? (isDark
                                                        ? const Color(0xFF6EE7B7)
                                                        : const Color(0xFF064E3B))
                                                    : (isDark
                                                        ? const Color(0xFFF1F5F9)
                                                        : const Color(0xFF1C1917)),
                                                height: 1.25,
                                              ),
                                      ),
                                      Text(
                                        k.hint,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 8.5,
                                          color: isVowel
                                              ? (isDark
                                                  ? const Color(0xFFFCD34D)
                                                  : const Color(0xFFB45309))
                                              : isNum
                                                  ? (isDark
                                                      ? const Color(0xFF34D399)
                                                      : const Color(0xFF047857))
                                                  : (isDark
                                                      ? const Color(0xFF94A3B8)
                                                      : const Color(0xFF57534E)),
                                          height: 1.1,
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
                            ? (isDark
                                ? const Color(0xFF059669)
                                : const Color(0xFF064E3B))
                            : (isDark
                                ? const Color(0xFF422006)
                                : const Color(0xFFFEF3C7)),
                        foregroundColor: _layer == _KeyboardLayer.symbols
                            ? Colors.white
                            : (isDark
                                ? const Color(0xFFFDE68A)
                                : const Color(0xFF78350F)),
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
                        foregroundColor: isDark
                            ? const Color(0xFFE2E8F0)
                            : const Color(0xFF1C1917),
                        side: BorderSide(
                          color: isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFD6D3D1),
                        ),
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 42),
                      ),
                      child: Text(
                        '،',
                        style: GoogleFonts.amiri(fontSize: 18).copyWith(
                          fontFamilyFallback: const ['Noto Naskh Arabic'],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 36,
                    child: FilledButton.tonal(
                      onPressed: () => widget.onInsert(' '),
                      style: FilledButton.styleFrom(
                        backgroundColor: isDark
                            ? const Color(0xFF064E3B)
                            : const Color(0xFFECFDF5),
                        foregroundColor: isDark
                            ? const Color(0xFF6EE7B7)
                            : const Color(0xFF064E3B),
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 42),
                      ),
                      child: const Text('സ്പേസ്', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 10,
                    child: OutlinedButton(
                      onPressed: () => widget.onInsert('.'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? const Color(0xFFE2E8F0)
                            : const Color(0xFF1C1917),
                        side: BorderSide(
                          color: isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFD6D3D1),
                        ),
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
                        foregroundColor: isDark
                            ? const Color(0xFFE2E8F0)
                            : const Color(0xFF1C1917),
                        side: BorderSide(
                          color: isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFD6D3D1),
                        ),
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 42),
                      ),
                      child: Text(
                        '؟',
                        style: GoogleFonts.amiri(fontSize: 16).copyWith(
                          fontFamilyFallback: const ['Noto Naskh Arabic'],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 15,
                    child: FilledButton(
                      onPressed: () => widget.onInsert('\n'),
                      style: FilledButton.styleFrom(
                        backgroundColor: isDark
                            ? const Color(0xFF059669)
                            : const Color(0xFF064E3B),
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
