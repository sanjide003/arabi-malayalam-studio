import { useState } from 'react';
import { CornerDownLeft, Delete } from 'lucide-react';
import {
  DAMMA,
  FATHA,
  KASRA,
  SHADDA,
  SHORT_E,
  SHORT_O,
  SUKUN,
} from '../engine/arabiMalayalamEngine';

interface KeyItem {
  char: string;
  label: string;
  hint: string;
  tone?: 'vowel' | 'number' | 'letter' | 'symbol';
}

type KeyboardLayer = 'letters' | 'symbols';

interface ArabiKeyboardProps {
  arabicDigits: boolean;
  onInsert: (char: string) => void;
  onBackspace: () => void;
}

const ARABIC_NUMBER_ROW: KeyItem[] = [
  { char: '١', label: '١', hint: '1', tone: 'number' },
  { char: '٢', label: '٢', hint: '2', tone: 'number' },
  { char: '٣', label: '٣', hint: '3', tone: 'number' },
  { char: '٤', label: '٤', hint: '4', tone: 'number' },
  { char: '٥', label: '٥', hint: '5', tone: 'number' },
  { char: '٦', label: '٦', hint: '6', tone: 'number' },
  { char: '٧', label: '٧', hint: '7', tone: 'number' },
  { char: '٨', label: '٨', hint: '8', tone: 'number' },
  { char: '٩', label: '٩', hint: '9', tone: 'number' },
  { char: '٠', label: '٠', hint: '0', tone: 'number' },
];

const ENGLISH_NUMBER_ROW: KeyItem[] = [
  { char: '1', label: '1', hint: '١', tone: 'number' },
  { char: '2', label: '2', hint: '٢', tone: 'number' },
  { char: '3', label: '3', hint: '٣', tone: 'number' },
  { char: '4', label: '4', hint: '٤', tone: 'number' },
  { char: '5', label: '5', hint: '٥', tone: 'number' },
  { char: '6', label: '6', hint: '٦', tone: 'number' },
  { char: '7', label: '7', hint: '٧', tone: 'number' },
  { char: '8', label: '8', hint: '٨', tone: 'number' },
  { char: '9', label: '9', hint: '٩', tone: 'number' },
  { char: '0', label: '0', hint: '٠', tone: 'number' },
];

