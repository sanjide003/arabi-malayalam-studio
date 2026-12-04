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

export const DIACRITIC_SET = new Set([
  FATHA,
  KASRA,
  DAMMA,
  SHORT_E,
  SHORT_O,
  SUKUN,
  SHADDA,
  '\u064B',
  '\u064C',
  '\u064D',
  '\u0670',
]);

const VOWEL_MARK_SET = new Set([FATHA, KASRA, DAMMA, SHORT_E, SHORT_O, SUKUN]);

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

export function malayalamToArabi(
  rawInput: string,
  options: ArabiConversionOptions = {},
): string {
  if (!rawInput) return '';
  const { useFa = false, arabicDigits = true } = options;
  const consMap = getConsonantMap(useFa);

  const text = rawInput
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
      // Handle samvruthokaram (ു് = \u0D41\u0D4D) without leaking raw virama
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

    // Geminated consonants (including aspirated second element e.g. ദ + ് + ധ -> دِّھ)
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

    // Prevent stray virama characters from leaking into Arabic output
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

  if (DIACRITIC_SET.has(insert) && before.endsWith(ASP)) {
    let baseIdx = before.length - 2;
    while (baseIdx >= 0 && DIACRITIC_SET.has(before[baseIdx])) {
      baseIdx--;
    }

    if (baseIdx >= 0 && ASPIRATED_BASES.has(before[baseIdx])) {
      const existingMarks = before.slice(baseIdx + 1, before.length - 1);
      let newBefore: string;

      if (insert === SHADDA) {
        if (existingMarks.includes(SHADDA)) {
          return { text: current, caret: safeStart };
        }
        newBefore = before.slice(0, baseIdx + 1) + SHADDA + existingMarks + ASP;
      } else if (VOWEL_MARK_SET.has(insert)) {
        const preservedNonVowel = [...existingMarks]
          .filter((ch) => !VOWEL_MARK_SET.has(ch))
          .join('');
        newBefore =
          before.slice(0, baseIdx + 1) + preservedNonVowel + insert + ASP;
      } else {
        newBefore = before.slice(0, before.length - 1) + insert + ASP;
      }

      return { text: newBefore + after, caret: newBefore.length };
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
