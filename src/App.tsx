import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  ArrowDown,
  ArrowLeft,
  ArrowRight,
  ArrowUp,
  BookOpen,
  Copy,
  Download,
  SlidersHorizontal,
  Trash2,
} from 'lucide-react';
import { ArabiKeyboard } from './components/ArabiKeyboard';
import { HandwritingPad } from './components/HandwritingPad';
import { SettingsModal, type StudioSettings } from './components/SettingsModal';
import {
  malayalamToArabi,
  smartBackspace,
  smartInsert,
} from './engine/arabiMalayalamEngine';
import { manglishToMalayalam } from './engine/manglishEngine';
import {
  getSuggestions,
  type StudioTab,
  type WordSuggestion,
} from './engine/suggestionEngine';
import {
  CURRENT_APP_VERSION,
  APP_REPO,
  fetchApkReleaseStatus,
  type ApkReleaseInfo,
} from './services/releaseService';

const SETTINGS_STORAGE_KEY = 'arabi-malayalam-studio:settings:v1';

const DEFAULT_SETTINGS: StudioSettings = {
  useFa: false,
  arabicDigits: true,
  fontSize: 30,
};

function loadSettings(): StudioSettings {
  try {
    const raw = localStorage.getItem(SETTINGS_STORAGE_KEY);
    if (!raw) return DEFAULT_SETTINGS;
    const parsed = JSON.parse(raw) as Partial<StudioSettings>;
    return {
      useFa: Boolean(parsed.useFa),
      arabicDigits:
        typeof parsed.arabicDigits === 'boolean' ? parsed.arabicDigits : true,
      fontSize:
        typeof parsed.fontSize === 'number' &&
        parsed.fontSize >= 22 &&
        parsed.fontSize <= 48
          ? parsed.fontSize
          : 30,
    };
  } catch {
    return DEFAULT_SETTINGS;
  }
}

function joinPrefixAndDraft(prefix: string, converted: string): string {
  if (!prefix) return converted;
  if (!converted) return prefix;
  if (/\s$/.test(prefix) || /^\s/.test(converted)) {
    return prefix + converted;
  }
  return `${prefix} ${converted}`;
}

const TABS: ReadonlyArray<{ id: StudioTab; label: string }> = [
  { id: 'manglish', label: 'Manglish' },
  { id: 'malayalam', label: 'Malayalam' },
  { id: 'keyboard', label: 'Keyboard' },
  { id: 'draw', label: 'Draw' },
];

