import { malayalamToArabi, stripDiacritics } from './arabiMalayalamEngine';
import { manglishToMalayalam } from './manglishEngine';

export interface WordSuggestion {
  arabi: string;
  manglish: string;
  malayalam: string;
  isContinuation: boolean;
  isLiveWord?: boolean;
}

export type StudioTab = 'manglish' | 'malayalam' | 'keyboard' | 'draw';

export const LEXICON: ReadonlyArray<[string, string, string]> = [
  ['assalamu', 'അസ്സലാമു', 'الس\u0651\u064Eلَامُ'],
  ['alaikum', 'അലൈക്കും', 'عَلَيْكُمْ'],
  ['warahmathullahi', 'വറഹ്മത്തുല്ലാഹി', 'وَرَحْمَةُ اللّٰهِ'],
  ['wabarakathuhu', 'വബറകാതുഹു', 'وَبَرَكَاتُهُ'],
  ['bismillah', 'ബിസ്മില്ലാഹ്', 'بِسْمِ اللّٰهِ'],
  ['alhamdulillah', 'അൽഹംദുലില്ലാഹ്', 'الْحَمْدُ لِلّٰهِ'],
  ['inshallah', 'ഇൻഷാഅല്ലാഹ്', 'إِنْ شَاءَ اللّٰهُ'],
  ['mashallah', 'മാഷാഅല്ലാഹ്', 'مَا شَاءَ اللّٰهُ'],
  ['subhanallah', 'സുബ്ഹാനല്ലാഹ്', 'سُبْحَانَ اللّٰهِ'],
  ['astaghfirullah', 'അസ്തഗ്ഫിറുല്ലാഹ്', 'أَسْتَغْفِرُ اللّٰهَ'],
  ['jazakallah', 'ജസാക്കല്ലാഹ്', 'جَزَاكَ اللّٰهُ'],
  ['ameen', 'ആമീൻ', 'آمِين'],
  ['shukran', 'ശുക്രൻ', 'شُكْرًا'],
  ['allahu', 'അല്ലാഹു', 'اللّٰهُ'],
  ['akbar', 'അക്ബർ', 'أَكْبَر'],
  ['rasool', 'റസൂൽ', 'رَسُول'],
  ['nabi', 'നബി', 'نَبِيّ'],
  ['quran', 'ഖുർആൻ', 'الْقُرْآن'],
  ['ramadan', 'റമദാൻ', 'رَمَضَان'],
  ['masjid', 'മസ്ജിദ്', 'مَسْجِد'],
  ['madrasa', 'മദ്രസ', 'مَدْرَسَة'],
  ['usthad', 'ഉസ്താദ്', 'أُسْتَاذ'],
  ['kitab', 'കിതാബ്', 'كِتَاب'],
  ['dua', 'ദുആ', 'دُعَاء'],
  ['salam', 'സലാം', 'سَلَام'],
  ['muhammad', 'മുഹമ്മദ്', 'مُحَم\u0651\u064Eد'],
  ['ibrahim', 'ഇബ്രാഹീം', 'إِبْرَاهِيم'],
  ['abdullah', 'അബ്ദുല്ല', 'عَبْدُ اللّٰه'],
  ['abdurrahman', 'അബ്ദുറഹ്മാൻ', 'عَبْدُ الر\u0651\u064Eحْمٰن'],
  ['ismail', 'ഇസ്മായീൽ', 'إِسْمَاعِيل'],
  ['yusuf', 'യൂസുഫ്', 'يُوسُف'],
  ['umar', 'ഉമർ', 'عُمَر'],
  ['ali', 'അലി', 'عَلِي\u0651'],
  ['fathima', 'ഫാത്തിമ', 'فَاطِمَة'],
  ['ayesha', 'ആയിഷ', 'عَائِشَة'],
  ['khadija', 'ഖദീജ', 'خَدِيجَة'],
  ['ambalam', 'അമ്പലം', 'اَمْپَلَمْ'],
  ['namaskaram', 'നമസ്കാരം', 'نَمَسْکَاڔَمْ'],
  ['malayalam', 'മലയാളം', 'مَلَيَاضَمْ'],
  ['arabimalayalam', 'അറബിമലയാളം', 'اَرَبِمَلَيَاضَمْ'],
  ['keralam', 'കേരളം', 'کٚيْڔَضَمْ'],
  ['kerala', 'കേരള', 'کٚيْڔَضَ'],
  ['ente', 'എന്റെ', 'اٚنْڔٚ'],
  ['ninte', 'നിന്റെ', 'نِنْڔٚ'],
  ['avante', 'അവന്റെ', 'اَوَنْڔٚ'],
  ['njangal', 'ഞങ്ങൾ', 'ڿَغْغَضْ'],
  ['ningal', 'നിങ്ങൾ', 'نِغْغَضْ'],
  ['amma', 'അമ്മ', 'اَم\u0651\u064E'],
  ['uppa', 'ഉപ്പ', 'اُپ\u0651\u064E'],
  ['umma', 'ഉമ്മ', 'اُم\u0651\u064E'],
  ['palli', 'പള്ളി', 'پَض\u0651\u0650'],
  ['veedu', 'വീട്', 'وِيْڊْ'],
  ['naadu', 'നാട്', 'نَاڊْ'],
  ['kaadu', 'കാട്', 'کَاڊْ'],
  ['vellam', 'വെള്ളം', 'وٚض\u0651\u064Eمْ'],
  ['mazha', 'മഴ', 'مَژَ'],
  ['kuttikal', 'കുട്ടികൾ', 'کُڊ\u0651\u0650کَضْ'],
  ['koottukaar', 'കൂട്ടുകാർ', 'کُوْڊ\u0651\u064Fکَاڔْ'],
  ['pusthakam', 'പുസ്തകം', 'پُسْتَکَمْ'],
  ['vidyalayam', 'വിദ്യാലയം', 'وِدْيَالَيَمْ'],
  ['aksharam', 'അക്ഷരം', 'اَکْۺَڔَمْ'],
  ['bhasha', 'ഭാഷ', 'بَھاۺَ'],
  ['sukham', 'സുഖം', 'سُکَھمْ'],
  ['sukhamaano', 'സുഖമാണോ', 'سُکَھمَاڹٗوْ'],
  ['nanni', 'നന്ദി', 'نَنْدِ'],
  ['dukkham', 'ദുഃഖം', 'دُهْکَھمْ'],
  ['bhakthi', 'ഭക്തി', 'بَھکْتِ'],
  ['phalam', 'ഫലം', 'پَھلَمْ'],
  ['buddhi', 'ബുദ്ധി', 'بُد\u0651\u0650ھ'],
  ['khadim', 'ഖാദിം', 'خَادِم'],
  ['santhosham', 'സന്തോഷം', 'سَنْتٗوْۺَمْ'],
  ['kudumbam', 'കുടുംബം', 'کُڗُمْبَمْ'],
  ['jeevitham', 'ജീവിതം', 'جِيْوِتَمْ'],
  ['samayam', 'സമയം', 'سَمَيَمْ'],
  ['divasam', 'ദിവസം', 'دِوَسَمْ'],
  ['raathri', 'രാത്രി', 'ڔَاتْڔِ'],
  ['ravile', 'രാവിലെ', 'ڔَاوِلٚ'],
  ['nalla', 'നല്ല', 'نَل\u0651\u064E'],
  ['valiya', 'വലിയ', 'وَلِيَ'],
  ['cheriya', 'ചെറിയ', 'چٚڔِيَ'],
  ['ellavarum', 'എല്ലാവരും', 'اٚل\u0651\u064Eاوَڔُمْ'],
  ['innu', 'ഇന്ന്', 'اِن\u0651\u064F'],
  ['naale', 'നാളെ', 'نَاضٚ'],
  ['innale', 'ഇന്നലെ', 'اِن\u0651\u064Eلٚ'],
  ['evide', 'എവിടെ', 'اٚوِڊٚ'],
  ['enthu', 'എന്ത്', 'اٚنْتُ'],
  ['aaranu', 'ആരാണ്', 'آڔَاڹْ'],
  ['varoo', 'വരൂ', 'وَڔُوْ'],
  ['pokam', 'പോകാം', 'پٗوْکَامْ'],
  ['padikkam', 'പഠിക്കാം', 'پَڊِھک\u0651\u064Eامْ'],
  ['ezhutham', 'എഴുതാം', 'اٚژُتَامْ'],
  ['vayikkam', 'വായിക്കാം', 'وَايِک\u0651\u064Eامْ'],
];

