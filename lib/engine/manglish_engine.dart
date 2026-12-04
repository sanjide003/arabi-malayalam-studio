class ManglishEngine {
  static const Map<String, String> _wordOverrides = {
    'malayalam': 'മലയാളം',
    'arabimalayalam': 'അറബിമലയാളം',
    'keralam': 'കേരളം',
    'kerala': 'കേരള',
    'palli': 'പള്ളി',
    'vellam': 'വെള്ളം',
    'veedu': 'വീട്',
    'naadu': 'നാട്',
    'kaadu': 'കാട്',
    'ente': 'എന്റെ',
    'avante': 'അവന്റെ',
    'ninte': 'നിന്റെ',
    'njangal': 'ഞങ്ങൾ',
    'ningal': 'നിങ്ങൾ',
    'koottukaar': 'കൂട്ടുകാർ',
    'koottukar': 'കൂട്ടുകാർ',
    'kuttikal': 'കുട്ടികൾ',
    'dukkham': 'ദുഃഖം',
    'duHkham': 'ദുഃഖം',
    'duHkhAm': 'ദുഃഖം',
    'namaskaram': 'നമസ്കാരം',
    'salam': 'സലാം',
    'assalamu': 'അസ്സലാമു',
    'alaikum': 'അലൈക്കും',
    'warahmathullahi': 'വറഹ്മത്തുല്ലാഹി',
    'wabarakathuhu': 'വബറകാതുഹു',
    'madrasa': 'മദ്രസ',
    'usthad': 'ഉസ്താദ്',
    'ambalam': 'അമ്പലം',
    'kitab': 'കിതാബ്',
    'bismillah': 'ബിസ്മില്ലാഹ്',
    'alhamdulillah': 'അൽഹംദുലില്ലാഹ്',
    'mashallah': 'മാഷാ അല്ലാഹ്',
    'inshallah': 'ഇൻഷാ അല്ലാഹ്',
    'subhanallah': 'സുബ്ഹാനല്ലാഹ്',
    'allahu': 'അല്ലാഹു',
    'akbar': 'അക്ബർ',
    'rasool': 'റസൂൽ',
    'nabi': 'നബി',
    'dua': 'ദുആ',
    'sukham': 'സുഖം',
    'sukhamaano': 'സുഖമാണോ',
    'nanni': 'നന്ദി',
    'vidyalayam': 'വിദ്യാലയം',
    'pusthakam': 'പുസ്തകം',
    'amma': 'അമ്മ',
    'uppa': 'ഉപ്പ',
    'umma': 'ഉമ്മ',
    'mazha': 'മഴ',
    'aksharam': 'അക്ഷരം',
    'bhasha': 'ഭാഷ',
    'bhakthi': 'ഭക്തി',
    'phalam': 'ഫലം',
    'buddhi': 'ബുദ്ധി',
    'khadim': 'ഖാദിം',
    'santhosham': 'സന്തോഷം',
    'kudumbam': 'കുടുംബം',
    'jeevitham': 'ജീവിതം',
    'samayam': 'സമയം',
    'divasam': 'ദിവസം',
    'raathri': 'രാത്രി',
    'ravile': 'രാവിലെ',
    'nalla': 'നല്ല',
    'valiya': 'വലിയ',
    'cheriya': 'ചെറിയ',
    'ellavarum': 'എല്ലാവരും',
    'innu': 'ഇന്ന്',
    'naale': 'നാളെ',
    'innale': 'ഇന്നലെ',
    'evide': 'എവിടെ',
    'enthu': 'എന്ത്',
    'aaranu': 'ആരാണ്',
    'varoo': 'വരൂ',
    'pokam': 'പോകാം',
    'padikkam': 'പഠിക്കാം',
    'ezhutham': 'എഴുതാം',
    'vayikkam': 'വായിക്കാം',
  };

  static const List<(String, String)> _consonants = [
    ('ksh', 'ക്ഷ'), ('chh', 'ഛ'), ('nth', 'ന്ത'), ('ndh', 'ന്ധ'), ('ntr', 'ന്റ'),
    ('kh', 'ഖ'), ('gh', 'ഘ'), ('ng', 'ങ'), ('ch', 'ച'), ('jh', 'ഝ'), ('nj', 'ഞ'),
    ('Th', 'ഠ'), ('Dh', 'ഢ'), ('th', 'ത'), ('dh', 'ധ'), ('ph', 'ഫ'), ('bh', 'ഭ'),
    ('sh', 'ശ'), ('Sh', 'ഷ'), ('zh', 'ഴ'), ('nt', 'ന്റ'), ('tt', 'റ്റ'), ('rr', 'റ്റ'),
    ('k', 'ക'), ('g', 'ഗ'), ('c', 'ച'), ('j', 'ജ'),
    ('T', 'ട'), ('D', 'ഡ'), ('N', 'ണ'),
    ('t', 'ത'), ('d', 'ദ'), ('n', 'ന'),
    ('p', 'പ'), ('f', 'ഫ'), ('b', 'ബ'), ('m', 'മ'),
    ('y', 'യ'), ('r', 'ര'), ('l', 'ല'), ('v', 'വ'), ('w', 'വ'),
    ('S', 'ഷ'), ('s', 'സ'), ('h', 'ഹ'),
    ('L', 'ള'), ('R', 'റ'), ('z', 'ഴ'), ('x', 'ക്ഷ'),
  ];

  static const List<(String, String, String)> _vowels = [
    ('aa', 'ആ', 'ാ'), ('ee', 'ഈ', 'ീ'), ('ii', 'ഈ', 'ീ'),
    ('oo', 'ഊ', 'ൂ'), ('uu', 'ഊ', 'ൂ'), ('ai', 'ഐ', 'ൈ'),
    ('au', 'ഔ', 'ൗ'), ('ou', 'ഔ', 'ൗ'), ('ae', 'ഏ', 'േ'),
    ('A', 'ആ', 'ാ'), ('I', 'ഈ', 'ീ'), ('U', 'ഊ', 'ൂ'),
    ('E', 'ഏ', 'േ'), ('O', 'ഓ', 'ോ'),
    ('a', 'അ', ''), ('i', 'ഇ', 'ി'), ('u', 'ഉ', 'ു'),
    ('e', 'എ', 'െ'), ('o', 'ഒ', 'ൊ'),
  ];

  static const Map<String, String> _finalChillu = {
    'ന': 'ൻ', 'ണ': 'ൺ', 'ര': 'ർ', 'ല': 'ൽ', 'ള': 'ൾ', 'മ': 'ം',
  };

  static bool _isAsciiLetter(String ch) {
    final c = ch.codeUnitAt(0);
    return (c >= 65 && c <= 90) || (c >= 97 && c <= 122);
  }

  static String _convertWord(String word) {
    if (word.isEmpty) return '';
    if (_wordOverrides.containsKey(word)) return _wordOverrides[word]!;
    final lower = word.toLowerCase();
    if (_wordOverrides.containsKey(lower)) return _wordOverrides[lower]!;

    final out = StringBuffer();
    int i = 0;
    final len = word.length;

    (String, String)? matchCons(int pos) {
      for (final item in _consonants) {
        if (word.startsWith(item.$1, pos)) return item;
      }
      return null;
    }

    (String, String, String)? matchVowel(int pos) {
      for (final item in _vowels) {
        if (word.startsWith(item.$1, pos)) return item;
      }
      return null;
    }

    while (i < len) {
      final ch = word[i];
      if (ch == 'H') {
        out.write('ഃ');
        i++;
        continue;
      }

      if (i + 1 < len && word[i] == word[i + 1] && _isAsciiLetter(ch)) {
        if (!'aeiouAEIOU'.contains(ch) && ch != 't' && ch != 'r') {
          final cMatch = matchCons(i);
          if (cMatch != null && cMatch.$1.length == 1) {
            out.write('${cMatch.$2}്');
            i += 1;
            continue;
          }
        }
      }

      final cMatch = matchCons(i);
      if (cMatch != null) {
        final mlCons = cMatch.$2;
        i += cMatch.$1.length;

        final vMatch = matchVowel(i);
        if (vMatch != null) {
          out.write(mlCons);
          out.write(vMatch.$3);
          i += vMatch.$1.length;
        } else {
          final isEnd = i >= len || !_isAsciiLetter(word[i]);
          final outStr = out.toString();
          if (isEnd &&
              _finalChillu.containsKey(mlCons) &&
              !outStr.endsWith('്')) {
            out.write(_finalChillu[mlCons]!);
          } else if (mlCons == 'മ' &&
              i < len &&
              'pbfm'.contains(word[i].toLowerCase())) {
            out.write('ം');
          } else {
            out.write('${mlCons}്');
          }
        }
        continue;
      }

      final vMatch = matchVowel(i);
      if (vMatch != null) {
        out.write(vMatch.$2);
        i += vMatch.$1.length;
        continue;
      }

      out.write(ch);
      i++;
    }
    return out.toString();
  }

  static String toMalayalam(String input) {
    if (input.isEmpty) return '';
    return input.replaceAllMapped(
      RegExp(r'[a-zA-Z]+'),
      (m) => _convertWord(m.group(0)!),
    );
  }
}
