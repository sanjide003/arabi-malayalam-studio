import 'arabi_malayalam_engine.dart';

class WordSuggestion {
  final String arabi;
  final String manglish;
  final String malayalam;
  final bool isContinuation;

  const WordSuggestion({
    required this.arabi,
    required this.manglish,
    required this.malayalam,
    this.isContinuation = false,
  });
}

class SuggestionEngine {
  static const List<(String, String, String)> _lexicon = [
    ('assalamu', 'അസ്സലാമു', 'اَس\u0651\u064Eلَامُ'),
    ('alaikum', 'അലൈക്കും', 'عَلَيْکُمْ'),
    ('warahmathullahi', 'വറഹ്മത്തുല്ലാഹി', 'وَرَحْمَةُ اللهِ'),
    ('wabarakathuhu', 'വബറകാതുഹു', 'وَبَرَکَاتُهُ'),
    ('bismillah', 'ബിസ്മില്ലാഹ്', 'بِسْمِ اللهِ'),
    ('alhamdulillah', 'അൽഹംദുലില്ലാഹ്', 'اَلْحَمْدُ لِلّٰهِ'),
    ('inshallah', 'ഇൻഷാ അല്ലാഹ്', 'اِنْ شَاءَ اللهُ'),
    ('mashallah', 'മാഷാ അല്ലാഹ്', 'مَا شَاءَ اللهُ'),
    ('subhanallah', 'സുബ്ഹാനല്ലാഹ്', 'سُبْحَانَ اللهِ'),
    ('allahu', 'അല്ലാഹു', 'اَللهُ'),
    ('akbar', 'അക്ബർ', 'اَکْبَرْ'),
    ('rasool', 'റസൂൽ', 'رَسُوْلْ'),
    ('nabi', 'നബി', 'نَبِيْ'),
    ('madrasa', 'മദ്രസ', 'مَدْڔَسَ'),
    ('usthad', 'ഉസ്താദ്', 'اُسْتَادْ'),
    ('kitab', 'കിതാബ്', 'کِتَابْ'),
    ('dua', 'ദുആ', 'دُعَاءْ'),
    ('namaskaram', 'നമസ്കാരം', 'نَمَسْکَاڔَمْ'),
    ('malayalam', 'മലയാളം', 'مَلَيَاضَمْ'),
    ('arabimalayalam', 'അറബിമലയാളം', 'اَرَبِمَلَيَاضَمْ'),
    ('keralam', 'കേരളം', 'کٚيْڔَضَمْ'),
    ('ente', 'എന്റെ', 'اٚنْڔٚ'),
    ('ninte', 'നിന്റെ', 'نِنْڔٚ'),
    ('avante', 'അവന്റെ', 'اَوَنْڔٚ'),
    ('njangal', 'ഞങ്ങൾ', 'ڿَغْغَضْ'),
    ('ningal', 'നിങ്ങൾ', 'نِغْغَضْ'),
    ('amma', 'അമ്മ', 'اَم\u0651\u064E'),
    ('uppa', 'ഉപ്പ', 'اُپ\u0651\u064E'),
    ('umma', 'ഉമ്മ', 'اُم\u0651\u064E'),
    ('palli', 'പള്ളി', 'پَض\u0651\u0650'),
    ('veedu', 'വീട്', 'وِيْڊْ'),
    ('naadu', 'നാട്', 'نَاڊْ'),
    ('vellam', 'വെള്ളം', 'وٚض\u0651\u064Eمْ'),
    ('mazha', 'മഴ', 'مَژَ'),
    ('kuttikal', 'കുട്ടികൾ', 'کُڊ\u0651\u0650کَضْ'),
    ('koottukaar', 'കൂട്ടുകാർ', 'کُوْڊ\u0651\u064Fکَاڔْ'),
    ('pusthakam', 'പുസ്തകം', 'پُسْتَکَمْ'),
    ('vidyalayam', 'വിദ്യാലയം', 'وِدْيَالَيَمْ'),
    ('aksharam', 'അക്ഷരം', 'اَکْۺَڔَمْ'),
    ('bhasha', 'ഭാഷ', 'بَھاۺَ'),
    ('sukham', 'സുഖം', 'سُکَھمْ'),
    ('sukhamaano', 'സുഖമാണോ', 'سُکَھمَاڹٗوْ'),
    ('nanni', 'നന്ദി', 'نَنْدِ'),
    ('dukkham', 'ദുഃഖം', 'دُهْکَھمْ'),
    ('bhakthi', 'ഭക്തി', 'بَھکْتِ'),
    ('phalam', 'ഫലം', 'پَھلَمْ'),
    ('buddhi', 'ബുദ്ധി', 'بُد\u0651\u0650ھ'),
    ('khadim', 'ഖാദിം', 'کَھادِمْ'),
    ('santhosham', 'സന്തോഷം', 'سَنْتٗوْۺَمْ'),
    ('kudumbam', 'കുടുംബം', 'کُڗُمْبَمْ'),
    ('jeevitham', 'ജീവിതം', 'جِيْوِتَمْ'),
    ('samayam', 'സമയം', 'سَمَيَمْ'),
    ('divasam', 'ദിവസം', 'دِوَسَمْ'),
    ('raathri', 'രാത്രി', 'ڔَاتْڔِ'),
    ('ravile', 'രാവിലെ', 'ڔَاوِلٚ'),
    ('nalla', 'നല്ല', 'نَل\u0651\u064E'),
    ('valiya', 'വലിയ', 'وَلِيَ'),
    ('cheriya', 'ചെറിയ', 'چٚڔِيَ'),
    ('ellavarum', 'എല്ലാവരും', 'اٚل\u0651\u064َاوَڔُمْ'),
    ('innu', 'ഇന്ന്', 'اِن\u0651\u064F'),
    ('naale', 'നാളെ', 'نَاضٚ'),
    ('innale', 'ഇന്നലെ', 'اِن\u0651\u064Eلٚ'),
    ('evide', 'എവിടെ', 'اٚوِڊٚ'),
    ('enthu', 'എന്ത്', 'اٚنْتُ'),
    ('aaranu', 'ആരാണ്', 'آڔَاڹْ'),
    ('varoo', 'വരൂ', 'وَڔُوْ'),
    ('pokam', 'പോകാം', 'پٗوْکَامْ'),
    ('padikkam', 'പഠിക്കാം', 'پَڊِھک\u0651\u064Eامْ'),
    ('ezhutham', 'എഴുതാം', 'اٚژُتَامْ'),
    ('vayikkam', 'വായിക്കാം', 'وَايِک\u0651\u064Eامْ'),
  ];

