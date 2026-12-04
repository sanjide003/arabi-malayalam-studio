class _VowelParts {
  final String diacritic;
  final String extension;
  const _VowelParts(this.diacritic, this.extension);
}

class _ConsonantSpec {
  final String base;
  final bool aspirated;
  const _ConsonantSpec(this.base, this.aspirated);
}

class ArabiMalayalamEngine {
  static const String fatha = '\u064E';
  static const String kasra = '\u0650';
  static const String damma = '\u064F';
  static const String shortE = '\u065A';
  static const String shortO = '\u0657';
  static const String sukun = '\u0652';
  static const String shadda = '\u0651';
  static const String asp = '\u06BE';

  static const Set<String> aspiratedBases = {
    '\u06A9', '\u06AF', '\u0686', '\u062C', '\u068A',
    '\u0697', '\u062A', '\u062F', '\u067E', '\u0628',
  };

  static const Set<String> diacriticSet = {
    fatha, kasra, damma, shortE, shortO, sukun, shadda,
    '\u064B', '\u064C', '\u064D', '\u0670',
  };

  static const Set<String> _vowelMarks = {
    fatha, kasra, damma, shortE, shortO, sukun,
  };

  static const Map<String, String> _indepVowels = {
    '\u0D05': '\u0627\u064E',
    '\u0D06': '\u0622',
    '\u0D07': '\u0627\u0650',
    '\u0D08': '\u0627\u0650\u064A\u0652',
    '\u0D09': '\u0627\u064F',
    '\u0D0A': '\u0627\u064F\u0648\u0652',
    '\u0D0B': '\u0694\u0652',
    '\u0D0C': '\u0644\u0652',
    '\u0D0E': '\u0627\u065A',
    '\u0D0F': '\u0627\u065A\u064A\u0652',
    '\u0D10': '\u0627\u064E\u064A\u0652',
    '\u0D12': '\u0627\u0657',
    '\u0D13': '\u0627\u0657\u0648\u0652',
    '\u0D14': '\u0627\u064E\u0648\u0652',
    '\u0D60': '\u0694\u0652',
    '\u0D61': '\u0644\u0652',
  };

  static const Map<String, _VowelParts> _depVowels = {
    '\u0D3E': _VowelParts(fatha, '\u0627'),
    '\u0D3F': _VowelParts(kasra, ''),
    '\u0D40': _VowelParts(kasra, '\u064A\u0652'),
    '\u0D41': _VowelParts(damma, ''),
    '\u0D42': _VowelParts(damma, '\u0648\u0652'),
    '\u0D43': _VowelParts(sukun, '\u0694\u0652'),
    '\u0D44': _VowelParts(sukun, '\u0694\u0652'),
    '\u0D46': _VowelParts(shortE, ''),
    '\u0D47': _VowelParts(shortE, '\u064A\u0652'),
    '\u0D48': _VowelParts(fatha, '\u064A\u0652'),
    '\u0D4A': _VowelParts(shortO, ''),
    '\u0D4B': _VowelParts(shortO, '\u0648\u0652'),
    '\u0D57': _VowelParts(fatha, '\u0648\u0652'),
    '\u0D4C': _VowelParts(fatha, '\u0648\u0652'),
  };

  static const _VowelParts _inherentA = _VowelParts(fatha, '');
  static const _VowelParts _viramaVowel = _VowelParts(sukun, '');
  static const _VowelParts _samvruthokaram = _VowelParts(damma, '');

  static const Map<String, String> _chillus = {
    '\u0D7A': '\u06B9\u0652',
    '\u0D7B': '\u0646\u0652',
    '\u0D7C': '\u0694\u0652',
    '\u0D7D': '\u0644\u0652',
    '\u0D7E': '\u0636\u0652',
    '\u0D7F': '\u06A9\u0652',
  };

  static const List<String> _arabicDigits = [
    '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'
  ];