// Strictly 10 keys per row — all vowels, diacritics, tanween, hamza, Arabi-Malayalam consonants, and classical Arabic letters
// Numbers appear only when tapping ?123.
const FULL_LETTER_ROWS: KeyItem[][] = [
  // Row 1: Core Vowels & Diacritics (10)
  [
    { char: FATHA, label: 'ـَ', hint: 'അ', tone: 'vowel' },
    { char: KASRA, label: 'ـِ', hint: 'ഇ', tone: 'vowel' },
    { char: DAMMA, label: 'ـُ', hint: 'ഉ', tone: 'vowel' },
    { char: SHORT_E, label: 'ـٚ', hint: 'എ', tone: 'vowel' },
    { char: SHORT_O, label: 'ـٗ', hint: 'ഒ', tone: 'vowel' },
    { char: SUKUN, label: 'ـْ', hint: '്', tone: 'vowel' },
    { char: SHADDA, label: 'ـّ', hint: 'ഇരട്ട', tone: 'vowel' },
    { char: '\u0627', label: 'ا', hint: 'ആ', tone: 'vowel' },
    { char: '\u0622', label: 'آ', hint: 'ആാ', tone: 'vowel' },
    { char: '\u0621', label: 'ء', hint: 'അ്', tone: 'vowel' },
  ],
  // Row 2: Tanween, Alif/Hamza & Maddah Forms (10)
  [
    { char: '\u064B', label: 'ـً', hint: 'അൻ', tone: 'vowel' },
    { char: '\u064D', label: 'ـٍ', hint: 'ഇൻ', tone: 'vowel' },
    { char: '\u064C', label: 'ـٌ', hint: 'ഉൻ', tone: 'vowel' },
    { char: '\u0670', label: 'ـٰ', hint: 'ആ', tone: 'vowel' },
    { char: '\u0653', label: 'ـٓ', hint: 'മദ്ദ്', tone: 'vowel' },
    { char: 'أ', label: 'أ', hint: 'അ', tone: 'vowel' },
    { char: 'إ', label: 'إ', hint: 'ഇ', tone: 'vowel' },
    { char: 'ؤ', label: 'ؤ', hint: 'ഉ', tone: 'vowel' },
    { char: 'ئ', label: 'ئ', hint: 'ഇ', tone: 'vowel' },
    { char: 'ى', label: 'ى', hint: 'ആ', tone: 'vowel' },
  ],
  // Row 3: Velars & Palatals (10)
  [
    { char: 'ک', label: 'ک', hint: 'ക', tone: 'letter' },
    { char: 'کھ', label: 'کھ', hint: 'ഖ', tone: 'letter' },
    { char: 'گ', label: 'گ', hint: 'ഗ', tone: 'letter' },
    { char: 'گھ', label: 'گھ', hint: 'ഘ', tone: 'letter' },
    { char: 'غ', label: 'غ', hint: 'ങ', tone: 'letter' },
    { char: 'چ', label: 'چ', hint: 'ച', tone: 'letter' },
    { char: 'چھ', label: 'چھ', hint: 'ഛ', tone: 'letter' },
    { char: 'ج', label: 'ج', hint: 'ജ', tone: 'letter' },
    { char: 'جھ', label: 'جھ', hint: 'ഝ', tone: 'letter' },
    { char: 'ڿ', label: 'ڿ', hint: 'ഞ', tone: 'letter' },
  ],
  // Row 4: Retroflex & Dentals (10)
  [
    { char: 'ڊ', label: 'ڊ', hint: 'ട', tone: 'letter' },
    { char: 'ڊھ', label: 'ڊھ', hint: 'ഠ', tone: 'letter' },
    { char: 'ڗ', label: 'ڗ', hint: 'ഡ', tone: 'letter' },
    { char: 'ڗھ', label: 'ڗھ', hint: 'ഢ', tone: 'letter' },
    { char: 'ڹ', label: 'ڹ', hint: 'ണ', tone: 'letter' },
    { char: 'ت', label: 'ت', hint: 'ത', tone: 'letter' },
    { char: 'تھ', label: 'تھ', hint: 'ഥ', tone: 'letter' },
    { char: 'د', label: 'د', hint: 'ദ', tone: 'letter' },
    { char: 'دھ', label: 'دھ', hint: 'ധ', tone: 'letter' },
    { char: 'ن', label: 'ن', hint: 'ന', tone: 'letter' },
  ],
  // Row 5: Labials, Liquids & Ha (10)
  [
    { char: 'پ', label: 'پ', hint: 'പ', tone: 'letter' },
    { char: 'پھ', label: 'پھ', hint: 'ഫ', tone: 'letter' },
    { char: 'ب', label: 'ب', hint: 'ബ', tone: 'letter' },
    { char: 'بھ', label: 'بھ', hint: 'ഭ', tone: 'letter' },
    { char: 'م', label: 'م', hint: 'മ', tone: 'letter' },
    { char: 'ي', label: 'ي', hint: 'യ', tone: 'letter' },
    { char: 'ڔ', label: 'ڔ', hint: 'ര', tone: 'letter' },
    { char: 'ل', label: 'ل', hint: 'ല', tone: 'letter' },
    { char: 'و', label: 'و', hint: 'വ', tone: 'letter' },
    { char: 'ه', label: 'ه', hint: 'ഹ', tone: 'letter' },
  ],
  // Row 6: Sibilants, Ra & Core Arabic Letters (10)
  [
    { char: 'ش', label: 'ش', hint: 'ശ', tone: 'letter' },
    { char: 'ۺ', label: 'ۺ', hint: 'ഷ', tone: 'letter' },
    { char: 'س', label: 'س', hint: 'സ', tone: 'letter' },
    { char: 'ض', label: 'ض', hint: 'ള', tone: 'letter' },
    { char: 'ژ', label: 'ژ', hint: 'ഴ', tone: 'letter' },
    { char: 'ر', label: 'ر', hint: 'റ', tone: 'letter' },
    { char: 'ع', label: 'ع', hint: 'ഐൻ', tone: 'letter' },
    { char: 'ف', label: 'ف', hint: 'ഫ', tone: 'letter' },
    { char: 'ق', label: 'ق', hint: 'ഖ്', tone: 'letter' },
    { char: 'ث', label: 'ث', hint: 'ഥ്', tone: 'letter' },
  ],
  // Row 7: Classical Arabic Letters (10)
  [
    { char: 'ح', label: 'ح', hint: 'ഹ്', tone: 'letter' },
    { char: 'خ', label: 'خ', hint: 'ഖ്', tone: 'letter' },
    { char: 'ذ', label: 'ذ', hint: 'ദ്', tone: 'letter' },
    { char: 'ز', label: 'ز', hint: 'സ്', tone: 'letter' },
    { char: 'ص', label: 'ص', hint: 'സ്വ', tone: 'letter' },
    { char: 'ط', label: 'ط', hint: 'ത്വ', tone: 'letter' },
    { char: 'ظ', label: 'ظ', hint: 'ഴ്വ', tone: 'letter' },
    { char: 'ك', label: 'ك', hint: 'ക', tone: 'letter' },
    { char: 'ة', label: 'ة', hint: 'ത', tone: 'letter' },
    { char: 'لا', label: 'لا', hint: 'ലാ', tone: 'letter' },
  ],
];