  /// Next-word continuity map keyed by normalized previous Arabi-Malayalam word.
  static const Map<String, List<String>> _nextWordMap = {
    'اَس\u0651\u064Eلَامُ': ['alaikum', 'warahmathullahi'],
    'عَلَيْکُمْ': ['warahmathullahi', 'sukhamaano', 'ellavarum'],
    'وَرَحْمَةُ': ['wabarakathuhu'],
    'بِسْمِ': ['allahu', 'inshallah'],
    'اَللهُ': ['akbar', 'alhamdulillah', 'inshallah'],
    'اٚنْڔٚ': ['veedu', 'naadu', 'palli', 'madrasa', 'umma', 'uppa', 'amma', 'kudumbam', 'pusthakam'],
    'نِنْڔٚ': ['veedu', 'naadu', 'pusthakam', 'kudumbam'],
    'اَوَنْڔٚ': ['veedu', 'pusthakam', 'koottukaar'],
    'کٚيْڔَضَمْ': ['malayalam', 'naadu', 'nalla'],
    'مَلَيَاضَمْ': ['bhasha', 'padikkam', 'ezhutham', 'vayikkam'],
    'اَرَبِمَلَيَاضَمْ': ['bhasha', 'padikkam', 'ezhutham', 'kitab'],
    'نَمَسْکَاڔَمْ': ['sukhamaano', 'ellavarum', 'koottukaar'],
    'نَل\u0651\u064E': ['divasam', 'samayam', 'naadu', 'vellam', 'kuttikal'],
    'اِن\u0651\u064F': ['nalla', 'ravile', 'madrasa', 'palli'],
    'نَاضٚ': ['ravile', 'madrasa', 'pokam', 'varoo'],
    'مَدْڔَسَ': ['usthad', 'kuttikal', 'kitab', 'padikkam'],
    'پَض\u0651\u0650': ['dua', 'namaskaram', 'pokam'],
    'اٚل\u0651\u064َاوَڔُمْ': ['sukhamaano', 'varoo', 'santhosham'],
  };

  static String _stripDiacritics(String s) {
    return s.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');
  }

