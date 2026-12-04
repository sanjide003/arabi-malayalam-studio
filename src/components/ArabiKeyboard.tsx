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
  action?: 'backspace';
}

type KeyboardLayer = 'letters' | 'symbols' | 'arabicExtra';

interface ArabiKeyboardProps {
  onInsert: (char: string) => void;
  onBackspace: () => void;
}

const DIACRITICS: KeyItem[] = [
  { char: FATHA, label: 'ـَ', hint: 'a' },
  { char: KASRA, label: 'ـِ', hint: 'i' },
  { char: DAMMA, label: 'ـُ', hint: 'u' },
  { char: SHORT_E, label: 'ـٚ', hint: 'e' },
  { char: SHORT_O, label: 'ـٗ', hint: 'o' },
  { char: SUKUN, label: 'ـْ', hint: 'stop' },
  { char: SHADDA, label: 'ـّ', hint: 'dbl' },
  { char: '\u0627', label: 'ا', hint: 'aa' },
  { char: '\u0622', label: 'آ', hint: 'Aa' },
  { char: '\u064A', label: 'ي', hint: 'ee' },
  { char: '\u0648', label: 'و', hint: 'oo' },
  { char: '\u0621', label: 'ء', hint: 'hamza' },
];

// Strictly 9 keys per row (4 x 9 = 36 Arabi-Malayalam consonants)
const LETTER_ROWS: KeyItem[][] = [
  [
    { char: 'ک', label: 'ک', hint: 'ka' },
    { char: 'کھ', label: 'کھ', hint: 'kha' },
    { char: 'گ', label: 'گ', hint: 'ga' },
    { char: 'گھ', label: 'گھ', hint: 'gha' },
    { char: 'غ', label: 'غ', hint: 'nga' },
    { char: 'چ', label: 'چ', hint: 'cha' },
    { char: 'چھ', label: 'چھ', hint: 'chha' },
    { char: 'ج', label: 'ج', hint: 'ja' },
    { char: 'جھ', label: 'جھ', hint: 'jha' },
  ],
  [
    { char: 'ڿ', label: 'ڿ', hint: 'nja' },
    { char: 'ڊ', label: 'ڊ', hint: 'Ta' },
    { char: 'ڊھ', label: 'ڊھ', hint: 'Tha' },
    { char: 'ڗ', label: 'ڗ', hint: 'Da' },
    { char: 'ڗھ', label: 'ڗھ', hint: 'Dha' },
    { char: 'ڹ', label: 'ڹ', hint: 'Na' },
    { char: 'ت', label: 'ت', hint: 'tha' },
    { char: 'تھ', label: 'تھ', hint: 'thha' },
    { char: 'د', label: 'د', hint: 'da' },
  ],
  [
    { char: 'دھ', label: 'دھ', hint: 'dha' },
    { char: 'ن', label: 'ن', hint: 'na' },
    { char: 'پ', label: 'پ', hint: 'pa' },
    { char: 'پھ', label: 'پھ', hint: 'pha' },
    { char: 'ب', label: 'ب', hint: 'ba' },
    { char: 'بھ', label: 'بھ', hint: 'bha' },
    { char: 'م', label: 'م', hint: 'ma' },
    { char: 'ي', label: 'ي', hint: 'ya' },
    { char: 'ڔ', label: 'ڔ', hint: 'ra' },
  ],
  [
    { char: 'ل', label: 'ل', hint: 'la' },
    { char: 'و', label: 'و', hint: 'va' },
    { char: 'ش', label: 'ش', hint: 'sha' },
    { char: 'ۺ', label: 'ۺ', hint: 'Sha' },
    { char: 'س', label: 'س', hint: 'sa' },
    { char: 'ه', label: 'ه', hint: 'ha' },
    { char: 'ض', label: 'ض', hint: 'La' },
    { char: 'ژ', label: 'ژ', hint: 'zha' },
    { char: 'ر', label: 'ر', hint: 'Ra' },
  ],
];