const SYMBOL_PUNCT_ROWS: KeyItem[][] = [
  [
    { char: '،', label: '،', hint: 'കോമ', tone: 'symbol' },
    { char: '؟', label: '؟', hint: 'ചോദ്യം', tone: 'symbol' },
    { char: '؛', label: '؛', hint: 'വിരാമം', tone: 'symbol' },
    { char: '!', label: '!', hint: 'ആശ്ച', tone: 'symbol' },
    { char: ':', label: ':', hint: 'കോളൻ', tone: 'symbol' },
    { char: '(', label: '(', hint: 'തുറ', tone: 'symbol' },
    { char: ')', label: ')', hint: 'അട', tone: 'symbol' },
    { char: '[', label: '[', hint: 'തുറ', tone: 'symbol' },
    { char: ']', label: ']', hint: 'അട', tone: 'symbol' },
    { char: '/', label: '/', hint: 'വര', tone: 'symbol' },
  ],
  [
    { char: '.', label: '.', hint: 'കുത്ത്', tone: 'symbol' },
    { char: ',', label: ',', hint: 'കോമ', tone: 'symbol' },
    { char: '-', label: '-', hint: 'വര', tone: 'symbol' },
    { char: '+', label: '+', hint: 'കൂട്ടൽ', tone: 'symbol' },
    { char: '=', label: '=', hint: 'സമം', tone: 'symbol' },
    { char: '@', label: '@', hint: 'അറ്റ്', tone: 'symbol' },
    { char: '#', label: '#', hint: 'ഹാഷ്', tone: 'symbol' },
    { char: '%', label: '%', hint: 'ശത', tone: 'symbol' },
    { char: '"', label: '"', hint: 'ഉദ്ധ', tone: 'symbol' },
    { char: "'", label: "'", hint: 'കുത്ത്', tone: 'symbol' },
  ],
];

