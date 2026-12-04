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

// All vowels, diacritics, tanween, hamza, Arabi-Malayalam consonants, and classical Arabic letters
// Strictly 10 keys per row — zero hidden scrolling.
const FULL_LETTER_ROWS: KeyItem[][] = [
  // Row 2: Core Vowels & Diacritics (10)
  [
    { char: FATHA, label: 'ـَ', hint: 'a', tone: 'vowel' },
    { char: KASRA, label: 'ـِ', hint: 'i', tone: 'vowel' },
    { char: DAMMA, label: 'ـُ', hint: 'u', tone: 'vowel' },
    { char: SHORT_E, label: 'ـٚ', hint: 'e', tone: 'vowel' },
    { char: SHORT_O, label: 'ـٗ', hint: 'o', tone: 'vowel' },
    { char: SUKUN, label: 'ـْ', hint: 'stop', tone: 'vowel' },
    { char: SHADDA, label: 'ـّ', hint: 'dbl', tone: 'vowel' },
    { char: '\u0627', label: 'ا', hint: 'aa', tone: 'vowel' },
    { char: '\u0622', label: 'آ', hint: 'Aa', tone: 'vowel' },
    { char: '\u0621', label: 'ء', hint: 'hmz', tone: 'vowel' },
  ],
  // Row 3: Tanween, Alif/Hamza & Maddah Forms (10)
  [
    { char: '\u064B', label: 'ـً', hint: 'an', tone: 'vowel' },
    { char: '\u064D', label: 'ـٍ', hint: 'in', tone: 'vowel' },
    { char: '\u064C', label: 'ـٌ', hint: 'un', tone: 'vowel' },
    { char: '\u0670', label: 'ـٰ', hint: 'aa', tone: 'vowel' },
    { char: '\u0653', label: 'ـٓ', hint: 'mad', tone: 'vowel' },
    { char: 'أ', label: 'أ', hint: 'a', tone: 'vowel' },
    { char: 'إ', label: 'إ', hint: 'i', tone: 'vowel' },
    { char: 'ؤ', label: 'ؤ', hint: 'u', tone: 'vowel' },
    { char: 'ئ', label: 'ئ', hint: 'i', tone: 'vowel' },
    { char: 'ى', label: 'ى', hint: 'aa', tone: 'vowel' },
  ],
  // Row 4: Velars & Palatals (10)
  [
    { char: 'ک', label: 'ک', hint: 'ka', tone: 'letter' },
    { char: 'کھ', label: 'کھ', hint: 'kha', tone: 'letter' },
    { char: 'گ', label: 'گ', hint: 'ga', tone: 'letter' },
    { char: 'گھ', label: 'گھ', hint: 'gha', tone: 'letter' },
    { char: 'غ', label: 'غ', hint: 'nga', tone: 'letter' },
    { char: 'چ', label: 'چ', hint: 'cha', tone: 'letter' },
    { char: 'چھ', label: 'چھ', hint: 'chha', tone: 'letter' },
    { char: 'ج', label: 'ج', hint: 'ja', tone: 'letter' },
    { char: 'جھ', label: 'جھ', hint: 'jha', tone: 'letter' },
    { char: 'ڿ', label: 'ڿ', hint: 'nja', tone: 'letter' },
  ],
  // Row 5: Retroflex & Dentals (10)
  [
    { char: 'ڊ', label: 'ڊ', hint: 'Ta', tone: 'letter' },
    { char: 'ڊھ', label: 'ڊھ', hint: 'Tha', tone: 'letter' },
    { char: 'ڗ', label: 'ڗ', hint: 'Da', tone: 'letter' },
    { char: 'ڗھ', label: 'ڗھ', hint: 'Dha', tone: 'letter' },
    { char: 'ڹ', label: 'ڹ', hint: 'Na', tone: 'letter' },
    { char: 'ت', label: 'ت', hint: 'tha', tone: 'letter' },
    { char: 'تھ', label: 'تھ', hint: 'thha', tone: 'letter' },
    { char: 'د', label: 'د', hint: 'da', tone: 'letter' },
    { char: 'دھ', label: 'دھ', hint: 'dha', tone: 'letter' },
    { char: 'ن', label: 'ن', hint: 'na', tone: 'letter' },
  ],
  // Row 6: Labials, Liquids & Ha (10)
  [
    { char: 'پ', label: 'پ', hint: 'pa', tone: 'letter' },
    { char: 'پھ', label: 'پھ', hint: 'pha', tone: 'letter' },
    { char: 'ب', label: 'ب', hint: 'ba', tone: 'letter' },
    { char: 'بھ', label: 'بھ', hint: 'bha', tone: 'letter' },
    { char: 'م', label: 'م', hint: 'ma', tone: 'letter' },
    { char: 'ي', label: 'ي', hint: 'ya', tone: 'letter' },
    { char: 'ڔ', label: 'ڔ', hint: 'ra', tone: 'letter' },
    { char: 'ل', label: 'ل', hint: 'la', tone: 'letter' },
    { char: 'و', label: 'و', hint: 'va', tone: 'letter' },
    { char: 'ه', label: 'ه', hint: 'ha', tone: 'letter' },
  ],
  // Row 7: Sibilants, Ra & Core Arabic Letters (10)
  [
    { char: 'ش', label: 'ش', hint: 'sha', tone: 'letter' },
    { char: 'ۺ', label: 'ۺ', hint: 'Sha', tone: 'letter' },
    { char: 'س', label: 'س', hint: 'sa', tone: 'letter' },
    { char: 'ض', label: 'ض', hint: 'La', tone: 'letter' },
    { char: 'ژ', label: 'ژ', hint: 'zha', tone: 'letter' },
    { char: 'ر', label: 'ر', hint: 'Ra', tone: 'letter' },
    { char: 'ع', label: 'ع', hint: 'ain', tone: 'letter' },
    { char: 'ف', label: 'ف', hint: 'fa', tone: 'letter' },
    { char: 'ق', label: 'ق', hint: 'qa', tone: 'letter' },
    { char: 'ث', label: 'ث', hint: 'th', tone: 'letter' },
  ],
  // Row 8: Classical Arabic Letters (10)
  [
    { char: 'ح', label: 'ح', hint: 'H', tone: 'letter' },
    { char: 'خ', label: 'خ', hint: 'kh', tone: 'letter' },
    { char: 'ذ', label: 'ذ', hint: 'dh', tone: 'letter' },
    { char: 'ز', label: 'ز', hint: 'z', tone: 'letter' },
    { char: 'ص', label: 'ص', hint: 'S', tone: 'letter' },
    { char: 'ط', label: 'ط', hint: 'T', tone: 'letter' },
    { char: 'ظ', label: 'ظ', hint: 'Z', tone: 'letter' },
    { char: 'ك', label: 'ك', hint: 'k', tone: 'letter' },
    { char: 'ة', label: 'ة', hint: 't', tone: 'letter' },
    { char: 'لا', label: 'لا', hint: 'laa', tone: 'letter' },
  ],
];

