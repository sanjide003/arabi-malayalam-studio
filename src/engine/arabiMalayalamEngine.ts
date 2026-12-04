export interface ArabiConversionOptions {
  useFa?: boolean;
  arabicDigits?: boolean;
}

interface VowelParts {
  diacritic: string;
  extension: string;
}

interface ConsonantSpec {
  base: string;
  aspirated: boolean;
}

export const FATHA = '\u064E';
export const KASRA = '\u0650';
export const DAMMA = '\u064F';
export const SHORT_E = '\u065A';
export const SHORT_O = '\u0657';
export const SUKUN = '\u0652';
export const SHADDA = '\u0651';
export const ASP = '\u06BE';

export const ASPIRATED_BASES = new Set([
  '\u06A9',
  '\u06AF',
  '\u0686',
  '\u062C',
  '\u068A',
  '\u0697',
  '\u062A',
  '\u062F',
  '\u067E',
  '\u0628',
]);

const REPLACEABLE_HARAKAT_SET = new Set([
  FATHA,
  KASRA,
  DAMMA,
  SHORT_E,
  SHORT_O,
  SUKUN,
  '\u064B', // Tanween Fath
  '\u064C', // Tanween Damm
  '\u064D', // Tanween Kasr
  '\u0670', // Superscript Alif
  '\u0653', // Maddah
]);

export const DIACRITIC_SET = new Set([
  ...REPLACEABLE_HARAKAT_SET,
  SHADDA,
]);

