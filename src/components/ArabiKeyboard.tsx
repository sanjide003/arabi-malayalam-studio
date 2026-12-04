import { useState } from 'react';
import { Delete, CornerDownLeft } from 'lucide-react';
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
}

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

const LAYER_1: KeyItem[][] = [
  [
    { char: 'ک', label: 'ک', hint: 'ka' },
    { char: 'کھ', label: 'کھ', hint: 'kha' },
    { char: 'گ', label: 'گ', hint: 'ga' },
    { char: 'گھ', label: 'گھ', hint: 'gha' },
    { char: 'غ', label: 'غ', hint: 'nga' },
  ],
  [
    { char: 'چ', label: 'چ', hint: 'cha' },
    { char: 'چھ', label: 'چھ', hint: 'chha' },
    { char: 'ج', label: 'ج', hint: 'ja' },
    { char: 'جھ', label: 'جھ', hint: 'jha' },
    { char: 'ڿ', label: 'ڿ', hint: 'nja' },
  ],
  [
    { char: 'ڊ', label: 'ڊ', hint: 'Ta' },
    { char: 'ڊھ', label: 'ڊھ', hint: 'Tha' },
    { char: 'ڗ', label: 'ڗ', hint: 'Da' },
    { char: 'ڗھ', label: 'ڗھ', hint: 'Dha' },
    { char: 'ڹ', label: 'ڹ', hint: 'Na' },
  ],
  [
    { char: 'ت', label: 'ت', hint: 'tha' },
    { char: 'تھ', label: 'تھ', hint: 'thha' },
    { char: 'د', label: 'د', hint: 'da' },
    { char: 'دھ', label: 'دھ', hint: 'dha' },
    { char: 'ن', label: 'ن', hint: 'na' },
  ],
  [
    { char: 'پ', label: 'پ', hint: 'pa' },
    { char: 'پھ', label: 'پھ', hint: 'pha' },
    { char: 'ب', label: 'ب', hint: 'ba' },
    { char: 'بھ', label: 'بھ', hint: 'bha' },
    { char: 'م', label: 'م', hint: 'ma' },
  ],
  [
    { char: 'ي', label: 'ي', hint: 'ya' },
    { char: 'ڔ', label: 'ڔ', hint: 'ra' },
    { char: 'ل', label: 'ل', hint: 'la' },
    { char: 'و', label: 'و', hint: 'va' },
    { char: 'ش', label: 'ش', hint: 'sha' },
  ],
  [
    { char: 'ۺ', label: 'ۺ', hint: 'Sha' },
    { char: 'س', label: 'س', hint: 'sa' },
    { char: 'ه', label: 'ه', hint: 'ha' },
    { char: 'ض', label: 'ض', hint: 'La' },
    { char: 'ژ', label: 'ژ', hint: 'zha' },
    { char: 'ر', label: 'ر', hint: 'Ra' },
  ],
];

const LAYER_2: KeyItem[][] = [
  [
    { char: 'ث', label: 'ث', hint: 'th' },
    { char: 'ح', label: 'ح', hint: 'H' },
    { char: 'خ', label: 'خ', hint: 'kh' },
    { char: 'ذ', label: 'ذ', hint: 'dh' },
    { char: 'ز', label: 'ز', hint: 'z' },
    { char: 'ص', label: 'ص', hint: 'S' },
  ],
  [
    { char: 'ط', label: 'ط', hint: 'T' },
    { char: 'ظ', label: 'ظ', hint: 'Z' },
    { char: 'ع', label: 'ع', hint: 'ain' },
    { char: 'ف', label: 'ف', hint: 'f' },
    { char: 'ق', label: 'ق', hint: 'q' },
    { char: 'ك', label: 'ك', hint: 'k' },
  ],
  [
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
  ],
  [
    { char: '٠', label: '٠', hint: '0' },
    { char: '١', label: '١', hint: '1' },
    { char: '٢', label: '٢', hint: '2' },
    { char: '٣', label: '٣', hint: '3' },
    { char: '٤', label: '٤', hint: '4' },
  ],
  [
    { char: '٥', label: '٥', hint: '5' },
    { char: '٦', label: '٦', hint: '6' },
    { char: '٧', label: '٧', hint: '7' },
    { char: '٨', label: '٨', hint: '8' },
    { char: '٩', label: '٩', hint: '9' },
  ],
];