  static Map<String, _ConsonantSpec> _consonantsMap(bool useFa) {
    return {
      '\u0D15': const _ConsonantSpec('\u06A9', false),
      '\u0D16': const _ConsonantSpec('\u06A9', true),
      '\u0D17': const _ConsonantSpec('\u06AF', false),
      '\u0D18': const _ConsonantSpec('\u06AF', true),
      '\u0D19': const _ConsonantSpec('\u063A', false),
      '\u0D1A': const _ConsonantSpec('\u0686', false),
      '\u0D1B': const _ConsonantSpec('\u0686', true),
      '\u0D1C': const _ConsonantSpec('\u062C', false),
      '\u0D1D': const _ConsonantSpec('\u062C', true),
      '\u0D1E': const _ConsonantSpec('\u06BF', false),
      '\u0D1F': const _ConsonantSpec('\u068A', false),
      '\u0D20': const _ConsonantSpec('\u068A', true),
      '\u0D21': const _ConsonantSpec('\u0697', false),
      '\u0D22': const _ConsonantSpec('\u0697', true),
      '\u0D23': const _ConsonantSpec('\u06B9', false),
      '\u0D24': const _ConsonantSpec('\u062A', false),
      '\u0D25': const _ConsonantSpec('\u062A', true),
      '\u0D26': const _ConsonantSpec('\u062F', false),
      '\u0D27': const _ConsonantSpec('\u062F', true),
      '\u0D28': const _ConsonantSpec('\u0646', false),
      '\u0D2A': const _ConsonantSpec('\u067E', false),
      '\u0D2B': useFa
          ? const _ConsonantSpec('\u0641', false)
          : const _ConsonantSpec('\u067E', true),
      '\u0D2C': const _ConsonantSpec('\u0628', false),
      '\u0D2D': const _ConsonantSpec('\u0628', true),
      '\u0D2E': const _ConsonantSpec('\u0645', false),
      '\u0D2F': const _ConsonantSpec('\u064A', false),
      '\u0D30': const _ConsonantSpec('\u0694', false),
      '\u0D32': const _ConsonantSpec('\u0644', false),
      '\u0D35': const _ConsonantSpec('\u0648', false),
      '\u0D36': const _ConsonantSpec('\u0634', false),
      '\u0D37': const _ConsonantSpec('\u06FA', false),
      '\u0D38': const _ConsonantSpec('\u0633', false),
      '\u0D39': const _ConsonantSpec('\u0647', false),
      '\u0D33': const _ConsonantSpec('\u0636', false),
      '\u0D34': const _ConsonantSpec('\u0698', false),
      '\u0D31': const _ConsonantSpec('\u0631', false),
    };
  }

  static String _emitConsonant(
      String base, bool aspirated, bool hasShadda, _VowelParts vowel) {
    final buf = StringBuffer(base);
    if (hasShadda) buf.write(shadda);
    buf.write(vowel.diacritic);
    if (aspirated) buf.write(asp);
    buf.write(vowel.extension);
    return buf.toString();
  }

