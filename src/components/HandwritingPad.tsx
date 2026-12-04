import {
  useCallback,
  useEffect,
  useRef,
  useState,
  type PointerEvent as ReactPointerEvent,
} from 'react';
import { Check, Delete, Undo2 } from 'lucide-react';
import {
  DAMMA,
  FATHA,
  KASRA,
  SHADDA,
  SHORT_E,
  SHORT_O,
  SUKUN,
} from '../engine/arabiMalayalamEngine';
import {
  recognizeHandwritingWord,
  type HandwritingCandidate,
  type Stroke,
} from '../engine/handwritingClassifier';

interface HandwritingPadProps {
  onInsert: (text: string) => void;
  onBackspace: () => void;
}

const INK_PALETTE = [
  { color: '#064E3B', label: 'Emerald ink' },
  { color: '#1C1917', label: 'Charcoal ink' },
  { color: '#1D4ED8', label: 'Cobalt ink' },
  { color: '#B45309', label: 'Amber ink' },
];

const QUICK_MARKS = [
  { char: FATHA, label: 'ـَ', hint: 'a' },
  { char: KASRA, label: 'ـِ', hint: 'i' },
  { char: DAMMA, label: 'ـُ', hint: 'u' },
  { char: SHORT_E, label: 'ـٚ', hint: 'e' },
  { char: SHORT_O, label: 'ـٗ', hint: 'o' },
  { char: SUKUN, label: 'ـْ', hint: 'stop' },
  { char: SHADDA, label: 'ـّ', hint: 'dbl' },
];

const AUTO_COMMIT_MS = 1400;