// Dedicated ?123 Numbers & Symbols layer (strictly 10 keys per row)
const SYMBOL_ROWS: KeyItem[][] = [
  ARABIC_NUMBER_ROW,
  ENGLISH_NUMBER_ROW,
  [
    { char: '،', label: '،', hint: 'ar,', tone: 'symbol' },
    { char: '؟', label: '؟', hint: 'ar?', tone: 'symbol' },
    { char: '؛', label: '؛', hint: 'ar;', tone: 'symbol' },
    { char: '!', label: '!', hint: 'excl', tone: 'symbol' },
    { char: ':', label: ':', hint: 'col', tone: 'symbol' },
    { char: '(', label: '(', hint: 'op', tone: 'symbol' },
    { char: ')', label: ')', hint: 'cl', tone: 'symbol' },
    { char: '[', label: '[', hint: 'lb', tone: 'symbol' },
    { char: ']', label: ']', hint: 'rb', tone: 'symbol' },
    { char: '/', label: '/', hint: 'sl', tone: 'symbol' },
  ],
  [
    { char: '.', label: '.', hint: 'dot', tone: 'symbol' },
    { char: ',', label: ',', hint: 'com', tone: 'symbol' },
    { char: '-', label: '-', hint: 'dsh', tone: 'symbol' },
    { char: '+', label: '+', hint: 'pls', tone: 'symbol' },
    { char: '=', label: '=', hint: 'eq', tone: 'symbol' },
    { char: '@', label: '@', hint: 'at', tone: 'symbol' },
    { char: '#', label: '#', hint: 'hsh', tone: 'symbol' },
    { char: '%', label: '%', hint: 'pct', tone: 'symbol' },
    { char: '"', label: '"', hint: 'qt', tone: 'symbol' },
    { char: "'", label: "'", hint: 'ap', tone: 'symbol' },
  ],
];