  static String malayalamToArabi(
    String rawInput, {
    bool useFa = false,
    bool arabicDigits = true,
  }) {
    if (rawInput.isEmpty) return '';
    final consMap = _consonantsMap(useFa);

    String text = rawInput
        .replaceAll('\u0D23\u0D4D\u200D', '\u0D7A')
        .replaceAll('\u0D28\u0D4D\u200D', '\u0D7B')
        .replaceAll('\u0D30\u0D4D\u200D', '\u0D7C')
        .replaceAll('\u0D32\u0D4D\u200D', '\u0D7D')
        .replaceAll('\u0D33\u0D4D\u200D', '\u0D7E')
        .replaceAll('\u0D15\u0D4D\u200D', '\u0D7F')
        .replaceAll('\u200C', '')
        .replaceAll('\u200D', '')
        .replaceAll('\u0D46\u0D3E', '\u0D4A')
        .replaceAll('\u0D47\u0D3E', '\u0D4B')
        .replaceAll('\u0D46\u0D57', '\u0D4C');

    final out = StringBuffer();
    int i = 0;
    final int n = text.length;

    (_VowelParts, int) consumeVowelAfter(int idx) {
      if (idx < n) {
        final next = text[idx];
        if (next == '\u0D4D') return (_viramaVowel, idx + 1);
        if (next == '\u0D41' && idx + 1 < n && text[idx + 1] == '\u0D4D') {
          return (_samvruthokaram, idx + 2);
        }
        final dep = _depVowels[next];
        if (dep != null) return (dep, idx + 1);
      }
      return (_inherentA, idx);
    }

    while (i < n) {
      final ch = text[i];

      if (ch == '\u0D31' &&
          i + 2 < n &&
          text[i + 1] == '\u0D4D' &&
          text[i + 2] == '\u0D31') {
        final (v, nextIdx) = consumeVowelAfter(i + 3);
        out.write(_emitConsonant('\u0694', false, true, v));
        i = nextIdx;
        continue;
      }

      if ((ch == '\u0D28' || ch == '\u0D7B') &&
          i + 2 < n &&
          text[i + 1] == '\u0D4D' &&
          text[i + 2] == '\u0D31') {
        final (v, nextIdx) = consumeVowelAfter(i + 3);
        out.write('\u0646\u0652');
        out.write(_emitConsonant('\u0694', false, false, v));
        i = nextIdx;
        continue;
      }

      if (ch == '\u0D15' &&
          i + 2 < n &&
          text[i + 1] == '\u0D4D' &&
          text[i + 2] == '\u0D37') {
        final (v, nextIdx) = consumeVowelAfter(i + 3);
        out.write('\u06A9\u0652');
        out.write(_emitConsonant('\u06FA', false, false, v));
        i = nextIdx;
        continue;
      }

      final c1 = consMap[ch];
      if (c1 != null && !c1.aspirated && i + 2 < n && text[i + 1] == '\u0D4D') {
        final c2 = consMap[text[i + 2]];
        if (c2 != null && c1.base == c2.base) {
          final (v, nextIdx) = consumeVowelAfter(i + 3);
          out.write(_emitConsonant(c2.base, c2.aspirated, true, v));
          i = nextIdx;
          continue;
        }
      }

      if (c1 != null) {
        final (v, nextIdx) = consumeVowelAfter(i + 1);
        out.write(_emitConsonant(c1.base, c1.aspirated, false, v));
        i = nextIdx;
        continue;
      }

      final indep = _indepVowels[ch];
      if (indep != null) {
        out.write(indep);
        i++;
        continue;
      }

      final chillu = _chillus[ch];
      if (chillu != null) {
        out.write(chillu);
        i++;
        continue;
      }

      if (ch == '\u0D02') {
        out.write('\u0645\u0652');
        i++;
        continue;
      }
      if (ch == '\u0D03') {
        out.write('\u0647\u0652');
        i++;
        continue;
      }
      if (ch == '\u0D4D') {
        final currentStr = out.toString();
        if (!currentStr.endsWith(sukun)) {
          out.write(sukun);
        }
        i++;
        continue;
      }

      if (arabicDigits) {
        final code = ch.codeUnitAt(0);
        if (code >= 48 && code <= 57) {
          out.write(_arabicDigits[code - 48]);
          i++;
          continue;
        }
        if (code >= 0x0D66 && code <= 0x0D6F) {
          out.write(_arabicDigits[code - 0x0D66]);
          i++;
          continue;
        }
      }

      if (ch == ',') {
        out.write('،');
        i++;
        continue;
      }
      if (ch == '?') {
        out.write('؟');
        i++;
        continue;
      }
      if (ch == ';') {
        out.write('؛');
        i++;
        continue;
      }

      out.write(ch);
      i++;
    }

    return out.toString();
  }

  static (String, int) smartInsert(
      String current, int start, int end, String insert) {
    final safeStart =
        start < 0 ? current.length : start.clamp(0, current.length);
    final safeEnd =
        end < 0 ? current.length : end.clamp(safeStart, current.length);
    final before = current.substring(0, safeStart);
    final after = current.substring(safeEnd);

    if (diacriticSet.contains(insert) && before.endsWith(asp)) {
      int baseIdx = before.length - 2;
      while (baseIdx >= 0 && diacriticSet.contains(before[baseIdx])) {
        baseIdx--;
      }
      if (baseIdx >= 0 && aspiratedBases.contains(before[baseIdx])) {
        final existingMarks = before.substring(baseIdx + 1, before.length - 1);
        String newBefore;
        if (insert == shadda) {
          if (existingMarks.contains(shadda)) {
            return (current, safeStart);
          }
          newBefore = before.substring(0, baseIdx + 1) +
              shadda +
              existingMarks +
              asp;
        } else if (_vowelMarks.contains(insert)) {
          final preserved = existingMarks
              .split('')
              .where((ch) => !_vowelMarks.contains(ch))
              .join();
          newBefore =
              before.substring(0, baseIdx + 1) + preserved + insert + asp;
        } else {
          newBefore = before.substring(0, before.length - 1) + insert + asp;
        }
        return (newBefore + after, newBefore.length);
      }
    }

    final updated = before + insert + after;
    return (updated, safeStart + insert.length);
  }
}