// Dedicated ?123 Numbers & Symbols layer (strictly 9 keys per row)
const SYMBOL_ROWS: KeyItem[][] = [
  [
    { char: '١', label: '١', hint: '1' },
    { char: '٢', label: '٢', hint: '2' },
    { char: '٣', label: '٣', hint: '3' },
    { char: '٤', label: '٤', hint: '4' },
    { char: '٥', label: '٥', hint: '5' },
    { char: '٦', label: '٦', hint: '6' },
    { char: '٧', label: '٧', hint: '7' },
    { char: '٨', label: '٨', hint: '8' },
    { char: '٩', label: '٩', hint: '9' },
  ],
  [
    { char: '1', label: '1', hint: '١' },
    { char: '2', label: '2', hint: '٢' },
    { char: '3', label: '3', hint: '٣' },
    { char: '4', label: '4', hint: '٤' },
    { char: '5', label: '5', hint: '٥' },
    { char: '6', label: '6', hint: '٦' },
    { char: '7', label: '7', hint: '٧' },
    { char: '8', label: '8', hint: '٨' },
    { char: '9', label: '9', hint: '٩' },
  ],
  [
    { char: '٠', label: '٠', hint: '0' },
    { char: '0', label: '0', hint: '٠' },
    { char: '،', label: '،', hint: 'ar,' },
    { char: '؟', label: '؟', hint: 'ar?' },
    { char: '؛', label: '؛', hint: 'ar;' },
    { char: '!', label: '!', hint: 'excl' },
    { char: ':', label: ':', hint: 'col' },
    { char: '(', label: '(', hint: 'op' },
    { char: ')', label: ')', hint: 'cl' },
  ],
  [
    { char: '.', label: '.', hint: 'dot' },
    { char: ',', label: ',', hint: 'com' },
    { char: '/', label: '/', hint: 'sl' },
    { char: '-', label: '-', hint: 'dsh' },
    { char: '+', label: '+', hint: 'pls' },
    { char: '=', label: '=', hint: 'eq' },
    { char: '"', label: '"', hint: 'qt' },
    { char: "'", label: "'", hint: 'ap' },
    { char: '', label: '⌫', hint: 'del', action: 'backspace' },
  ],
];

// Classical Arabic letters & tanween marks (9 keys per row)
const ARABIC_EXTRA_ROWS: KeyItem[][] = [
  [
    { char: 'ث', label: 'ث', hint: 'th' },
    { char: 'ح', label: 'ح', hint: 'H' },
    { char: 'خ', label: 'خ', hint: 'kh' },
    { char: 'ذ', label: 'ذ', hint: 'dh' },
    { char: 'ز', label: 'ز', hint: 'z' },
    { char: 'ص', label: 'ص', hint: 'S' },
    { char: 'ط', label: 'ط', hint: 'T' },
    { char: 'ظ', label: 'ظ', hint: 'Z' },
    { char: 'ع', label: 'ع', hint: 'ain' },
  ],
  [
    { char: 'ف', label: 'ف', hint: 'f' },
    { char: 'ق', label: 'ق', hint: 'q' },
    { char: 'ك', label: 'ك', hint: 'k' },
    { char: 'ة', label: 'ة', hint: 't' },
    { char: 'ى', label: 'ى', hint: 'a' },
    { char: 'أ', label: 'أ', hint: 'a' },
    { char: 'إ', label: 'إ', hint: 'i' },
    { char: 'ؤ', label: 'ؤ', hint: 'u' },
    { char: 'ئ', label: 'ئ', hint: 'i' },
  ],
  [
    { char: 'لا', label: 'لا', hint: 'laa' },
    { char: 'ً', label: 'ـً', hint: 'an' },
    { char: 'ٍ', label: 'ـٍ', hint: 'in' },
    { char: 'ٌ', label: 'ـٌ', hint: 'un' },
    { char: 'ٰ', label: 'ـٰ', hint: 'aa' },
    { char: 'ٓ', label: 'ـٓ', hint: 'mad' },
    { char: '@', label: '@', hint: 'at' },
    { char: '#', label: '#', hint: 'hsh' },
    { char: '%', label: '%', hint: 'pct' },
  ],
];