// Authentic Classical Arabic orthography for Arabic greetings, Islamic terms, and personal names
export const TRUE_ARABIC_ML_WORDS: Record<string, string> = {
  // Greetings & Islamic phrases
  അസ്സലാമു: 'الس\u0651\u064Eلَامُ',
  അസ്സലാം: 'الس\u0651\u064Eلَام',
  സലാം: 'سَلَام',
  അലൈക്കും: 'عَلَيْكُمْ',
  അലൈകും: 'عَلَيْكُمْ',
  വറഹ്മത്തുല്ലാഹി: 'وَرَحْمَةُ اللّٰهِ',
  വറഹ്മത്തുല്ല: 'وَرَحْمَةُ اللّٰهِ',
  വബറകാതുഹു: 'وَبَرَكَاتُهُ',
  വബറകാത്തുഹു: 'وَبَرَكَاتُهُ',
  ബിസ്മില്ലാഹ്: 'بِسْمِ اللّٰهِ',
  ബിസ്മില്ല: 'بِسْمِ اللّٰهِ',
  ബിസ്മി: 'بِسْمِ',
  അൽഹംദുലില്ലാഹ്: 'الْحَمْدُ لِلّٰهِ',
  അൽഹംദുലില്ല: 'الْحَمْدُ لِلّٰهِ',
  വൽഹംദുലില്ലാഹ്: 'وَالْحَمْدُ لِلّٰهِ',
  ലില്ലാഹി: 'لِلّٰهِ',
  അല്ലാഹു: 'اللّٰهُ',
  അല്ലാഹ്: 'اللّٰه',
  അള്ളാഹ്: 'اللّٰه',
  അള്ളാ: 'اللّٰه',
  അക്ബർ: 'أَكْبَر',
  ഇൻഷാഅല്ലാഹ്: 'إِنْ شَاءَ اللّٰهُ',
  ഇൻഷാ: 'إِنْ شَاءَ',
  മാഷാഅല്ലാഹ്: 'مَا شَاءَ اللّٰهُ',
  മാഷാ: 'مَا شَاءَ',
  സുബ്ഹാനല്ലാഹ്: 'سُبْحَانَ اللّٰهِ',
  അസ്തഗ്ഫിറുല്ലാഹ്: 'أَسْتَغْفِرُ اللّٰهَ',
  ജസാക്കല്ലാഹ്: 'جَزَاكَ اللّٰهُ',
  ജസാകല്ലാഹ്: 'جَزَاكَ اللّٰهُ',
  ഖൈറൻ: 'خَيْرًا',
  ഖൈർ: 'خَيْر',
  ആമീൻ: 'آمِين',
  ശുക്രൻ: 'شُكْرًا',
  മർഹബൻ: 'مَرْحَبًا',
  മർഹബ: 'مَرْحَبًا',
  അഹ്ലൻ: 'أَهْلًا',
  റസൂൽ: 'رَسُول',
  നബി: 'نَبِيّ',
  ദുആ: 'دُعَاء',
  ഖുർആൻ: 'الْقُرْآن',
  ഖുറാൻ: 'الْقُرْآن',
  ഇസ്ലാം: 'الإِسْلَام',
  ഈമാൻ: 'إِيمَان',
  മസ്ജിദ്: 'مَسْجِد',
  മക്ക: 'مَك\u0651\u064Eة',
  മദീന: 'الْمَدِينَة',
  റമദാൻ: 'رَمَضَان',
  റംസാൻ: 'رَمَضَان',
  ഈദ്: 'عِيد',
  മുബാറക്: 'مُبَارَك',
  സകാത്ത്: 'زَكَاة',
  സക്കാത്ത്: 'زَكَاة',
  സ്വലാത്ത്: 'صَلَاة',
  സലാത്ത്: 'صَلَاة',
  ഹജ്ജ്: 'حَج\u0651',
  ഉംറ: 'عُمْرَة',
  ഹദീസ്: 'حَدِيث',
  സുന്നത്ത്: 'سُن\u0651\u064Eة',
  ഹലാൽ: 'حَلَال',
  ഹറാം: 'حَرَام',
  തഖ്വ: 'تَقْوَى',
  ഇഹ്സാൻ: 'إِحْسَان',
  റഹ്മത്ത്: 'رَحْمَة',
  ബറക്കത്ത്: 'بَرَكَة',
  ബറകത്ത്: 'بَرَكَة',
  ഹിദായത്ത്: 'هِدَايَة',
  മഗ്ഫിറത്ത്: 'مَغْفِرَة',
  ജന്നത്ത്: 'جَن\u0651\u064Eة',
  കിതാബ്: 'كِتَاب',
  ഉസ്താദ്: 'أُسْتَاذ',
  മദ്രസ: 'مَدْرَسَة',
  ഖാദിം: 'خَادِم',
  ഇൽമ്: 'عِلْم',
  ഹഖ്: 'حَق\u0651',
  ഹഖ്ഖ്: 'حَق\u0651',
  ശുക്ർ: 'شُكْر',
  സ്വബ്ർ: 'صَبْر',
  തൗഫീഖ്: 'تَوْفِيق',

  // Common Arabic & Muslim Personal Names
  മുഹമ്മദ്: 'مُحَم\u0651\u064Eد',
  അഹ്മദ്: 'أَحْمَد',
  അഹമ്മദ്: 'أَحْمَد',
  അബ്ദുല്ല: 'عَبْدُ اللّٰه',
  അബ്ദുള്ള: 'عَبْدُ اللّٰه',
  അബ്ദുൽ: 'عَبْدُ',
  അബ്ദുറഹ്മാൻ: 'عَبْدُ الر\u0651\u064Eحْمٰن',
  റഹ്മാൻ: 'رَحْمٰن',
  റഹീം: 'رَحِيم',
  കരീം: 'كَرِيم',
  ഹകീം: 'حَكِيم',
  റസാഖ്: 'رَز\u0651\u064Eاق',
  ഇബ്രാഹീം: 'إِبْرَاهِيم',
  ഇസ്മായീൽ: 'إِسْمَاعِيل',
  ഇസ്മായിൽ: 'إِسْمَاعِيل',
  ഇസ്ഹാഖ്: 'إِسْحَاق',
  യാഖൂബ്: 'يَعْقُوب',
  യഅ്ഖൂബ്: 'يَعْقُوب',
  യൂസുഫ്: 'يُوسُف',
  മൂസ: 'مُوسَى',
  മൂസാ: 'مُوسَى',
  ഈസ: 'عِيسَى',
  ഈസാ: 'عِيسَى',
  ദാവൂദ്: 'دَاوُود',
  സുലൈമാൻ: 'سُلَيْمَان',
  നൂഹ്: 'نُوح',
  ആദം: 'آدَم',
  അലി: 'عَلِي\u0651',
  ഉമർ: 'عُمَر',
  ഉസ്മാൻ: 'عُثْمَان',
  അബൂബക്കർ: 'أَبُو بَكْر',
  ഹസൻ: 'حَسَن',
  ഹുസൈൻ: 'حُسَيْن',
  ബിലാൽ: 'بِلَال',
  സൽമാൻ: 'سَلْمَان',
  സൈദ്: 'زَيْد',
  ഹംസ: 'حَمْزَة',
  ഖാലിദ്: 'خَالِد',
  ത്വാരിഖ്: 'طَارِق',
  താരിഖ്: 'طَارِق',
  അമീർ: 'أَمِير',
  അൻവർ: 'أَنْوَر',
  അർഷദ്: 'أَرْشَد',
  അഷ്റഫ്: 'أَشْرَف',
  അസീസ്: 'عَزِيز',
  ഫഹദ്: 'فَهْد',
  ഫൈസൽ: 'فَيْصَل',
  ഫാറൂഖ്: 'فَارُوق',
  ഇമ്രാൻ: 'عِمْرَان',
  ഇർഫാൻ: 'عِرْفَان',
  ജമാൽ: 'جَمَال',
  ജുനൈദ്: 'جُنَيْد',
  മൻസൂർ: 'مَنْصُور',
  നാസിർ: 'نَاصِر',
  നാസർ: 'نَاصِر',
  നൗഷാദ്: 'نَوْشَاد',
  റാഷിദ്: 'رَاشِد',
  സഈദ്: 'سَعِيد',
  സയീദ്: 'سَعِيد',
  ഷാഫി: 'شَافِعِي',
  സിദ്ദീഖ്: 'صِد\u0651\u0650يق',
  യാസിർ: 'يَاسِر',
  യാസീൻ: 'يَاسِين',
  സുബൈർ: 'زُبَيْر',
  സക്കരിയ: 'زَكَرِي\u0651\u064Eا',
  ഫാത്തിമ: 'فَاطِمَة',
  ഫാതിമ: 'فَاطِمَة',
  ആയിഷ: 'عَائِشَة',
  ഖദീജ: 'خَدِيجَة',
  മറിയം: 'مَرْيَم',
  സൈനബ്: 'زَيْنَب',
  ആമിന: 'آمِنَة',
  ഹലീമ: 'حَلِيمَة',
  ഹഫ്സ: 'حَفْصَة',
  അസ്മ: 'أَسْمَاء',
  റുഖിയ: 'رُقَي\u0651\u064Eة',
  റുകിയ: 'رُقَي\u0651\u064Eة',
  സഫിയ: 'صَفِي\u0651\u064Eة',
  സുമയ്യ: 'سُمَي\u0651\u064Eة',
  ഹവ്വ: 'حَو\u0651\u064Eاء',
  സൽമ: 'سَلْمَى',
  നൂർ: 'نُور',
  സാറ: 'سَارَة',
};