export function ArabiKeyboard({ onInsert, onBackspace }: ArabiKeyboardProps) {
  const [layer, setLayer] = useState<1 | 2>(1);
  const rows = layer === 1 ? LAYER_1 : LAYER_2;

  return (
    <section className="rounded-2xl border border-stone-200 bg-white p-3.5 shadow-xs">
      <div className="mb-2.5 flex items-center justify-between gap-2">
        <span className="text-xs font-semibold text-stone-700">
          {layer === 1 ? 'Arabi-Malayalam Keys' : 'Arabic Letters & Numerals'}
        </span>
        <div className="flex items-center gap-1.5">
          <button
            type="button"
            onMouseDown={(e) => e.preventDefault()}
            onClick={() => setLayer((prev) => (prev === 1 ? 2 : 1))}
            className="min-h-[36px] rounded-xl bg-amber-100 px-3 text-xs font-bold text-amber-900 transition hover:bg-amber-200 active:scale-95 whitespace-nowrap"
          >
            {layer === 1 ? 'Arabic / 123' : 'Arabi-ML'}
          </button>
          <button
            type="button"
            aria-label="Backspace"
            onMouseDown={(e) => e.preventDefault()}
            onClick={onBackspace}
            className="flex min-h-[36px] min-w-[44px] items-center justify-center rounded-xl border border-red-200 bg-red-100 px-2.5 text-red-900 transition hover:bg-red-200 active:scale-95"
          >
            <Delete className="h-4 w-4" />
          </button>
        </div>
      </div>

      {/* Scrollable Diacritics & Long Vowels */}
      <div
        dir="rtl"
        className="no-scrollbar flex gap-1.5 overflow-x-auto pb-1.5"
      >
        {DIACRITICS.map((d) => (
          <button
            key={d.hint + d.char}
            type="button"
            onMouseDown={(e) => e.preventDefault()}
            onClick={() => onInsert(d.char)}
            className="flex min-h-[46px] min-w-[48px] shrink-0 flex-col items-center justify-center rounded-xl border border-amber-200 bg-amber-50 px-1.5 py-1 transition hover:bg-amber-100 active:scale-95"
          >
            <span className="font-arabi text-lg leading-tight font-bold text-amber-950">
              {d.label}
            </span>
            <span className="text-[10px] leading-tight font-medium text-amber-700">
              {d.hint}
            </span>
          </button>
        ))}
      </div>

      {/* Main Keyboard Rows */}
      <div dir="rtl" className="mt-2 flex flex-col gap-1.5">
        {rows.map((row, rIdx) => (
          <div
            key={rIdx}
            className={`grid gap-1.5 ${
              row.length === 6 ? 'grid-cols-6' : 'grid-cols-5'
            }`}
          >
            {row.map((k) => (
              <button
                key={k.char + k.hint}
                type="button"
                onMouseDown={(e) => e.preventDefault()}
                onClick={() => onInsert(k.char)}
                className="flex min-h-[50px] flex-col items-center justify-center rounded-xl border border-stone-200 bg-stone-50 px-1 py-1.5 select-none transition hover:border-emerald-300 hover:bg-emerald-50/60 active:scale-95 active:bg-emerald-100"
              >
                <span className="font-arabi text-xl leading-snug text-stone-900">
                  {k.label}
                </span>
                <span className="text-[10px] leading-none text-stone-500">
                  {k.hint}
                </span>
              </button>
            ))}
          </div>
        ))}
      </div>

      {/* Bottom Punctuation & Space Row */}
      <div className="mt-2.5 grid grid-cols-11 gap-1.5">
        <button
          type="button"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert('،')}
          className="col-span-2 flex min-h-[44px] items-center justify-center rounded-xl border border-stone-200 bg-white font-arabi text-lg text-stone-800 transition hover:bg-stone-50 active:scale-95"
        >
          ،
        </button>
        <button
          type="button"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert(' ')}
          className="col-span-5 flex min-h-[44px] items-center justify-center rounded-xl border border-emerald-200 bg-emerald-50 text-xs font-semibold text-[#064E3B] transition hover:bg-emerald-100 active:scale-95"
        >
          Space
        </button>
        <button
          type="button"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert('؟')}
          className="col-span-2 flex min-h-[44px] items-center justify-center rounded-xl border border-stone-200 bg-white font-arabi text-lg text-stone-800 transition hover:bg-stone-50 active:scale-95"
        >
          ؟
        </button>
        <button
          type="button"
          aria-label="New line"
          onMouseDown={(e) => e.preventDefault()}
          onClick={() => onInsert('\n')}
          className="col-span-2 flex min-h-[44px] items-center justify-center rounded-xl bg-[#064E3B] text-white transition hover:bg-[#047857] active:scale-95"
        >
          <CornerDownLeft className="h-4 w-4" />
        </button>
      </div>
    </section>
  );
}