export function ArabiKeyboard({ onInsert, onBackspace }: ArabiKeyboardProps) {
  const [layer, setLayer] = useState<KeyboardLayer>('letters');

  const rows =
    layer === 'letters'
      ? LETTER_ROWS
      : layer === 'symbols'
        ? SYMBOL_ROWS
        : ARABIC_EXTRA_ROWS;

  const isRtlGrid = layer !== 'symbols';

  return (
    <section className="rounded-2xl border border-stone-200 bg-white p-2.5 shadow-xs sm:p-3.5">
      <div className="mb-2 flex items-center justify-between gap-2">
        <span className="text-xs font-semibold text-stone-700">
          {layer === 'letters'
            ? 'Arabi-Malayalam Keyboard'
            : layer === 'symbols'
              ? 'Numbers & Symbols (٠-٩ · 0-9)'
              : 'Arabic Letters & Tanween'}
        </span>
        <div className="flex items-center gap-1.5">
          {layer !== 'letters' && (
            <button
              type="button"
              onMouseDown={(e) => e.preventDefault()}
              onClick={() =>
                setLayer((prev) =>
                  prev === 'symbols' ? 'arabicExtra' : 'symbols',
                )
              }
              className="min-h-[34px] rounded-xl border border-amber-200 bg-amber-50 px-2.5 text-xs font-bold text-amber-900 transition hover:bg-amber-100 whitespace-nowrap"
            >
              {layer === 'symbols' ? 'عرب Extra' : '123 Symbols'}
            </button>
          )}
          <button
            type="button"
            aria-label="Backspace"
            onMouseDown={(e) => e.preventDefault()}
            onClick={onBackspace}
            className="flex min-h-[34px] min-w-[42px] items-center justify-center rounded-xl border border-red-200 bg-red-100 px-2 text-red-900 transition hover:bg-red-200 active:scale-95"
          >
            <Delete className="h-4 w-4" />
          </button>
        </div>
      </div>

      {/* Scrollable Diacritics & Long Vowels */}
      <div
        dir="rtl"
        className="no-scrollbar flex gap-1 overflow-x-auto pb-1.5"
      >
        {DIACRITICS.map((d) => (
          <button
            key={d.hint + d.char}
            type="button"
            onMouseDown={(e) => e.preventDefault()}
            onClick={() => onInsert(d.char)}
            className="flex min-h-[44px] min-w-[44px] shrink-0 flex-col items-center justify-center rounded-xl border border-amber-200 bg-amber-50 px-1 py-0.5 transition hover:bg-amber-100 active:scale-95"
          >
            <span className="font-arabi text-base leading-tight font-bold text-amber-950">
              {d.label}
            </span>
            <span className="text-[9px] leading-tight font-medium text-amber-700">
              {d.hint}
            </span>
          </button>
        ))}
      </div>

      {/* Strictly 9 Keys Per Row */}
      <div
        dir={isRtlGrid ? 'rtl' : 'ltr'}
        className="mt-1.5 flex flex-col gap-1.5"
      >
        {rows.map((row, rIdx) => (
          <div key={rIdx} className="grid grid-cols-9 gap-1">
            {row.map((k, kIdx) => {
              const isBack = k.action === 'backspace';
              return (
                <button
                  key={`${rIdx}-${kIdx}-${k.label}`}
                  type="button"
                  onMouseDown={(e) => e.preventDefault()}
                  onClick={() => (isBack ? onBackspace() : onInsert(k.char))}
                  className={`flex min-h-[46px] flex-col items-center justify-center rounded-lg border px-0.5 py-1 select-none transition active:scale-95 ${
                    isBack
                      ? 'border-red-200 bg-red-50 text-red-900 hover:bg-red-100'
                      : 'border-stone-200 bg-stone-50 hover:border-emerald-300 hover:bg-emerald-50/60 active:bg-emerald-100'
                  }`}
                >
                  <span
                    className={`leading-tight ${
                      isRtlGrid
                        ? 'font-arabi text-lg sm:text-xl'
                        : 'text-sm font-semibold sm:text-base'
                    } ${isBack ? 'text-red-900' : 'text-stone-900'}`}
                  >
                    {k.label}
                  </span>
                  <span className="text-[9px] leading-none text-stone-500">
                    {k.hint}
                  </span>
                </button>
              );
            })}
          </div>
        ))}
      </div>

      {/* Bottom Keyboard Action Row: ?123 Switch, Comma, Space, Dot, Question, Backspace, Enter */}
      <div className="mt-2 flex items-stretch gap-1">
        <button
          type="button"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() =>
            setLayer((prev) => (prev === 'letters' ? 'symbols' : 'letters'))
          }
          className={`flex min-h-[44px] flex-[1.7] items-center justify-center rounded-xl border px-1.5 text-xs font-bold transition active:scale-95 whitespace-nowrap ${
            layer !== 'letters'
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