const NEXT_WORD_MAP: Record<string, string[]> = {
  'الس\u0651\u064Eلَامُ': ['alaikum', 'warahmathullahi'],
  عَلَيْكُمْ: ['warahmathullahi', 'sukhamaano', 'ellavarum'],
  'وَرَحْمَةُ اللّٰهِ': ['wabarakathuhu'],
  بِسْمِ: ['allahu', 'inshallah'],
  'اللّٰهُ': ['akbar', 'alhamdulillah', 'inshallah'],
  'اٚنْڔٚ': [
    'veedu',
    'naadu',
    'palli',
    'madrasa',
    'umma',
    'uppa',
    'amma',
    'kudumbam',
    'pusthakam',
  ],
  'نِنْڔٚ': ['veedu', 'naadu', 'pusthakam', 'kudumbam'],
  'اَوَنْڔٚ': ['veedu', 'pusthakam', 'koottukaar'],
  'کٚيْڔَضَمْ': ['malayalam', 'naadu', 'nalla'],
  مَلَيَاضَمْ: ['bhasha', 'padikkam', 'ezhutham', 'vayikkam'],
  اَرَبِمَلَيَاضَمْ: ['bhasha', 'padikkam', 'ezhutham', 'kitab'],
  نَمَسْکَاڔَمْ: ['sukhamaano', 'ellavarum', 'koottukaar'],
  'نَل\u0651\u064E': ['divasam', 'samayam', 'naadu', 'vellam', 'kuttikal'],
  'اِن\u0651\u064F': ['nalla', 'ravile', 'madrasa', 'palli'],
  نَاضٚ: ['ravile', 'madrasa', 'pokam', 'varoo'],
  مَدْرَسَة: ['usthad', 'kuttikal', 'kitab', 'padikkam'],
  'پَض\u0651\u0650': ['dua', 'namaskaram', 'pokam'],
  'اٚل\u0651\u064Eاوَڔُمْ': ['sukhamaano', 'varoo', 'santhosham'],
};