  static WordSuggestion? _byKey(String manglishKey, {bool isContinuation = false}) {
    for (final item in _lexicon) {
      if (item.$1 == manglishKey) {
        return WordSuggestion(
          arabi: item.$3,
          manglish: item.$1,
          malayalam: item.$2,
          isContinuation: isContinuation,
        );
      }
    }
    return null;
  }

  /// Returns live autocomplete OR next-word continuity suggestions for ANY input mode.
  static List<WordSuggestion> getSuggestions({
    required String arabiText,
    String manglishText = '',
    String malayalamText = '',
    int activeTab = 0,
    bool useFa = false,
    bool arabicDigits = true,
  }) {
    final List<WordSuggestion> out = [];
    final Set<String> seen = {};

    void addSug(WordSuggestion? s) {
      if (s == null || seen.contains(s.arabi)) return;
      seen.add(s.arabi);
      out.add(s);
    }

    // 1. Check if the active text ends with a space → NEXT-WORD CONTINUITY mode!
    final activeRaw = activeTab == 0
        ? manglishText
        : (activeTab == 1 ? malayalamText : arabiText);

    if (activeRaw.isEmpty) {
      // Starter phrases when empty
      for (final key in ['assalamu', 'bismillah', 'arabimalayalam', 'namaskaram', 'ente', 'keralam']) {
        addSug(_byKey(key, isContinuation: true));
      }
      return out;
    }

    if (activeRaw.endsWith(' ') || activeRaw.endsWith('\n')) {
      final words = arabiText.trim().split(RegExp(r'\s+'));
      final lastWord = words.isNotEmpty ? words.last : '';
      final directNext = _nextWordMap[lastWord];
      if (directNext != null) {
        for (final key in directNext) {
          addSug(_byKey(key, isContinuation: true));
        }
      } else {
        // Fallback match ignoring diacritics
        final strippedLast = _stripDiacritics(lastWord);
        for (final entry in _nextWordMap.entries) {
          if (_stripDiacritics(entry.key) == strippedLast) {
            for (final key in entry.value) {
              addSug(_byKey(key, isContinuation: true));
            }
            break;
          }
        }
      }
      // Fill remaining slots with common continuation words
      for (final key in ['nalla', 'ente', 'inshallah', 'alhamdulillah', 'santhosham', 'nanni']) {
        if (out.length >= 7) break;
        addSug(_byKey(key, isContinuation: true));
      }
      return out;
    }

    // 2. Partial word AUTOCOMPLETE mode
    if (activeTab == 0 && manglishText.isNotEmpty) {
      final token = manglishText.split(RegExp(r'\s+')).last.toLowerCase();
      if (token.isNotEmpty) {
        for (final item in _lexicon) {
          if (item.$1.startsWith(token)) {
            addSug(WordSuggestion(
              arabi: ArabiMalayalamEngine.malayalamToArabi(item.$2, useFa: useFa, arabicDigits: arabicDigits),
              manglish: item.$1,
              malayalam: item.$2,
            ));
          }
          if (out.length >= 7) break;
        }
      }
    } else if (activeTab == 1 && malayalamText.isNotEmpty) {
      final token = malayalamText.split(RegExp(r'\s+')).last;
      if (token.isNotEmpty) {
        for (final item in _lexicon) {
          if (item.$2.startsWith(token)) {
            addSug(WordSuggestion(
              arabi: ArabiMalayalamEngine.malayalamToArabi(item.$2, useFa: useFa, arabicDigits: arabicDigits),
              manglish: item.$1,
              malayalam: item.$2,
            ));
          }
          if (out.length >= 7) break;
        }
      }
    } else {
      // Arabi-Malayalam Keyboard or Handwriting mode: match by Arabi prefix (with or without diacritics)
      final token = arabiText.split(RegExp(r'\s+')).last;
      final strippedToken = _stripDiacritics(token);
      if (strippedToken.isNotEmpty) {
        for (final item in _lexicon) {
          if (item.$3.startsWith(token) || _stripDiacritics(item.$3).startsWith(strippedToken)) {
            addSug(WordSuggestion(
              arabi: item.$3,
              manglish: item.$1,
              malayalam: item.$2,
            ));
          }
          if (out.length >= 7) break;
        }
      }
    }

    // If few matches, append continuity hints from the current word if it's already complete
    final currentArabiWord = arabiText.trim().split(RegExp(r'\s+')).last;
    final nextList = _nextWordMap[currentArabiWord];
    if (nextList != null) {
      for (final key in nextList) {
        if (out.length >= 7) break;
        addSug(_byKey(key, isContinuation: true));
      }
    }

    return out;
  }
}