export function App() {
  const [settings, setSettings] = useState<StudioSettings>(loadSettings);
  const [activeTab, setActiveTab] = useState<StudioTab>('manglish');

  const [manglishText, setManglishText] = useState('');
  const [malayalamText, setMalayalamText] = useState('');
  const [committedPrefix, setCommittedPrefix] = useState('');
  const [arabiText, setArabiText] = useState('');
  const [mlPreview, setMlPreview] = useState('');
  const [caretPos, setCaretPos] = useState(0);
  const [showGuide, setShowGuide] = useState(false);

  const [settingsOpen, setSettingsOpen] = useState(false);
  const [toastMessage, setToastMessage] = useState('');
  const toastTimerRef = useRef<number | null>(null);

  const outputRef = useRef<HTMLTextAreaElement | null>(null);
  const selectionRef = useRef<{ start: number; end: number }>({
    start: 0,
    end: 0,
  });

  const [apkInfo, setApkInfo] = useState<ApkReleaseInfo>({
    status: 'checking',
    version: CURRENT_APP_VERSION,
    apkUrl: '',
    releasesPageUrl: `https://github.com/${APP_REPO}/releases`,
    releaseNotes: 'Checking latest release status on GitHub...',
  });

  const refreshApkStatus = useCallback(() => {
    setApkInfo((prev) => ({ ...prev, status: 'checking' }));
    void fetchApkReleaseStatus().then((info) => {
      setApkInfo(info);
    });
  }, []);

  useEffect(() => {
    refreshApkStatus();
  }, [refreshApkStatus]);

  useEffect(() => {
    return () => {
      if (toastTimerRef.current) {
        window.clearTimeout(toastTimerRef.current);
      }
    };
  }, []);

  const showToast = useCallback((message: string) => {
    setToastMessage(message);
    if (toastTimerRef.current) {
      window.clearTimeout(toastTimerRef.current);
    }
    toastTimerRef.current = window.setTimeout(() => {
      setToastMessage('');
    }, 2200);
  }, []);

  const copyText = useCallback(
    async (text: string, successMessage: string) => {
      if (!text) {
        showToast('Nothing to copy');
        return;
      }
      try {
        await navigator.clipboard.writeText(text);
        showToast(successMessage);
      } catch {
        showToast('Clipboard permission unavailable');
      }
    },
    [showToast],
  );

  const syncCaretFromOutput = () => {
    const el = outputRef.current;
    if (!el) return;
    const start = el.selectionStart ?? arabiText.length;
    const end = el.selectionEnd ?? arabiText.length;
    selectionRef.current = { start, end };
    setCaretPos(start);
  };

  const applySelectionToOutput = (caret: number, focusOutput = false) => {
    selectionRef.current = { start: caret, end: caret };
    setCaretPos(caret);
    requestAnimationFrame(() => {
      const el = outputRef.current;
      if (!el) return;
      if (focusOutput) {
        el.focus({ preventScroll: true });
      }
      if (focusOutput || document.activeElement === el) {
        el.setSelectionRange(caret, caret);
      }
    });
  };

  const moveCaret = (direction: 'left' | 'right' | 'up' | 'down') => {
    const len = arabiText.length;
    const curStart = Math.min(Math.max(selectionRef.current.start, 0), len);
    const curEnd = Math.min(Math.max(selectionRef.current.end, 0), len);
    let nextPos = curStart;

    if (direction === 'right') {
      nextPos = curStart !== curEnd ? curStart : Math.max(0, curStart - 1);
    } else if (direction === 'left') {
      nextPos = curStart !== curEnd ? curEnd : Math.min(len, curEnd + 1);
    } else {
      const lines = arabiText.split('\n');
      let lineStart = 0;
      let lineIdx = 0;
      let col = 0;
      for (let i = 0; i < lines.length; i++) {
        const lineEnd = lineStart + lines[i].length;
        if (curStart <= lineEnd || i === lines.length - 1) {
          lineIdx = i;
          col = curStart - lineStart;
          break;
        }
        lineStart = lineEnd + 1;
      }

      if (direction === 'up') {
        if (lineIdx > 0) {
          let prevStart = 0;
          for (let i = 0; i < lineIdx - 1; i++) {
            prevStart += lines[i].length + 1;
          }
          nextPos = prevStart + Math.min(col, lines[lineIdx - 1].length);
        } else {
          nextPos = 0;
        }
      } else {
        if (lineIdx < lines.length - 1) {
          let nextStart = 0;
          for (let i = 0; i <= lineIdx; i++) {
            nextStart += lines[i].length + 1;
          }
          nextPos = nextStart + Math.min(col, lines[lineIdx + 1].length);
        } else {
          nextPos = len;
        }
      }
    }

    applySelectionToOutput(nextPos, true);
  };

  const handleManglishChange = (next: string, prefixOverride?: string) => {
    const prefix = prefixOverride ?? committedPrefix;
    setManglishText(next);
    const ml = manglishToMalayalam(next);
    setMlPreview(ml);
    const converted = malayalamToArabi(ml, {
      useFa: settings.useFa,
      arabicDigits: settings.arabicDigits,
    });
    const full = joinPrefixAndDraft(prefix, converted);
    setArabiText(full);
    selectionRef.current = { start: full.length, end: full.length };
    setCaretPos(full.length);
  };

  const handleMalayalamChange = (next: string, prefixOverride?: string) => {
    const prefix = prefixOverride ?? committedPrefix;
    setMalayalamText(next);
    const converted = malayalamToArabi(next, {
      useFa: settings.useFa,
      arabicDigits: settings.arabicDigits,
    });
    const full = joinPrefixAndDraft(prefix, converted);
    setArabiText(full);
    selectionRef.current = { start: full.length, end: full.length };
    setCaretPos(full.length);
  };

  const handleTabChange = (nextTab: StudioTab) => {
    if (nextTab === activeTab) return;
    setCommittedPrefix(arabiText);
    setManglishText('');
    setMalayalamText('');
    setMlPreview('');
    setActiveTab(nextTab);
    selectionRef.current = { start: arabiText.length, end: arabiText.length };
    setCaretPos(arabiText.length);
  };

  const handleInsertSmart = (char: string) => {
    const { start, end } = selectionRef.current;
    const safeStart = Math.min(start, arabiText.length);
    const safeEnd = Math.min(end, arabiText.length);
    const res = smartInsert(arabiText, safeStart, safeEnd, char);
    setArabiText(res.text);
    setCommittedPrefix(res.text);
    if (activeTab === 'manglish') {
      setManglishText('');
      setMlPreview('');
    } else if (activeTab === 'malayalam') {
      setMalayalamText('');
    }
    applySelectionToOutput(res.caret);
  };

  const handleBackspaceSmart = () => {
    const { start, end } = selectionRef.current;
    const safeStart = Math.min(start, arabiText.length);
    const safeEnd = Math.min(end, arabiText.length);
    const res = smartBackspace(arabiText, safeStart, safeEnd);
    setArabiText(res.text);
    setCommittedPrefix(res.text);
    if (activeTab === 'manglish') {
      setManglishText('');
      setMlPreview('');
    } else if (activeTab === 'malayalam') {
      setMalayalamText('');
    }
    applySelectionToOutput(res.caret);
  };

  const handleClearAll = () => {
    setArabiText('');
    setCommittedPrefix('');
    setManglishText('');
    setMalayalamText('');
    setMlPreview('');
    selectionRef.current = { start: 0, end: 0 };
    setCaretPos(0);
  };

  const suggestions = useMemo(
    () =>
      getSuggestions({
        arabiText,
        manglishText,
        malayalamText,
        activeTab,
        useFa: settings.useFa,
        arabicDigits: settings.arabicDigits,
      }),
    [
      arabiText,
      manglishText,
      malayalamText,
      activeTab,
      settings.useFa,
      settings.arabicDigits,
    ],
  );

  const handleApplySuggestion = (sug: WordSuggestion) => {
    if (activeTab === 'manglish') {
      const cur = manglishText;
      const next =
        sug.isContinuation || !cur || /\s$/.test(cur)
          ? (cur.trimEnd() ? `${cur.trimEnd()} ` : '') + `${sug.manglish} `
          : cur.replace(/\S+$/, `${sug.manglish} `);
      handleManglishChange(next);
      return;
    }

    if (activeTab === 'malayalam') {
      const cur = malayalamText;
      const next =
        sug.isContinuation || !cur || /\s$/.test(cur)
          ? (cur.trimEnd() ? `${cur.trimEnd()} ` : '') + `${sug.malayalam} `
          : cur.replace(/\S+$/, `${sug.malayalam} `);
      handleMalayalamChange(next);
      return;
    }

    const cur = arabiText;
    const next =
      sug.isContinuation || !cur || /\s$/.test(cur)
        ? (cur.trimEnd() ? `${cur.trimEnd()} ` : '') + `${sug.arabi} `
        : cur.replace(/\S+$/, `${sug.arabi} `);
    setArabiText(next);
    setCommittedPrefix(next);
    applySelectionToOutput(next.length);
  };

  const handleSaveSettings = (next: StudioSettings) => {
    setSettings(next);
    try {
      localStorage.setItem(SETTINGS_STORAGE_KEY, JSON.stringify(next));
    } catch {
      // Ignore storage quota errors
    }

    if (activeTab === 'manglish' && manglishText) {
      const ml = manglishToMalayalam(manglishText);
      setMlPreview(ml);
      const converted = malayalamToArabi(ml, {
        useFa: next.useFa,
        arabicDigits: next.arabicDigits,
      });
      const full = joinPrefixAndDraft(committedPrefix, converted);
      setArabiText(full);
      selectionRef.current = { start: full.length, end: full.length };
      setCaretPos(full.length);
    } else if (activeTab === 'malayalam' && malayalamText) {
      const converted = malayalamToArabi(malayalamText, {
        useFa: next.useFa,
        arabicDigits: next.arabicDigits,
      });
      const full = joinPrefixAndDraft(committedPrefix, converted);
      setArabiText(full);
      selectionRef.current = { start: full.length, end: full.length };
      setCaretPos(full.length);
    }

    setSettingsOpen(false);
    showToast('Settings saved');
  };

  const wordCount = arabiText.trim()
    ? arabiText.trim().split(/\s+/).length
    : 0;

  return (
    <div className="flex min-h-dvh flex-col bg-[#F6F5F0] text-stone-900">
      {/* Compact Sticky Emerald Header */}
      <header className="sticky top-0 z-30 bg-[#064E3B] text-white shadow-md">
        <div className="mx-auto flex max-w-6xl items-center justify-between gap-4 px-3.5 py-2.5 sm:px-5">
          <div className="flex min-w-0 items-center gap-2.5">
            <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl border border-amber-400/45 bg-amber-400/20 font-arabi text-xl font-bold text-amber-300">
              ع
            </div>
            <h1 className="truncate text-base font-bold tracking-tight whitespace-nowrap sm:text-lg">
              Arabi-Malayalam Studio
            </h1>
          </div>

          <div className="flex shrink-0 items-center gap-2">
            {apkInfo.status === 'available' && apkInfo.apkUrl ? (
              <a
                href={apkInfo.apkUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex min-h-[38px] items-center gap-1.5 rounded-xl bg-amber-400 px-3 text-xs font-bold text-stone-950 transition hover:bg-amber-300 whitespace-nowrap"
              >
                <Download className="h-3.5 w-3.5" />
                APK v{apkInfo.version}
              </a>
            ) : (
              <button
                type="button"
                onClick={() => setSettingsOpen(true)}
                className="inline-flex min-h-[38px] items-center gap-1.5 rounded-xl bg-amber-400 px-3 text-xs font-bold text-stone-950 transition hover:bg-amber-300 whitespace-nowrap"
              >
                <Download className="h-3.5 w-3.5" />
                APK
              </button>
            )}

            <button
              type="button"
              aria-label="Open settings"
              onClick={() => setSettingsOpen(true)}
              className="flex min-h-[38px] min-w-[38px] items-center justify-center rounded-xl border border-white/20 bg-white/10 text-white transition hover:bg-white/20"
            >
              <SlidersHorizontal className="h-4 w-4" />
            </button>
          </div>
        </div>
      </header>

      {/* Main Responsive Studio Workspace */}
      <main className="mx-auto w-full max-w-6xl flex-1 px-3 py-3 sm:px-5 sm:py-5">
        <div className="grid grid-cols-1 gap-3.5 lg:grid-cols-12 lg:items-start lg:gap-5">
          {/* Left Column: Output + Universal Live Suggestions */}
          <div className="flex flex-col gap-3 lg:sticky lg:top-[72px] lg:col-span-5">
            <section className="rounded-2xl border border-stone-200 bg-white p-3.5 shadow-xs">
              <div className="flex items-center justify-between gap-2">
                <div>
                  <span className="text-xs font-bold text-[#064E3B]">
                    Arabi-Malayalam Output
                  </span>
                  <div className="mt-0.5 flex items-center gap-1.5 text-[11px] text-stone-500 tabular-nums">
                    <span>{wordCount} words</span>
                    <span aria-hidden="true">·</span>
                    <span>{arabiText.length} chars</span>
                  </div>
                </div>

                <div className="flex items-center gap-1.5">
                  <button
                    type="button"
                    onClick={() => copyText(arabiText, 'Copied to clipboard')}
                    className="inline-flex min-h-[36px] items-center gap-1.5 rounded-xl bg-[#064E3B] px-3 text-xs font-semibold text-white transition hover:bg-[#047857] active:scale-95 whitespace-nowrap"
                  >
                    <Copy className="h-3.5 w-3.5" />
                    Copy
                  </button>
                  <button
                    type="button"
                    onClick={handleClearAll}
                    className="inline-flex min-h-[36px] items-center gap-1 rounded-xl border border-stone-200 bg-white px-2.5 text-xs font-semibold text-stone-700 transition hover:bg-stone-50 active:scale-95 whitespace-nowrap"
                  >
                    <Trash2 className="h-3.5 w-3.5" />
                    Clear
                  </button>
                </div>
              </div>

              <textarea
                ref={outputRef}
                dir="rtl"
                rows={3}
                inputMode={
                  activeTab === 'keyboard' || activeTab === 'draw'
                    ? 'none'
                    : 'text'
                }
                value={arabiText}
                onChange={(e) => {
                  const nextVal = e.target.value;
                  setArabiText(nextVal);
                  setCommittedPrefix(nextVal);
                  if (activeTab === 'manglish') {
                    setManglishText('');
                    setMlPreview('');
                  } else if (activeTab === 'malayalam') {
                    setMalayalamText('');
                  }
                  const nextCaret = e.target.selectionStart ?? nextVal.length;
                  selectionRef.current = { start: nextCaret, end: nextCaret };
                  setCaretPos(nextCaret);
                }}
                onSelect={syncCaretFromOutput}
                onClick={syncCaretFromOutput}
                onKeyUp={syncCaretFromOutput}
                placeholder="Arabi-Malayalam output appears here..."
                style={{ fontSize: `${settings.fontSize}px` }}
                className="font-arabi mt-2.5 w-full resize-none rounded-xl border border-emerald-200 bg-[#F0FDF4] px-3 py-2.5 text-right leading-[1.8] text-stone-900 placeholder:text-left placeholder:font-sans placeholder:text-sm placeholder:text-stone-400 focus:border-[#064E3B] focus:ring-2 focus:ring-[#064E3B]/15 focus:outline-none"
              />

              {/* 4-Way Cursor Navigation Bar */}
              <div className="mt-2 flex items-center justify-between gap-2 border-t border-stone-100 pt-2">
                <span className="text-[11px] font-medium text-stone-500 tabular-nums">
                  Cursor {Math.min(caretPos, arabiText.length)}/{arabiText.length}
                </span>
                <div
                  role="group"
                  aria-label="Move cursor across letters and harakat"
                  className="flex items-center gap-1"
                >
                  <button
                    type="button"
                    aria-label="Move cursor left toward end"
                    title="Step forward (toward end)"
                    onMouseDown={(e) => e.preventDefault()}
                    onClick={() => moveCaret('left')}
                    className="flex h-10 min-w-[42px] items-center justify-center rounded-xl border border-stone-200 bg-stone-50 text-stone-700 transition hover:bg-emerald-50 hover:text-[#064E3B] active:scale-95"
                  >
                    <ArrowLeft className="h-4 w-4" />
                  </button>
                  <button
                    type="button"
                    aria-label="Move cursor up a line"
                    title="Previous line"
                    onMouseDown={(e) => e.preventDefault()}
                    onClick={() => moveCaret('up')}
                    className="flex h-10 min-w-[42px] items-center justify-center rounded-xl border border-stone-200 bg-stone-50 text-stone-700 transition hover:bg-emerald-50 hover:text-[#064E3B] active:scale-95"
                  >
                    <ArrowUp className="h-4 w-4" />
                  </button>
                  <button
                    type="button"
                    aria-label="Move cursor down a line"
                    title="Next line"
                    onMouseDown={(e) => e.preventDefault()}
                    onClick={() => moveCaret('down')}
                    className="flex h-10 min-w-[42px] items-center justify-center rounded-xl border border-stone-200 bg-stone-50 text-stone-700 transition hover:bg-emerald-50 hover:text-[#064E3B] active:scale-95"
                  >
                    <ArrowDown className="h-4 w-4" />
                  </button>
                  <button
                    type="button"
                    aria-label="Move cursor right toward start"
                    title="Step back (toward start)"
                    onMouseDown={(e) => e.preventDefault()}
                    onClick={() => moveCaret('right')}
                    className="flex h-10 min-w-[42px] items-center justify-center rounded-xl border border-stone-200 bg-stone-50 text-stone-700 transition hover:bg-emerald-50 hover:text-[#064E3B] active:scale-95"
                  >
                    <ArrowRight className="h-4 w-4" />
                  </button>
                </div>
              </div>
            </section>

            {/* Universal Live Suggestions Bar */}
            <section aria-label="Live word suggestions" className="w-full">
              <div className="mb-1.5 flex items-center justify-between px-0.5 text-[11px] text-stone-500">
                <span>Live Suggestions</span>
                <span>
                  {suggestions.length > 0
                    ? 'Tap to insert'
                    : 'No matching suggestions'}
                </span>
              </div>
              {suggestions.length > 0 && (
                <div className="no-scrollbar flex gap-1.5 overflow-x-auto pb-1 lg:flex-wrap">
                  {suggestions.map((sug) => (
                    <button
                      key={`${sug.manglish}-${sug.arabi}-${sug.isLiveWord ? 'live' : 'lex'}`}
                      type="button"
                      onMouseDown={(e) => e.preventDefault()}
                      onClick={() => handleApplySuggestion(sug)}
                      className={`inline-flex min-h-[38px] shrink-0 items-center gap-2 rounded-full border px-3 py-1 transition active:scale-95 ${
                        sug.isLiveWord
                          ? 'border-amber-300 bg-amber-50 hover:bg-amber-100'
                          : sug.isContinuation
                            ? 'border-emerald-300 bg-emerald-50 hover:bg-emerald-100'
                            : 'border-stone-300 bg-white hover:bg-stone-50'
                      }`}
                    >
                      <span className="font-arabi text-lg leading-none font-semibold text-[#064E3B]">
                        {sug.arabi}
                      </span>
                      <span className="text-[11px] font-medium text-stone-500">
                        {sug.manglish}
                      </span>
                    </button>
                  ))}
                </div>
              )}
            </section>
          </div>

          {/* Right Column: Mode Tabs & Active Input Panel */}
          <div className="flex flex-col gap-3 lg:col-span-7">
            <nav
              aria-label="Input mode"
              className="grid grid-cols-4 gap-1 rounded-2xl border border-stone-200 bg-white p-1 shadow-xs"
            >
              {TABS.map((tab) => (
                <button
                  key={tab.id}
                  type="button"
                  onClick={() => handleTabChange(tab.id)}
                  className={`min-h-[42px] rounded-xl px-2 text-xs font-semibold transition whitespace-nowrap sm:text-sm ${
                    activeTab === tab.id
                      ? 'bg-[#064E3B] text-white shadow-xs'
                      : 'text-stone-600 hover:bg-stone-50 hover:text-stone-900'
                  }`}
                >
                  {tab.label}
                </button>
              ))}
            </nav>

            {activeTab === 'manglish' && (
              <section className="rounded-2xl border border-stone-200 bg-white p-3.5 shadow-xs">
                <div className="mb-2.5 flex items-center justify-between gap-2">
                  <span className="text-sm font-bold text-stone-900">
                    Type in Manglish
                  </span>
                  <button
                    type="button"
                    onClick={() => setShowGuide((v) => !v)}
                    className="inline-flex min-h-[34px] items-center gap-1.5 rounded-xl border border-stone-200 bg-stone-50 px-2.5 text-xs font-semibold text-stone-700 transition hover:bg-stone-100 whitespace-nowrap"
                  >
                    <BookOpen className="h-3.5 w-3.5" />
                    {showGuide ? 'Hide Guide' : 'Typing Guide'}
                  </button>
                </div>

                <textarea
                  rows={4}
                  value={manglishText}
                  onChange={(e) => handleManglishChange(e.target.value)}
                  placeholder="e.g. assalamu alaikum, ente naadu, keralam, ambalam, dukkham"
                  className="w-full resize-none rounded-xl border border-stone-200 bg-white px-3 py-2.5 text-sm text-stone-900 placeholder:text-stone-400 focus:border-[#064E3B] focus:ring-2 focus:ring-[#064E3B]/15 focus:outline-none"
                />

                <div className="mt-2.5 flex items-center justify-between gap-3 rounded-xl border border-amber-200 bg-amber-50 px-3 py-2.5">
                  <div className="min-w-0 flex-1">
                    <div className="text-[11px] font-semibold tracking-wide text-amber-800">
                      Malayalam Preview
                    </div>
                    <div
                      className={`mt-0.5 min-h-[22px] text-sm break-words ${
                        mlPreview ? 'text-stone-900' : 'text-stone-400'
                      }`}
                    >
                      {mlPreview || 'Live Malayalam preview'}
                    </div>
                  </div>
                  <button
                    type="button"
                    onClick={() =>
                      copyText(mlPreview, 'Copied Malayalam preview')
                    }
                    className="min-h-[34px] shrink-0 rounded-xl border border-amber-300 bg-white px-2.5 text-xs font-semibold text-amber-950 transition hover:bg-amber-100"
                  >
                    Copy
                  </button>
                </div>

                {showGuide && (
                  <div className="mt-2.5 rounded-xl border border-stone-200 bg-stone-50 p-3 font-mono text-[11px] leading-relaxed text-stone-700">
                    a/aa (അ/ആ) · i/ee (ഇ/ഈ) · u/oo (ഉ/ഊ) · e/E (എ/ഏ) · o/O
                    (ഒ/ഓ)
                    <br />
                    kh/gh/chh (ഖ/ഘ/ഛ) · T/D/N (ട/ഡ/ണ) · th/dh/bh (ത/ധ/ഭ)
                    <br />
                    ng/nj/zh (ങ/ഞ/ഴ) · sh/Sh (ശ/ഷ) · L/R/tt (ള/റ/റ്റ) · nt/ksh
                    (ന്റ/ക്ഷ) · H (ഃ)
                  </div>
                )}
              </section>
            )}

            {activeTab === 'malayalam' && (
              <section className="rounded-2xl border border-stone-200 bg-white p-3.5 shadow-xs">
                <div className="mb-2.5 flex items-center justify-between">
                  <span className="text-sm font-bold text-stone-900">
                    Type or Paste Malayalam
                  </span>
                  <span className="text-xs text-stone-500">
                    Live script conversion
                  </span>
                </div>
                <textarea
                  rows={6}
                  value={malayalamText}
                  onChange={(e) => handleMalayalamChange(e.target.value)}
                  placeholder="Type or paste Malayalam text here... ഉദാ: അസ്സലാമു അലൈക്കും, എന്റെ വീട്"
                  className="w-full resize-none rounded-xl border border-stone-200 bg-white px-3 py-2.5 text-base leading-relaxed text-stone-900 placeholder:text-stone-400 focus:border-[#064E3B] focus:ring-2 focus:ring-[#064E3B]/15 focus:outline-none"
                />
              </section>
            )}

            {activeTab === 'keyboard' && (
              <ArabiKeyboard
                arabicDigits={settings.arabicDigits}
                onInsert={handleInsertSmart}
                onBackspace={handleBackspaceSmart}
              />
            )}

            {activeTab === 'draw' && (
              <HandwritingPad
                onInsert={handleInsertSmart}
                onBackspace={handleBackspaceSmart}
              />
            )}
          </div>
        </div>
      </main>

      <SettingsModal
        open={settingsOpen}
        settings={settings}
        apkInfo={apkInfo}
        onRefreshApk={refreshApkStatus}
        onClose={() => setSettingsOpen(false)}
        onSave={handleSaveSettings}
      />

      {toastMessage && (
        <div
          role="status"
          className="fixed bottom-5 left-1/2 z-50 -translate-x-1/2 rounded-full bg-stone-900 px-4 py-2 text-xs font-medium text-white shadow-lg"
        >
          {toastMessage}
        </div>
      )}
    </div>
  );
}

export default App;