function findByKey(
  manglishKey: string,
  isContinuation = false,
): WordSuggestion | null {
  const found = LEXICON.find(([mg]) => mg === manglishKey);
  if (!found) return null;
  return {
    arabi: found[2],
    manglish: found[0],
    malayalam: found[1],
    isContinuation,
  };
}

export function getSuggestions(params: {
  arabiText: string;
  manglishText: string;
  malayalamText: string;
  activeTab: StudioTab;
  useFa: boolean;
  arabicDigits: boolean;
}): WordSuggestion[] {
  const {
    arabiText,
    manglishText,
    malayalamText,
    activeTab,
    useFa,
    arabicDigits,
  } = params;
  const out: WordSuggestion[] = [];
  const seenArabi = new Set<string>();
  const seenManglish = new Set<string>();

  const addSug = (s: WordSuggestion | null) => {
    if (!s) return;
    if (seenArabi.has(s.arabi) && seenManglish.has(s.manglish)) return;
    seenArabi.add(s.arabi);
    seenManglish.add(s.manglish);
    out.push(s);
  };

  const activeRaw =
    activeTab === 'manglish'
      ? manglishText
      : activeTab === 'malayalam'
        ? malayalamText
        : arabiText;

  if (!activeRaw.trim()) {
    for (const key of [
      'assalamu',
      'bismillah',
      'arabimalayalam',
      'namaskaram',
      'ente',
      'keralam',
    ]) {
      addSug(findByKey(key, true));
    }
    return out;
  }

  // Right after a space or newline: show ONLY genuine contextual continuations
  if (/\s$/.test(activeRaw)) {
    const words = arabiText.trim().split(/\s+/);
    const lastWord = words[words.length - 1] ?? '';
    const directNext = NEXT_WORD_MAP[lastWord];
    const nextKeys =
      directNext ??
      Object.entries(NEXT_WORD_MAP).find(
        ([k]) => stripDiacritics(k) === stripDiacritics(lastWord),
      )?.[1];

    if (nextKeys) {
      for (const key of nextKeys) {
        if (out.length >= 6) break;
        addSug(findByKey(key, true));
      }
    }
    return out;
  }

  // While typing a token: strictly match what the user is typing + live converted word
  if (activeTab === 'manglish') {
    const rawToken = manglishText.split(/\s+/).pop() ?? '';
    const token = rawToken.toLowerCase();
    if (!token) return out;

    // 1. Live transliterated word for exact token if alphabetic
    if (/^[a-zA-Z]+$/.test(rawToken)) {
      const liveMl = manglishToMalayalam(rawToken);
      const liveArabi = malayalamToArabi(liveMl, { useFa, arabicDigits });
      if (liveArabi) {
        addSug({
          arabi: liveArabi,
          manglish: rawToken,
          malayalam: liveMl,
          isContinuation: false,
          isLiveWord: true,
        });
      }
    }

    // 2. Prefix matches
    for (const [mg, ml] of LEXICON) {
      if (mg.startsWith(token)) {
        addSug({
          arabi: malayalamToArabi(ml, { useFa, arabicDigits }),
          manglish: mg,
          malayalam: ml,
          isContinuation: false,
        });
      }
      if (out.length >= 7) break;
    }

    // 3. Substring matches if fewer than 5 results
    if (out.length < 5 && token.length >= 2) {
      for (const [mg, ml] of LEXICON) {
        if (!mg.startsWith(token) && mg.includes(token)) {
          addSug({
            arabi: malayalamToArabi(ml, { useFa, arabicDigits }),
            manglish: mg,
            malayalam: ml,
            isContinuation: false,
          });
        }
        if (out.length >= 7) break;
      }
    }
    return out;
  }

  if (activeTab === 'malayalam') {
    const token = malayalamText.split(/\s+/).pop() ?? '';
    if (!token) return out;

    const liveArabi = malayalamToArabi(token, { useFa, arabicDigits });
    if (liveArabi) {
      addSug({
        arabi: liveArabi,
        manglish: token,
        malayalam: token,
        isContinuation: false,
        isLiveWord: true,
      });
    }

    for (const [mg, ml] of LEXICON) {
      if (ml.startsWith(token)) {
        addSug({
          arabi: malayalamToArabi(ml, { useFa, arabicDigits }),
          manglish: mg,
          malayalam: ml,
          isContinuation: false,
        });
      }
      if (out.length >= 7) break;
    }

    if (out.length < 5 && token.length >= 2) {
      for (const [mg, ml] of LEXICON) {
        if (!ml.startsWith(token) && ml.includes(token)) {
          addSug({
            arabi: malayalamToArabi(ml, { useFa, arabicDigits }),
            manglish: mg,
            malayalam: ml,
            isContinuation: false,
          });
        }
        if (out.length >= 7) break;
      }
    }
    return out;
  }

  // Keyboard or Draw mode: strict Arabi-Malayalam prefix & substring matches only
  const token = arabiText.split(/\s+/).pop() ?? '';
  const strippedToken = stripDiacritics(token);
  if (!strippedToken) return out;

  for (const [mg, ml, ar] of LEXICON) {
    if (
      ar.startsWith(token) ||
      stripDiacritics(ar).startsWith(strippedToken)
    ) {
      addSug({
        arabi: ar,
        manglish: mg,
        malayalam: ml,
        isContinuation: false,
      });
    }
    if (out.length >= 7) break;
  }

  if (out.length < 5 && strippedToken.length >= 2) {
    for (const [mg, ml, ar] of LEXICON) {
      if (
        !stripDiacritics(ar).startsWith(strippedToken) &&
        stripDiacritics(ar).includes(strippedToken)
      ) {
        addSug({
          arabi: ar,
          manglish: mg,
          malayalam: ml,
          isContinuation: false,
        });
      }
      if (out.length >= 7) break;
    }
  }

  return out;
}