export function ArabiKeyboard({
  arabicDigits,
  onInsert,
  onBackspace,
}: ArabiKeyboardProps) {
  const [layer, setLayer] = useState<KeyboardLayer>('letters');

  const symbolRows = arabicDigits
    ? [ARABIC_NUMBER_ROW, ENGLISH_NUMBER_ROW, ...SYMBOL_PUNCT_ROWS]
    : [ENGLISH_NUMBER_ROW, ARABIC_NUMBER_ROW, ...SYMBOL_PUNCT_ROWS];

  const rows = layer === 'letters' ? FULL_LETTER_ROWS : symbolRows;

  return (
    <section className="rounded-2xl border border-stone-200 bg-white p-2 shadow-xs sm:p-3 dark:border-slate-800 dark:bg-slate-900">
      <div className="mb-2 flex items-center justify-between gap-2">
        <span className="text-xs font-semibold text-stone-700 dark:text-slate-200">
          {layer === 'letters'
            ? 'അറബി-മലയാളം കീബോർഡ്'
            : 'അക്കങ്ങളും ചിഹ്നങ്ങളും (٠-٩ · 0-9)'}
        </span>
        <button
          type="button"
          aria-label="Backspace"
          onMouseDown={(e) => e.preventDefault()}
          onClick={onBackspace}
          className="flex min-h-[34px] min-w-[44px] items-center justify-center rounded-xl border border-red-200 bg-red-100 px-2.5 text-red-900 transition hover:bg-red-200 active:scale-95 dark:border-red-900/60 dark:bg-red-950/70 dark:text-red-200 dark:hover:bg-red-900/60"
        >
          <Delete className="h-4 w-4" />
        </button>
      </div>

      {/* Strictly 10 Keys Per Row — Letters & Vowels Only on Main Layer */}
      <div className="flex flex-col gap-1">
        {rows.map((row, rIdx) => {
          const isRtlRow = layer === 'letters';

          return (
            <div
              key={rIdx}
              dir={isRtlRow ? 'rtl' : 'ltr'}
              className="grid grid-cols-10 gap-0.5 sm:gap-1"
            >
              {row.map((k, kIdx) => {
                const isVowel = k.tone === 'vowel';
                const isNum = k.tone === 'number';
                const isArabicScript =
                  k.tone === 'vowel' ||
                  k.tone === 'letter' ||
                  (isNum && /[\u0660-\u0669]/.test(k.label));

                return (
                  <button
                    key={`${rIdx}-${kIdx}-${k.label}`}
                    type="button"
                    onMouseDown={(e) => e.preventDefault()}
                    onClick={() => onInsert(k.char)}
                    className={`flex min-h-[42px] min-w-0 flex-col items-center justify-center rounded-lg border px-0.5 py-0.5 select-none transition active:scale-95 sm:min-h-[46px] ${
                      isVowel
                        ? 'border-amber-200 bg-amber-50 hover:border-amber-300 hover:bg-amber-100 dark:border-amber-800/60 dark:bg-amber-950/45 dark:hover:bg-amber-900/50'
                        : isNum
                          ? 'border-emerald-200 bg-emerald-50/70 hover:border-emerald-300 hover:bg-emerald-100/70 dark:border-emerald-800/60 dark:bg-emerald-950/50 dark:hover:bg-emerald-900/55'
                          : 'border-stone-200 bg-stone-50 hover:border-emerald-300 hover:bg-emerald-50/60 active:bg-emerald-100 dark:border-slate-700/80 dark:bg-slate-800 dark:hover:border-emerald-600/60 dark:hover:bg-slate-700'
                    }`}
                  >
                    <span
                      className={`leading-tight ${
                        isArabicScript
                          ? 'font-arabi text-[15px] sm:text-lg'
                          : 'text-[13px] font-semibold tabular-nums sm:text-sm'
                      } ${
                        isVowel
                          ? 'font-bold text-amber-950 dark:text-amber-200'
                          : isNum
                            ? 'font-bold text-[#064E3B] dark:text-emerald-300'
                            : 'text-stone-900 dark:text-slate-100'
                      }`}
                    >
                      {k.label}
                    </span>
                    <span
                      className={`max-w-full truncate text-[8px] leading-tight sm:text-[9px] ${
                        isVowel
                          ? 'font-medium text-amber-800 dark:text-amber-300/90'
                          : isNum
                            ? 'font-medium text-emerald-700 tabular-nums dark:text-emerald-300/90'
                            : 'text-stone-600 dark:text-slate-400'
                      }`}
                    >
                      {k.hint}
                    </span>
                  </button>
                );
              })}
            </div>
          );
        })}
      </div>

      {/* Bottom Keyboard Action Row: ?123 Switch, Comma, Space, Dot, Question, Enter */}
      <div className="mt-2 flex items-stretch gap-1">
        <button
          type="button"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() =>
            setLayer((prev) => (prev === 'letters' ? 'symbols' : 'letters'))
          }
          className={`flex min-h-[44px] flex-[1.7] items-center justify-center rounded-xl border px-1.5 text-xs font-bold transition active:scale-95 whitespace-nowrap ${
            layer === 'symbols'
              ? 'border-[#064E3B] bg-[#064E3B] text-white dark:border-emerald-600 dark:bg-emerald-600'
              : 'border-amber-300 bg-amber-100 text-amber-950 hover:bg-amber-200 dark:border-amber-700/70 dark:bg-amber-950/60 dark:text-amber-200 dark:hover:bg-amber-900/60'
          }`}
        >
          {layer === 'letters' ? '?123' : 'അ/ع'}
        </button>

        <button
          type="button"
          aria-label="Arabic comma"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert('،')}
          className="flex min-h-[44px] flex-1 items-center justify-center rounded-xl border border-stone-200 bg-white font-arabi text-lg text-stone-800 transition hover:bg-stone-50 active:scale-95 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-100 dark:hover:bg-slate-700"
        >
          ،
        </button>

        <button
          type="button"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert(' ')}
          className="flex min-h-[44px] flex-[3.6] items-center justify-center rounded-xl border border-emerald-200 bg-emerald-50 text-xs font-semibold text-[#064E3B] transition hover:bg-emerald-100 active:scale-95 dark:border-emerald-800/70 dark:bg-emerald-950/60 dark:text-emerald-300 dark:hover:bg-emerald-900/60"
        >
          സ്പേസ്
        </button>

        <button
          type="button"
          aria-label="Period"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert('.')}
          className="flex min-h-[44px] flex-1 items-center justify-center rounded-xl border border-stone-200 bg-white text-base font-bold text-stone-800 transition hover:bg-stone-50 active:scale-95 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-100 dark:hover:bg-slate-700"
        >
          .
        </button>

        <button
          type="button"
          aria-label="Arabic question mark"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert('؟')}
          className="flex min-h-[44px] flex-1 items-center justify-center rounded-xl border border-stone-200 bg-white font-arabi text-base text-stone-800 transition hover:bg-stone-50 active:scale-95 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-100 dark:hover:bg-slate-700"
        >
          ؟
        </button>

        <button
          type="button"
          aria-label="Enter"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert('\n')}
          className="flex min-h-[44px] flex-[1.5] items-center justify-center rounded-xl bg-[#064E3B] text-white transition hover:bg-[#047857] active:scale-95 dark:bg-emerald-600 dark:hover:bg-emerald-500"
        >
          <CornerDownLeft className="h-4 w-4" />
        </button>
      </div>
    </section>
  );
}