const INDEP_VOWELS: Record<string, string> = {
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

const DEP_VOWELS: Record<string, VowelParts> = {
  '\u0D3E': { diacritic: FATHA, extension: '\u0627' },
  '\u0D3F': { diacritic: KASRA, extension: '' },
  '\u0D40': { diacritic: KASRA, extension: '\u064A\u0652' },
  '\u0D41': { diacritic: DAMMA, extension: '' },
  '\u0D42': { diacritic: DAMMA, extension: '\u0648\u0652' },
  '\u0D43': { diacritic: SUKUN, extension: '\u0694\u0652' },
  '\u0D44': { diacritic: SUKUN, extension: '\u0694\u0652' },
  '\u0D46': { diacritic: SHORT_E, extension: '' },
  '\u0D47': { diacritic: SHORT_E, extension: '\u064A\u0652' },
  '\u0D48': { diacritic: FATHA, extension: '\u064A\u0652' },
  '\u0D4A': { diacritic: SHORT_O, extension: '' },
  '\u0D4B': { diacritic: SHORT_O, extension: '\u0648\u0652' },
  '\u0D57': { diacritic: FATHA, extension: '\u0648\u0652' },
  '\u0D4C': { diacritic: FATHA, extension: '\u0648\u0652' },
};

const INHERENT_A: VowelParts = { diacritic: FATHA, extension: '' };
const VIRAMA_VOWEL: VowelParts = { diacritic: SUKUN, extension: '' };

const CHILLUS: Record<string, string> = {
  '\u0D7A': '\u06B9\u0652',
  '\u0D7B': '\u0646\u0652',
  '\u0D7C': '\u0694\u0652',
  '\u0D7D': '\u0644\u0652',
  '\u0D7E': '\u0636\u0652',
  '\u0D7F': '\u06A9\u0652',
};

const ARABIC_DIGITS = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

function getConsonantMap(useFa: boolean): Record<string, ConsonantSpec> {
  return {
    '\u0D15': { base: '\u06A9', aspirated: false },
    '\u0D16': { base: '\u06A9', aspirated: true },
    '\u0D17': { base: '\u06AF', aspirated: false },
    '\u0D18': { base: '\u06AF', aspirated: true },
    '\u0D19': { base: '\u063A', aspirated: false },
    '\u0D1A': { base: '\u0686', aspirated: false },
    '\u0D1B': { base: '\u0686', aspirated: true },
    '\u0D1C': { base: '\u062C', aspirated: false },
    '\u0D1D': { base: '\u062C', aspirated: true },
    '\u0D1E': { base: '\u06BF', aspirated: false },
    '\u0D1F': { base: '\u068A', aspirated: false },
    '\u0D20': { base: '\u068A', aspirated: true },
    '\u0D21': { base: '\u0697', aspirated: false },
    '\u0D22': { base: '\u0697', aspirated: true },
    '\u0D23': { base: '\u06B9', aspirated: false },
    '\u0D24': { base: '\u062A', aspirated: false },
    '\u0D25': { base: '\u062A', aspirated: true },
    '\u0D26': { base: '\u062F', aspirated: false },
    '\u0D27': { base: '\u062F', aspirated: true },
    '\u0D28': { base: '\u0646', aspirated: false },
    '\u0D2A': { base: '\u067E', aspirated: false },
    '\u0D2B': useFa
      ? { base: '\u0641', aspirated: false }
      : { base: '\u067E', aspirated: true },
    '\u0D2C': { base: '\u0628', aspirated: false },
    '\u0D2D': { base: '\u0628', aspirated: true },
    '\u0D2E': { base: '\u0645', aspirated: false },
    '\u0D2F': { base: '\u064A', aspirated: false },
    '\u0D30': { base: '\u0694', aspirated: false },
    '\u0D32': { base: '\u0644', aspirated: false },
    '\u0D35': { base: '\u0648', aspirated: false },
    '\u0D36': { base: '\u0634', aspirated: false },
    '\u0D37': { base: '\u06FA', aspirated: false },
    '\u0D38': { base: '\u0633', aspirated: false },
    '\u0D39': { base: '\u0647', aspirated: false },
    '\u0D33': { base: '\u0636', aspirated: false },
    '\u0D34': { base: '\u0698', aspirated: false },
    '\u0D31': { base: '\u0631', aspirated: false },
  };
}

function emitConsonant(
  base: string,
  aspirated: boolean,
  hasShadda: boolean,
  vowel: VowelParts,
): string {
  return (
    base +
    (hasShadda ? SHADDA : '') +
    vowel.diacritic +
    (aspirated ? ASP : '') +
    vowel.extension
  );
}

function convertMalayalamSegmentToArabi(
  rawSegment: string,
  useFa: boolean,
  arabicDigits: boolean,
): string {
  const consMap = getConsonantMap(useFa);
  const text = rawSegment
    .replace(/\u0D23\u0D4D\u200D/g, '\u0D7A')
    .replace(/\u0D28\u0D4D\u200D/g, '\u0D7B')
    .replace(/\u0D30\u0D4D\u200D/g, '\u0D7C')
    .replace(/\u0D32\u0D4D\u200D/g, '\u0D7D')
    .replace(/\u0D33\u0D4D\u200D/g, '\u0D7E')
    .replace(/\u0D15\u0D4D\u200D/g, '\u0D7F')
    .replace(/[\u200C\u200D]/g, '')
    .replace(/\u0D46\u0D3E/g, '\u0D4A')
    .replace(/\u0D47\u0D3E/g, '\u0D4B')
    .replace(/\u0D46\u0D57/g, '\u0D4C');

  let out = '';
  let i = 0;
  const n = text.length;

  function consumeVowelAfter(idx: number): [VowelParts, number] {
    if (idx < n) {
      const next = text[idx];
      if (next === '\u0D4D') {
        return [VIRAMA_VOWEL, idx + 1];
      }
      if (next === '\u0D41' && idx + 1 < n && text[idx + 1] === '\u0D4D') {
        return [{ diacritic: DAMMA, extension: '' }, idx + 2];
      }
      const dep = DEP_VOWELS[next];
      if (dep) {
        return [dep, idx + 1];
      }
    }
    return [INHERENT_A, idx];
  }

  while (i < n) {
    const ch = text[i];

    // റ്റ (റ + ് + റ)
    if (
      ch === '\u0D31' &&
      i + 2 < n &&
      text[i + 1] === '\u0D4D' &&
      text[i + 2] === '\u0D31'
    ) {
      const [v, nextIdx] = consumeVowelAfter(i + 3);
      out += emitConsonant('\u0694', false, true, v);
      i = nextIdx;
      continue;
    }

    // ന്റ (ന/ൻ + ് + റ)
    if (
      (ch === '\u0D28' || ch === '\u0D7B') &&
      i + 2 < n &&
      text[i + 1] === '\u0D4D' &&
      text[i + 2] === '\u0D31'
    ) {
      const [v, nextIdx] = consumeVowelAfter(i + 3);
      out += '\u0646\u0652' + emitConsonant('\u0694', false, false, v);
      i = nextIdx;
      continue;
    }

    // ക്ഷ (ക + ് + ഷ)
    if (
      ch === '\u0D15' &&
      i + 2 < n &&
      text[i + 1] === '\u0D4D' &&
      text[i + 2] === '\u0D37'
    ) {
      const [v, nextIdx] = consumeVowelAfter(i + 3);
      out += '\u06A9\u0652' + emitConsonant('\u06FA', false, false, v);
      i = nextIdx;
      continue;
    }

    // Geminated consonants
    const c1 = consMap[ch];
    if (c1 && !c1.aspirated && i + 2 < n && text[i + 1] === '\u0D4D') {
      const c2 = consMap[text[i + 2]];
      if (c2 && c1.base === c2.base) {
        const [v, nextIdx] = consumeVowelAfter(i + 3);
        out += emitConsonant(c2.base, c2.aspirated, true, v);
        i = nextIdx;
        continue;
      }
    }

    if (c1) {
      const [v, nextIdx] = consumeVowelAfter(i + 1);
      out += emitConsonant(c1.base, c1.aspirated, false, v);
      i = nextIdx;
      continue;
    }

    if (INDEP_VOWELS[ch]) {
      out += INDEP_VOWELS[ch];
      i++;
      continue;
    }

    if (CHILLUS[ch]) {
      out += CHILLUS[ch];
      i++;
      continue;
    }

    if (ch === '\u0D02') {
      out += '\u0645\u0652';
      i++;
      continue;
    }

    if (ch === '\u0D03') {
      out += '\u0647\u0652';
      i++;
      continue;
    }

    if (ch === '\u0D4D') {
      if (!out.endsWith(SUKUN)) {
        out += SUKUN;
      }
      i++;
      continue;
    }

    if (arabicDigits) {
      const code = ch.charCodeAt(0);
      if (code >= 48 && code <= 57) {
        out += ARABIC_DIGITS[code - 48];
        i++;
        continue;
      }
      if (code >= 0x0d66 && code <= 0x0d6f) {
        out += ARABIC_DIGITS[code - 0x0d66];
        i++;
        continue;
      }
    }

    if (ch === ',') {
      out += '،';
      i++;
      continue;
    }
    if (ch === '?') {
      out += '؟';
      i++;
      continue;
    }
    if (ch === ';') {
      out += '؛';
      i++;
      continue;
    }

    out += ch;
    i++;
  }

  return out;
}

export function malayalamToArabi(
  rawInput: string,
  options: ArabiConversionOptions = {},
): string {
  if (!rawInput) return '';
  const { useFa = false, arabicDigits = true } = options;

  // Match Malayalam words (without ZWJ/ZWNJ splitting) vs non-Malayalam spans
  const parts = rawInput.split(/([\u0D00-\u0D7F\u200C\u200D]+)/g);
  return parts
    .map((part) => {
      if (!part) return '';
      if (/^[\u0D00-\u0D7F\u200C\u200D]+$/.test(part)) {
        const cleanWord = part.replace(/[\u200C\u200D]/g, '');
        const trueArabic = TRUE_ARABIC_ML_WORDS[cleanWord];
        if (trueArabic) {
          return trueArabic;
        }
      }
      return convertMalayalamSegmentToArabi(part, useFa, arabicDigits);
    })
    .join('');
}

export function smartInsert(
  current: string,
  start: number,
  end: number,
  insert: string,
): { text: string; caret: number } {
  const safeStart =
    start < 0 ? current.length : Math.min(Math.max(start, 0), current.length);
  const safeEnd =
    end < 0 ? current.length : Math.min(Math.max(end, safeStart), current.length);
  const before = current.slice(0, safeStart);
  const after = current.slice(safeEnd);

  // Strip any leading replaceable harakat in `after` when inserting a harakat mid-cluster
  let afterIdx = 0;
  let afterHasShadda = false;
  if (DIACRITIC_SET.has(insert)) {
    while (afterIdx < after.length && DIACRITIC_SET.has(after[afterIdx])) {
      if (after[afterIdx] === SHADDA) afterHasShadda = true;
      afterIdx++;
    }
  }
  const restAfter = after.slice(afterIdx);

  // Case 1: Aspirated consonant cluster ending with ASP (\u06BE)
  if (DIACRITIC_SET.has(insert) && before.endsWith(ASP)) {
    let baseIdx = before.length - 2;
    while (baseIdx >= 0 && DIACRITIC_SET.has(before[baseIdx])) {
      baseIdx--;
    }

    if (baseIdx >= 0 && ASPIRATED_BASES.has(before[baseIdx])) {
      const existingMarks = before.slice(baseIdx + 1, before.length - 1);
      const hasShadda = existingMarks.includes(SHADDA) || afterHasShadda;
      let newBefore: string;

      if (insert === SHADDA) {
        if (existingMarks.includes(SHADDA)) {
          return { text: current, caret: safeStart };
        }
        newBefore = before.slice(0, baseIdx + 1) + SHADDA + existingMarks + ASP;
      } else if (REPLACEABLE_HARAKAT_SET.has(insert)) {
        newBefore =
          before.slice(0, baseIdx + 1) +
          (hasShadda ? SHADDA : '') +
          insert +
          ASP;
      } else {
        newBefore = before.slice(0, before.length - 1) + insert + ASP;
      }

      return { text: newBefore + restAfter, caret: newBefore.length };
    }
  }

  // Case 2: Any base consonant cluster — enforce single harakat (replace previous harakat)
  if (DIACRITIC_SET.has(insert)) {
    let baseIdx = before.length - 1;
    while (baseIdx >= 0 && DIACRITIC_SET.has(before[baseIdx])) {
      baseIdx--;
    }

    if (baseIdx >= 0 && !/\s/.test(before[baseIdx])) {
      const existingMarks = before.slice(baseIdx + 1);
      const hasShadda = existingMarks.includes(SHADDA) || afterHasShadda;

      if (insert === SHADDA) {
        if (hasShadda) {
          return { text: current, caret: safeStart };
        }
        const existingHarakat = [...existingMarks]
          .filter((ch) => REPLACEABLE_HARAKAT_SET.has(ch))
          .join('');
        const newBefore =
          before.slice(0, baseIdx + 1) + SHADDA + existingHarakat;
        return { text: newBefore + restAfter, caret: newBefore.length };
      }

      if (REPLACEABLE_HARAKAT_SET.has(insert)) {
        const newBefore =
          before.slice(0, baseIdx + 1) + (hasShadda ? SHADDA : '') + insert;
        return { text: newBefore + restAfter, caret: newBefore.length };
      }
    }
  }

  const text = before + insert + after;
  return { text, caret: safeStart + insert.length };
}

export function smartBackspace(
  current: string,
  start: number,
  end: number,
): { text: string; caret: number } {
  if (!current) return { text: '', caret: 0 };
  const safeStart =
    start < 0 ? current.length : Math.min(Math.max(start, 0), current.length);
  const safeEnd =
    end < 0 ? current.length : Math.min(Math.max(end, safeStart), current.length);

  if (safeStart !== safeEnd) {
    return {
      text: current.slice(0, safeStart) + current.slice(safeEnd),
      caret: safeStart,
    };
  }

  if (safeStart > 0) {
    return {
      text: current.slice(0, safeStart - 1) + current.slice(safeStart),
      caret: safeStart - 1,
    };
  }

  return { text: current, caret: 0 };
}

export function stripDiacritics(input: string): string {
  return input.replace(/[\u064B-\u065F\u0670]/g, '');
}