export function ArabiKeyboard({
  arabicDigits,
  onInsert,
  onBackspace,
}: ArabiKeyboardProps) {
  const [layer, setLayer] = useState<KeyboardLayer>('letters');

  const activeNumberRow = arabicDigits ? ARABIC_NUMBER_ROW : ENGLISH_NUMBER_ROW;
  const rows =
    layer === 'letters'
      ? [activeNumberRow, ...FULL_LETTER_ROWS]
      : SYMBOL_ROWS;

  return (
    <section className="rounded-2xl border border-stone-200 bg-white p-2 shadow-xs sm:p-3">
      <div className="mb-2 flex items-center justify-between gap-2">
        <span className="text-xs font-semibold text-stone-700">
          {layer === 'letters'
            ? `Full 10-Key Keyboard · ${arabicDigits ? '٠–٩' : '0–9'}`
            : 'Numbers & Symbols (٠-٩ · 0-9)'}
        </span>
        <button
          type="button"
          aria-label="Backspace"
          onMouseDown={(e) => e.preventDefault()}
          onClick={onBackspace}
          className="flex min-h-[34px] min-w-[44px] items-center justify-center rounded-xl border border-red-200 bg-red-100 px-2.5 text-red-900 transition hover:bg-red-200 active:scale-95"
        >
          <Delete className="h-4 w-4" />
        </button>
      </div>

      {/* Strictly 10 Keys Per Row — Numbers + All Vowels & Letters Visible */}
      <div className="flex flex-col gap-1">
        {rows.map((row, rIdx) => {
          const isNumberRow = layer === 'letters' && rIdx === 0;
          const isRtlRow = layer === 'letters' && !isNumberRow;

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
                    className={`flex min-h-[40px] min-w-0 flex-col items-center justify-center rounded-lg border px-0.5 py-0.5 select-none transition active:scale-95 sm:min-h-[44px] ${
                      isVowel
                        ? 'border-amber-200 bg-amber-50 hover:border-amber-300 hover:bg-amber-100'
                        : isNum
                          ? 'border-emerald-200 bg-emerald-50/70 hover:border-emerald-300 hover:bg-emerald-100/70'
                          : 'border-stone-200 bg-stone-50 hover:border-emerald-300 hover:bg-emerald-50/60 active:bg-emerald-100'
                    }`}
                  >
                    <span
                      className={`leading-tight ${
                        isArabicScript
                          ? 'font-arabi text-[15px] sm:text-lg'
                          : 'text-[13px] font-semibold tabular-nums sm:text-sm'
                      } ${isVowel ? 'font-bold text-amber-950' : isNum ? 'font-bold text-[#064E3B]' : 'text-stone-900'}`}
                    >
                      {k.label}
                    </span>
                    <span
                      className={`text-[8px] leading-none sm:text-[9px] ${
                        isVowel
                          ? 'font-medium text-amber-700'
                          : isNum
                            ? 'font-medium text-emerald-700 tabular-nums'
                            : 'text-stone-500'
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
              ? 'border-[#064E3B] bg-[#064E3B] text-white'
              : 'border-amber-300 bg-amber-100 text-amber-950 hover:bg-amber-200'
          }`}
        >
          {layer === 'letters' ? '?123' : 'അ/ع'}
        </button>

        <button
          type="button"
          aria-label="Arabic comma"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert('،')}
          className="flex min-h-[44px] flex-1 items-center justify-center rounded-xl border border-stone-200 bg-white font-arabi text-lg text-stone-800 transition hover:bg-stone-50 active:scale-95"
        >
          ،
        </button>

        <button
          type="button"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert(' ')}
          className="flex min-h-[44px] flex-[3.6] items-center justify-center rounded-xl border border-emerald-200 bg-emerald-50 text-xs font-semibold text-[#064E3B] transition hover:bg-emerald-100 active:scale-95"
        >
          Space
        </button>

        <button
          type="button"
          aria-label="Period"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert('.')}
          className="flex min-h-[44px] flex-1 items-center justify-center rounded-xl border border-stone-200 bg-white text-base font-bold text-stone-800 transition hover:bg-stone-50 active:scale-95"
        >
          .
        </button>

        <button
          type="button"
          aria-label="Arabic question mark"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert('؟')}
          className="flex min-h-[44px] flex-1 items-center justify-center rounded-xl border border-stone-200 bg-white font-arabi text-base text-stone-800 transition hover:bg-stone-50 active:scale-95"
        >
          ؟
        </button>

        <button
          type="button"
          aria-label="Enter"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert('\n')}
          className="flex min-h-[44px] flex-[1.5] items-center justify-center rounded-xl bg-[#064E3B] text-white transition hover:bg-[#047857] active:scale-95"
        >
          <CornerDownLeft className="h-4 w-4" />
        </button>
      </div>
    </section>
  );
}