export function HandwritingPad({
  onInsert,
  onBackspace,
}: HandwritingPadProps) {
  const canvasRef = useRef<HTMLCanvasElement | null>(null);
  const strokesRef = useRef<Stroke[]>([]);
  const activePointerRef = useRef<number | null>(null);
  const autoCommitTimerRef = useRef<number | null>(null);
  const onInsertRef = useRef(onInsert);
  onInsertRef.current = onInsert;

  const [inkColor, setInkColor] = useState('#064E3B');
  const [brushSize, setBrushSize] = useState(5);
  const [strokeCount, setStrokeCount] = useState(0);
  const [candidates, setCandidates] = useState<HandwritingCandidate[]>([]);
  const [primaryWord, setPrimaryWord] = useState('');
  const [autoCommitPending, setAutoCommitPending] = useState(false);
  const [lastAutoTyped, setLastAutoTyped] = useState('');

  const cancelAutoCommit = useCallback(() => {
    if (autoCommitTimerRef.current !== null) {
      window.clearTimeout(autoCommitTimerRef.current);
      autoCommitTimerRef.current = null;
    }
    setAutoCommitPending(false);
  }, []);

  const redrawCanvas = useCallback(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    const rect = canvas.getBoundingClientRect();
    if (!rect.width || !rect.height) return;

    ctx.clearRect(0, 0, rect.width, rect.height);

    ctx.strokeStyle = 'rgba(6, 78, 59, 0.1)';
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(0, rect.height * 0.5);
    ctx.lineTo(rect.width, rect.height * 0.5);
    ctx.moveTo(0, rect.height * 0.72);
    ctx.lineTo(rect.width, rect.height * 0.72);
    ctx.stroke();

    for (const s of strokesRef.current) {
      if (s.points.length === 0) continue;
      if (s.isDot) {
        ctx.fillStyle = s.color;
        ctx.beginPath();
        ctx.arc(
          s.points[0].x,
          s.points[0].y,
          Math.max(s.size * 0.75, 3.8),
          0,
          Math.PI * 2,
        );
        ctx.fill();
        continue;
      }

      ctx.strokeStyle = s.color;
      ctx.lineWidth = s.size;
      ctx.lineCap = 'round';
      ctx.lineJoin = 'round';
      ctx.beginPath();
      ctx.moveTo(s.points[0].x, s.points[0].y);
      for (let i = 1; i < s.points.length; i++) {
        ctx.lineTo(s.points[i].x, s.points[i].y);
      }
      ctx.stroke();
    }
  }, []);

  const clearPad = useCallback(() => {
    cancelAutoCommit();
    strokesRef.current = [];
    activePointerRef.current = null;
    setStrokeCount(0);
    setCandidates([]);
    setPrimaryWord('');
    redrawCanvas();
  }, [cancelAutoCommit, redrawCanvas]);

  const commitText = useCallback(
    (text: string, addSpaceAfterWord: boolean) => {
      if (!text) return;
      const toInsert = addSpaceAfterWord ? `${text} ` : text;
      onInsertRef.current(toInsert);
      setLastAutoTyped(text);
      clearPad();
    },
    [clearPad],
  );

  const runRecognition = useCallback(
    (scheduleAutoCommit: boolean) => {
      cancelAutoCommit();
      if (strokesRef.current.length === 0) {
        setCandidates([]);
        setPrimaryWord('');
        return;
      }

      const result = recognizeHandwritingWord(strokesRef.current);
      setCandidates(result.candidates);
      setPrimaryWord(result.primaryWord);

      if (scheduleAutoCommit && result.primaryWord) {
        setAutoCommitPending(true);
        const wordToCommit = result.primaryWord;
        const isMultiGlyph = result.glyphCount >= 2;
        autoCommitTimerRef.current = window.setTimeout(() => {
          autoCommitTimerRef.current = null;
          setAutoCommitPending(false);
          commitText(wordToCommit, isMultiGlyph);
        }, AUTO_COMMIT_MS);
      }
    },
    [cancelAutoCommit, commitText],
  );

  const syncCanvasResolution = useCallback(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const rect = canvas.getBoundingClientRect();
    if (!rect.width || !rect.height) return;

    const dpr = window.devicePixelRatio || 1;
    const targetW = Math.floor(rect.width * dpr);
    const targetH = Math.floor(rect.height * dpr);

    if (canvas.width !== targetW || canvas.height !== targetH) {
      canvas.width = targetW;
      canvas.height = targetH;
    }

    const ctx = canvas.getContext('2d');
    if (ctx) {
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    }
    redrawCanvas();
  }, [redrawCanvas]);

  useEffect(() => {
    syncCanvasResolution();
    const canvas = canvasRef.current;
    if (!canvas) return;

    const observer = new ResizeObserver(() => {
      syncCanvasResolution();
    });
    observer.observe(canvas);
    return () => {
      observer.disconnect();
      cancelAutoCommit();
    };
  }, [syncCanvasResolution, cancelAutoCommit]);

  const handlePointerDown = (e: ReactPointerEvent<HTMLCanvasElement>) => {
    if (activePointerRef.current !== null) return;
    e.preventDefault();
    cancelAutoCommit();
    const canvas = canvasRef.current;
    if (!canvas) return;

    canvas.setPointerCapture(e.pointerId);
    activePointerRef.current = e.pointerId;
    const rect = canvas.getBoundingClientRect();

    strokesRef.current = [
      ...strokesRef.current,
      {
        color: inkColor,
        size: brushSize,
        points: [{ x: e.clientX - rect.left, y: e.clientY - rect.top }],
        isDot: true,
      },
    ];
    setStrokeCount(strokesRef.current.length);
    setLastAutoTyped('');
    redrawCanvas();
  };

  const handlePointerMove = (e: ReactPointerEvent<HTMLCanvasElement>) => {
    if (activePointerRef.current !== e.pointerId) return;
    if (strokesRef.current.length === 0) return;
    e.preventDefault();

    const canvas = canvasRef.current;
    if (!canvas) return;
    const rect = canvas.getBoundingClientRect();
    const pt = { x: e.clientX - rect.left, y: e.clientY - rect.top };

    const currentStroke = strokesRef.current[strokesRef.current.length - 1];
    currentStroke.points.push(pt);
    if (
      Math.hypot(
        pt.x - currentStroke.points[0].x,
        pt.y - currentStroke.points[0].y,
      ) > 8
    ) {
      currentStroke.isDot = false;
    }
    redrawCanvas();
  };

  const finishPointer = (e: ReactPointerEvent<HTMLCanvasElement>) => {
    if (activePointerRef.current !== e.pointerId) return;
    activePointerRef.current = null;
    runRecognition(true);
  };

  const handleUndo = () => {
    if (strokesRef.current.length === 0) return;
    strokesRef.current = strokesRef.current.slice(0, -1);
    setStrokeCount(strokesRef.current.length);
    redrawCanvas();
    runRecognition(strokesRef.current.length > 0);
  };

  return (
    <section className="rounded-2xl border border-stone-200 bg-white p-3.5 shadow-xs">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="min-w-0">
          <div className="text-xs font-bold text-[#064E3B]">
            Word Handwriting Pad
          </div>
          <div className="text-[11px] text-stone-500">
            {autoCommitPending && primaryWord
              ? `Auto-typing "${primaryWord}"...`
              : lastAutoTyped
                ? `Typed "${lastAutoTyped}" — write next word`
                : 'Write words right-to-left · Auto-types after pause'}
          </div>
        </div>

        <div className="flex items-center gap-2">
          {primaryWord && (
            <button
              type="button"
              onMouseDown={(e) => e.preventDefault()}
              onClick={() => commitText(primaryWord, candidates[0]?.isWord ?? false)}
              className="inline-flex min-h-[34px] items-center gap-1 rounded-xl bg-[#064E3B] px-2.5 text-xs font-semibold text-white transition hover:bg-[#047857] active:scale-95"
            >
              <Check className="h-3.5 w-3.5" />
              Insert
            </button>
          )}
          <div className="flex items-center gap-1.5">
            {INK_PALETTE.map((item) => (
              <button
                key={item.color}
                type="button"
                aria-label={item.label}
                onClick={() => setInkColor(item.color)}
                style={{ backgroundColor: item.color }}
                className={`h-6 w-6 rounded-full border-2 transition ${
                  inkColor === item.color
                    ? 'border-amber-400 ring-2 ring-amber-400/40'
                    : 'border-transparent hover:scale-105'
                }`}
              />
            ))}
          </div>
        </div>
      </div>

      {/* Live Word & Letter Candidates */}
      <div className="no-scrollbar mt-2.5 flex min-h-[46px] items-center gap-1.5 overflow-x-auto rounded-xl border border-emerald-200 bg-emerald-50 px-2.5 py-1">
        {candidates.length > 0 ? (
          candidates.map((cand, idx) => (
            <button
              key={cand.arabi + cand.hint + idx}
              type="button"
              onMouseDown={(e) => e.preventDefault()}
              onClick={() => commitText(cand.arabi, Boolean(cand.isWord))}
              className={`inline-flex min-h-[36px] shrink-0 items-center gap-1.5 rounded-full border px-3 py-1 transition active:scale-95 ${
                idx === 0
                  ? 'border-[#064E3B] bg-white shadow-xs'
                  : 'border-emerald-300 bg-white hover:bg-emerald-100'
              }`}
            >
              <span className="font-arabi text-lg font-bold text-[#064E3B]">
                {cand.arabi}
              </span>
              <span className="text-[11px] font-medium text-stone-500">
                {cand.hint}
              </span>
            </button>
          ))
        ) : (
          <span className="text-xs text-stone-600">
            Write a full word or letter across the pad — tap a match or pause to auto-type
          </span>
        )}
      </div>

      {/* Touch-Locked Word Canvas */}
      <div className="relative mt-2.5 h-[225px] overflow-hidden rounded-2xl border-[1.5px] border-emerald-600 bg-stone-50 touch-none sm:h-[245px]">
        <canvas
          ref={canvasRef}
          onPointerDown={handlePointerDown}
          onPointerMove={handlePointerMove}
          onPointerUp={finishPointer}
          onPointerCancel={finishPointer}
          className="block h-full w-full cursor-crosshair touch-none"
        />
        {strokeCount === 0 && (
          <div className="pointer-events-none absolute inset-0 flex items-center justify-center px-4 text-center text-xs text-stone-400">
            Write Arabi-Malayalam words right-to-left (→ ←) · Pause to auto-type
          </div>
        )}
      </div>

      {/* Quick Vowel & Shadda Marks */}
      <div dir="rtl" className="mt-2 grid grid-cols-7 gap-1">
        {QUICK_MARKS.map((m) => (
          <button
            key={m.char}
            type="button"
            onMouseDown={(e) => e.preventDefault()}
            onClick={() => onInsert(m.char)}
            className="flex min-h-[42px] flex-col items-center justify-center rounded-xl border border-amber-200 bg-amber-50 py-1 transition hover:bg-amber-100 active:scale-95"
          >
            <span className="font-arabi text-base leading-tight font-bold text-amber-950">
              {m.label}
            </span>
            <span className="text-[9px] leading-none text-amber-700">
              {m.hint}
            </span>
          </button>
        ))}
      </div>

      {/* Canvas Actions */}
      <div className="mt-2.5 flex flex-wrap items-center justify-between gap-2">
        <label className="flex items-center gap-2 text-xs text-stone-500">
          <span>Brush</span>
          <input
            type="range"
            min={2.5}
            max={11}
            step={0.5}
            value={brushSize}
            onChange={(e) => setBrushSize(Number(e.target.value))}
            className="w-20 accent-[#064E3B]"
          />
        </label>

        <div className="flex items-center gap-1.5">
          <button
            type="button"
            disabled={strokeCount === 0}
            onClick={handleUndo}
            className="inline-flex min-h-[38px] items-center gap-1 rounded-xl border border-stone-200 bg-white px-2.5 text-xs font-semibold text-stone-700 transition hover:bg-stone-50 disabled:opacity-40"
          >
            <Undo2 className="h-3.5 w-3.5" />
            Undo
          </button>
          <button
            type="button"
            onClick={clearPad}
            className="min-h-[38px] rounded-xl border border-stone-200 bg-white px-2.5 text-xs font-semibold text-stone-700 transition hover:bg-stone-50"
          >
            Clear
          </button>
          <button
            type="button"
            onMouseDown={(e) => e.preventDefault()}
            onClick={() => {
              if (primaryWord) {
                commitText(primaryWord, true);
              } else {
                onInsert(' ');
              }
            }}
            className="min-h-[38px] rounded-xl border border-emerald-200 bg-emerald-50 px-3 text-xs font-semibold text-[#064E3B] transition hover:bg-emerald-100"
          >
            Space
          </button>
          <button
            type="button"
            aria-label="Backspace"
            onMouseDown={(e) => e.preventDefault()}
            onClick={onBackspace}
            className="flex min-h-[38px] min-w-[40px] items-center justify-center rounded-xl border border-red-200 bg-red-100 px-2.5 text-red-900 transition hover:bg-red-200"
          >
            <Delete className="h-4 w-4" />
          </button>
        </div>
      </div>
    </section>
  );
}
