import 'arabi_malayalam_engine.dart';
import 'manglish_engine.dart';

class WordSuggestion {
  final String arabi;
  final String manglish;
  final String malayalam;
  final bool isContinuation;
  final bool isLiveWord;

  const WordSuggestion({
    required this.arabi,
    required this.manglish,
    required this.malayalam,
    this.isContinuation = false,
    this.isLiveWord = false,
  });
}

class SuggestionEngine {
  static const List<(String, String, String)> lexicon = [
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
    ('ambalam', 'അമ്പലം', 'اَمْپَلَمْ'),
    ('kitab', 'കിതാബ്', 'کِتَابْ'),
    ('dua', 'ദുആ', 'دُعَاءْ'),
    ('namaskaram', 'നമസ്കാരം', 'نَمَسْکَاڔَمْ'),
    ('salam', 'സലാം', 'سَلَامْ'),
    ('malayalam', 'മലയാളം', 'مَلَيَاضَمْ'),
    ('arabimalayalam', 'അറബിമലയാളം', 'اَرَبِمَلَيَاضَمْ'),
    ('keralam', 'കേരളം', 'کٚيْڔَضَمْ'),
    ('kerala', 'കേരള', 'کٚيْڔَضَ'),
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
    ('kaadu', 'കാട്', 'کَاڊْ'),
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
    ('ellavarum', 'എല്ലാവരും', 'اٚل\u0651\u064Eاوَڔُمْ'),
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
    'اٚل\u0651\u064Eاوَڔُمْ': ['sukhamaano', 'varoo', 'santhosham'],
  };

  static String stripDiacritics(String s) {
    return s.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '');
  }

  static WordSuggestion? _byKey(String manglishKey, {bool isContinuation = false}) {
    for (final item in lexicon) {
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

  static List<WordSuggestion> getSuggestions({
    required String arabiText,
    String manglishText = '',
    String malayalamText = '',
    int activeTab = 0,
    bool useFa = false,
    bool arabicDigits = true,
  }) {
    final List<WordSuggestion> out = [];
    final Set<String> seenPairs = {};

    void addSug(WordSuggestion? s) {
      if (s == null) return;
      final key = '${s.arabi}|${s.manglish}';
      if (seenPairs.contains(key)) return;
      seenPairs.add(key);
      out.add(s);
    }

    final activeRaw = activeTab == 0
        ? manglishText
        : (activeTab == 1 ? malayalamText : arabiText);

    if (activeRaw.trim().isEmpty) {
      for (final key in ['assalamu', 'bismillah', 'arabimalayalam', 'namaskaram', 'ente', 'keralam']) {
        addSug(_byKey(key, isContinuation: true));
      }
      return out;
    }

    if (activeRaw.endsWith(' ') || activeRaw.endsWith('\n')) {
      final words = arabiText.trim().split(RegExp(r'\s+'));
      final lastWord = words.isNotEmpty ? words.last : '';
      var nextList = _nextWordMap[lastWord];
      if (nextList == null) {
        final strippedLast = stripDiacritics(lastWord);
        for (final entry in _nextWordMap.entries) {
          if (stripDiacritics(entry.key) == strippedLast) {
            nextList = entry.value;
            break;
          }
        }
      }
      if (nextList != null) {
        for (final key in nextList) {
          if (out.length >= 6) break;
          addSug(_byKey(key, isContinuation: true));
        }
      }
      return out;
    }

    if (activeTab == 0 && manglishText.isNotEmpty) {
      final rawToken = manglishText.split(RegExp(r'\s+')).last;
      final token = rawToken.toLowerCase();
      if (token.isEmpty) return out;

      if (RegExp(r'^[a-zA-Z]+$').hasMatch(rawToken)) {
        final liveMl = ManglishEngine.toMalayalam(rawToken);
        final liveArabi = ArabiMalayalamEngine.malayalamToArabi(
          liveMl,
          useFa: useFa,
          arabicDigits: arabicDigits,
        );
        if (liveArabi.isNotEmpty) {
          addSug(WordSuggestion(
            arabi: liveArabi,
            manglish: rawToken,
            malayalam: liveMl,
            isLiveWord: true,
          ));
        }
      }

      for (final item in lexicon) {
        if (item.$1.startsWith(token)) {
          addSug(WordSuggestion(
            arabi: ArabiMalayalamEngine.malayalamToArabi(item.$2, useFa: useFa, arabicDigits: arabicDigits),
            manglish: item.$1,
            malayalam: item.$2,
          ));
        }
        if (out.length >= 7) break;
      }

      if (out.length < 5 && token.length >= 2) {
        for (final item in lexicon) {
          if (!item.$1.startsWith(token) && item.$1.contains(token)) {
            addSug(WordSuggestion(
              arabi: ArabiMalayalamEngine.malayalamToArabi(item.$2, useFa: useFa, arabicDigits: arabicDigits),
              manglish: item.$1,
              malayalam: item.$2,
            ));
          }
          if (out.length >= 7) break;
        }
      }
      return out;
    }

    if (activeTab == 1 && malayalamText.isNotEmpty) {
      final token = malayalamText.split(RegExp(r'\s+')).last;
      if (token.isEmpty) return out;

      final liveArabi = ArabiMalayalamEngine.malayalamToArabi(
        token,
        useFa: useFa,
        arabicDigits: arabicDigits,
      );
      if (liveArabi.isNotEmpty) {
        addSug(WordSuggestion(
          arabi: liveArabi,
          manglish: token,
          malayalam: token,
          isLiveWord: true,
        ));
      }

      for (final item in lexicon) {
        if (item.$2.startsWith(token)) {
          addSug(WordSuggestion(
            arabi: ArabiMalayalamEngine.malayalamToArabi(item.$2, useFa: useFa, arabicDigits: arabicDigits),
            manglish: item.$1,
            malayalam: item.$2,
          ));
        }
        if (out.length >= 7) break;
      }

      if (out.length < 5 && token.length >= 2) {
        for (final item in lexicon) {
          if (!item.$2.startsWith(token) && item.$2.contains(token)) {
            addSug(WordSuggestion(
              arabi: ArabiMalayalamEngine.malayalamToArabi(item.$2, useFa: useFa, arabicDigits: arabicDigits),
              manglish: item.$1,
              malayalam: item.$2,
            ));
          }
          if (out.length >= 7) break;
        }
      }
      return out;
    }

    final token = arabiText.split(RegExp(r'\s+')).last;
    final strippedToken = stripDiacritics(token);
    if (strippedToken.isEmpty) return out;

    for (final item in lexicon) {
      if (item.$3.startsWith(token) || stripDiacritics(item.$3).startsWith(strippedToken)) {
        addSug(WordSuggestion(
          arabi: item.$3,
          manglish: item.$1,
          malayalam: item.$2,
        ));
      }
      if (out.length >= 7) break;
    }

    if (out.length < 5 && strippedToken.length >= 2) {
      for (final item in lexicon) {
        final strippedItem = stripDiacritics(item.$3);
        if (!strippedItem.startsWith(strippedToken) && strippedItem.contains(strippedToken)) {
          addSug(WordSuggestion(
            arabi: item.$3,
            manglish: item.$1,
            malayalam: item.$2,
          ));
        }
        if (out.length >= 7) break;
      }
    }

    return out;
  }
}
