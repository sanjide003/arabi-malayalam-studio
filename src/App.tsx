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
import { SettingsModal } from './components/SettingsModal';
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
  APP_SHARE_URL,
  CURRENT_APP_VERSION,
  DIRECT_APK_DOWNLOAD_URL,
  fetchApkReleaseStatus,
  type ApkReleaseInfo,
} from './services/releaseService';

const USE_FA = false;
const ARABIC_DIGITS = true;
const OUTPUT_FONT_SIZE = 22;

function joinSplitDraft(
  before: string,
  converted: string,
  after: string,
): { text: string; caret: number } {
  if (!converted) {
    return { text: before + after, caret: before.length };
  }
  const needsLeftSpace =
    before.length > 0 && !/\s$/.test(before) && !/^\s/.test(converted);
  const left = needsLeftSpace ? `${before} ` : before;

  const needsRightSpace =
    after.length > 0 && !/\s$/.test(converted) && !/^\s/.test(after);
  const right = needsRightSpace ? ` ${after}` : after;

  return {
    text: left + converted + right,
    caret: left.length + converted.length,
  };
}

const TABS: ReadonlyArray<{ id: StudioTab; label: string }> = [
  { id: 'manglish', label: 'Manglish' },
  { id: 'malayalam', label: 'Malayalam' },
  { id: 'keyboard', label: 'Keyboard' },
];

const COMBINING_MARK_RE = /[\u064B-\u065F\u0670\u06D6-\u06ED\u0300-\u036F]/;
const LTR_CHAR_RE = /[A-Za-z0-9\u0660-\u0669\u06F0-\u06F9]/;

function firstNonEmptyRect(rects: DOMRectList): DOMRect | null {
  for (let i = 0; i < rects.length; i++) {
    const r = rects[i];
    if (r.height > 0 || r.width > 0) return r;
  }
  return rects.length > 0 ? rects[0] : null;
}

function lastNonEmptyRect(rects: DOMRectList): DOMRect | null {
  for (let i = rects.length - 1; i >= 0; i--) {
    const r = rects[i];
    if (r.height > 0 || r.width > 0) return r;
  }
  return rects.length > 0 ? rects[rects.length - 1] : null;
}

function findClusterStart(text: string, end: number): number {
  let start = Math.max(0, end - 1);
  while (start > 0 && COMBINING_MARK_RE.test(text[start])) {
    start -= 1;
  }
  if (
    start > 0 &&
    text.charCodeAt(start) >= 0xdc00 &&
    text.charCodeAt(start) <= 0xdfff &&
    text.charCodeAt(start - 1) >= 0xd800 &&
    text.charCodeAt(start - 1) <= 0xdbff
  ) {
    start -= 1;
  }
  return start;
}

function findClusterEnd(text: string, start: number): number {
  let end = Math.min(text.length, start + 1);
  if (
    start < text.length - 1 &&
    text.charCodeAt(start) >= 0xd800 &&
    text.charCodeAt(start) <= 0xdbff &&
    text.charCodeAt(start + 1) >= 0xdc00 &&
    text.charCodeAt(start + 1) <= 0xdfff
  ) {
    end = Math.min(text.length, start + 2);
  }
  while (end < text.length && COMBINING_MARK_RE.test(text[end])) {
    end += 1;
  }
  return end;
}

export function App() {
  const [activeTab, setActiveTab] = useState<StudioTab>('manglish');

  const [manglishText, setManglishText] = useState('');
  const [malayalamText, setMalayalamText] = useState('');
  const [draftAnchor, setDraftAnchor] = useState<{
    before: string;
    after: string;
  }>({ before: '', after: '' });
  const [arabiText, setArabiText] = useState('');
  const [mlPreview, setMlPreview] = useState('');
  const [caretPos, setCaretPos] = useState(0);
  const [outputFocused, setOutputFocused] = useState(false);
  const [caretRect, setCaretRect] = useState<{
    left: number;
    top: number;
    height: number;
    visible: boolean;
  }>({ left: 0, top: 8, height: 28, visible: false });
  const [showGuide, setShowGuide] = useState(false);

  const [settingsOpen, setSettingsOpen] = useState(false);
  const [toastMessage, setToastMessage] = useState('');
  const toastTimerRef = useRef<number | null>(null);

  const outputRef = useRef<HTMLTextAreaElement | null>(null);
  const manglishInputRef = useRef<HTMLTextAreaElement | null>(null);
  const malayalamInputRef = useRef<HTMLTextAreaElement | null>(null);
  const caretSyncRef = useRef<{ caretPos: number; arabiText: string }>({
    caretPos: 0,
    arabiText: '',
  });
  const selectionRef = useRef<{ start: number; end: number }>({
    start: 0,
    end: 0,
  });

  const [apkInfo, setApkInfo] = useState<ApkReleaseInfo>({
    status: 'checking',
    version: CURRENT_APP_VERSION,
    apkUrl: DIRECT_APK_DOWNLOAD_URL,
    releaseNotes: 'Checking latest release status...',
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

  const handleShareApp = useCallback(async () => {
    const shareData = {
      title: 'Arabi-Malayalam Studio',
      text: 'Write Arabi-Malayalam from Manglish, Malayalam, or Keyboard:',
      url: APP_SHARE_URL,
    };
    if (typeof navigator !== 'undefined' && typeof navigator.share === 'function') {
      try {
        await navigator.share(shareData);
        return;
      } catch (err) {
        if (err instanceof DOMException && err.name === 'AbortError') {
          return;
        }
      }
    }
    await copyText(APP_SHARE_URL, 'App link copied to clipboard');
  }, [copyText]);

  const syncOutputCaretVisuals = useCallback(
    (caret: number, nextText: string, shouldAutoScroll = true) => {
      requestAnimationFrame(() => {
        const el = outputRef.current;
        if (!el) return;

        const style = window.getComputedStyle(el);
        const paddingTop = parseFloat(style.paddingTop) || 6;
        const paddingRight = parseFloat(style.paddingRight) || 10;
        const paddingBottom = parseFloat(style.paddingBottom) || 6;
        const clampedCaret = Math.max(0, Math.min(caret, nextText.length));

        const mirror = document.createElement('div');
        mirror.style.position = 'fixed';
        mirror.style.visibility = 'hidden';
        mirror.style.pointerEvents = 'none';
        mirror.style.top = '0px';
        mirror.style.left = '0px';
        mirror.style.boxSizing = 'border-box';
        mirror.style.width = `${el.clientWidth}px`;
        mirror.style.border = '0px solid transparent';
        mirror.style.paddingTop = style.paddingTop;
        mirror.style.paddingRight = style.paddingRight;
        mirror.style.paddingBottom = style.paddingBottom;
        mirror.style.paddingLeft = style.paddingLeft;
        mirror.style.fontFamily = style.fontFamily;
        mirror.style.fontSize = style.fontSize;
        mirror.style.fontWeight = style.fontWeight;
        mirror.style.fontStyle = style.fontStyle;
        mirror.style.fontKerning = style.fontKerning;
        mirror.style.fontVariantLigatures = style.fontVariantLigatures;
        mirror.style.lineHeight = style.lineHeight;
        mirror.style.letterSpacing = style.letterSpacing;
        mirror.style.wordSpacing = style.wordSpacing;
        mirror.style.direction = 'rtl';
        mirror.style.textAlign = 'right';
        mirror.style.whiteSpace = 'pre-wrap';
        mirror.style.overflowWrap = style.overflowWrap || 'break-word';
        mirror.style.wordBreak = style.wordBreak || 'normal';

        const isEmptyText = nextText.length === 0;
        const isOnEmptyLine =
          !isEmptyText &&
          ((clampedCaret === 0 && nextText[0] === '\n') ||
            (clampedCaret > 0 &&
              nextText[clampedCaret - 1] === '\n' &&
              (clampedCaret === nextText.length ||
                nextText[clampedCaret] === '\n')));
        const isAfterTrailingSpace =
          !isEmptyText &&
          clampedCaret === nextText.length &&
          /[^\S\n]$/.test(nextText);

        let displayText = nextText;
        let caretTargetOffset = clampedCaret;

        if (isEmptyText) {
          displayText = '\u200b';
          caretTargetOffset = 0;
        } else if (isOnEmptyLine) {
          displayText =
            nextText.slice(0, clampedCaret) +
            '\u200b' +
            nextText.slice(clampedCaret);
        } else if (/[\s\n]$/.test(nextText)) {
          displayText = `${nextText}\u200b`;
        }

        const textNode = document.createTextNode(displayText);
        mirror.appendChild(textNode);
        document.body.appendChild(mirror);

        const mirrorRect = mirror.getBoundingClientRect();
        const range = document.createRange();
        let rawLeft = Math.max(0, el.clientWidth - paddingRight);
        let rawTop = paddingTop;
        let lineHeight =
          parseFloat(style.lineHeight) || OUTPUT_FONT_SIZE * 1.5;

        if (isEmptyText || isOnEmptyLine || isAfterTrailingSpace) {
          range.setStart(textNode, caretTargetOffset);
          range.setEnd(textNode, caretTargetOffset + 1);
          const rect =
            firstNonEmptyRect(range.getClientRects()) ||
            range.getBoundingClientRect();
          if (rect && rect.height > 0) {
            rawLeft = rect.right - mirrorRect.left;
            rawTop = rect.top - mirrorRect.top;
            lineHeight = rect.height;
          }
        } else if (
          clampedCaret < nextText.length &&
          (clampedCaret === 0 ||
            nextText[clampedCaret - 1] === '\n' ||
            (nextText[clampedCaret - 1] === ' ' &&
              nextText[clampedCaret] !== ' '))
        ) {
          const clusterEnd = findClusterEnd(nextText, clampedCaret);
          range.setStart(textNode, clampedCaret);
          range.setEnd(textNode, clusterEnd);
          const rect =
            firstNonEmptyRect(range.getClientRects()) ||
            range.getBoundingClientRect();
          if (rect && rect.height > 0) {
            const isLtr = LTR_CHAR_RE.test(nextText[clampedCaret]);
            rawLeft = (isLtr ? rect.left : rect.right) - mirrorRect.left;
            rawTop = rect.top - mirrorRect.top;
            lineHeight = rect.height;
          }
        } else if (
          clampedCaret < nextText.length &&
          COMBINING_MARK_RE.test(nextText[clampedCaret])
        ) {
          const clusterStart = findClusterStart(nextText, clampedCaret);
          const clusterEnd = findClusterEnd(nextText, clusterStart);
          range.setStart(textNode, clusterStart);
          range.setEnd(textNode, clusterEnd);
          const clusterRect =
            lastNonEmptyRect(range.getClientRects()) ||
            range.getBoundingClientRect();
          if (clusterRect && clusterRect.height > 0) {
            const isLtr = LTR_CHAR_RE.test(nextText[clusterStart]);
            rawLeft =
              (isLtr ? clusterRect.right : clusterRect.left) -
              mirrorRect.left;
            rawTop = clusterRect.top - mirrorRect.top;
            lineHeight = clusterRect.height;
          }
        } else if (clampedCaret > 0) {
          const clusterStart = findClusterStart(nextText, clampedCaret);
          range.setStart(textNode, clusterStart);
          range.setEnd(textNode, clampedCaret);
          const rect =
            lastNonEmptyRect(range.getClientRects()) ||
            range.getBoundingClientRect();
          if (rect && rect.height > 0) {
            const isLtr = LTR_CHAR_RE.test(nextText[clusterStart]);
            rawLeft = (isLtr ? rect.right : rect.left) - mirrorRect.left;
            rawTop = rect.top - mirrorRect.top;
            lineHeight = rect.height;
          }
        }

        document.body.removeChild(mirror);

        const caretHeight = Math.max(
          20,
          Math.round(lineHeight * 0.86 || OUTPUT_FONT_SIZE * 1.25),
        );

        if (shouldAutoScroll) {
          if (clampedCaret >= nextText.length) {
            el.scrollTop = el.scrollHeight;
          } else if (rawTop < el.scrollTop + paddingTop) {
            el.scrollTop = Math.max(0, rawTop - paddingTop);
          } else if (
            rawTop + lineHeight >
            el.scrollTop + el.clientHeight - paddingBottom
          ) {
            el.scrollTop = Math.max(
              0,
              rawTop + lineHeight - el.clientHeight + paddingBottom,
            );
          }
        }

        const clientLeft = el.clientLeft || 1;
        const clientTop = el.clientTop || 1;
        const top =
          clientTop +
          rawTop +
          Math.max(0, (lineHeight - caretHeight) / 2) -
          el.scrollTop;
        const left = Math.max(
          clientLeft + 4,
          Math.min(clientLeft + el.clientWidth - 4, clientLeft + rawLeft),
        );
        const visible =
          top + caretHeight > clientTop + 2 &&
          top < clientTop + el.clientHeight - 2;

        setCaretRect({ left, top, height: caretHeight, visible });
      });
    },
    [],
  );

  useEffect(() => {
    caretSyncRef.current = { caretPos, arabiText };
    syncOutputCaretVisuals(caretPos, arabiText, true);
  }, [arabiText, caretPos, syncOutputCaretVisuals]);

  useEffect(() => {
    const el = outputRef.current;
    if (!el) return;
    const resync = () => {
      const { caretPos: c, arabiText: t } = caretSyncRef.current;
      syncOutputCaretVisuals(c, t, false);
    };
    const ro =
      typeof ResizeObserver !== 'undefined' ? new ResizeObserver(resync) : null;
    ro?.observe(el);
    let cancelled = false;
    document.fonts?.ready.then(() => {
      if (!cancelled) resync();
    });
    return () => {
      cancelled = true;
      ro?.disconnect();
    };
  }, [syncOutputCaretVisuals]);

  const syncCaretFromOutput = () => {
    const el = outputRef.current;
    if (!el) return;
    const start = el.selectionStart ?? arabiText.length;
    const end = el.selectionEnd ?? arabiText.length;
    selectionRef.current = { start, end };
    setCaretPos(start);
    if (
      activeTab !== 'keyboard' &&
      start === end &&
      document.activeElement === el
    ) {
      setDraftAnchor({
        before: arabiText.slice(0, start),
        after: arabiText.slice(start),
      });
    }
  };

  const handleOutputClick = () => {
    const el = outputRef.current;
    if (!el) return;
    const start = el.selectionStart ?? arabiText.length;
    const end = el.selectionEnd ?? arabiText.length;
    selectionRef.current = { start, end };
    setCaretPos(start);
    syncOutputCaretVisuals(start, arabiText, false);

    if (activeTab !== 'keyboard' && start === end) {
      setDraftAnchor({
        before: arabiText.slice(0, start),
        after: arabiText.slice(start),
      });
      setManglishText('');
      setMalayalamText('');
      setMlPreview('');
      if (activeTab === 'manglish') {
        manglishInputRef.current?.focus();
      } else if (activeTab === 'malayalam') {
        malayalamInputRef.current?.focus();
      }
    }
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

    if (activeTab === 'keyboard') {
      applySelectionToOutput(nextPos, true);
    } else {
      setDraftAnchor({
        before: arabiText.slice(0, nextPos),
        after: arabiText.slice(nextPos),
      });
      setManglishText('');
      setMalayalamText('');
      setMlPreview('');
      applySelectionToOutput(nextPos, false);
    }
  };

  const handleManglishChange = (
    next: string,
    anchorOverride?: { before: string; after: string },
  ) => {
    const anchor = anchorOverride ?? draftAnchor;
    setManglishText(next);
    const ml = manglishToMalayalam(next);
    setMlPreview(ml);
    const converted = malayalamToArabi(ml, {
      useFa: USE_FA,
      arabicDigits: ARABIC_DIGITS,
    });
    const res = joinSplitDraft(anchor.before, converted, anchor.after);
    setArabiText(res.text);
    selectionRef.current = { start: res.caret, end: res.caret };
    setCaretPos(res.caret);
  };

  const handleMalayalamChange = (
    next: string,
    anchorOverride?: { before: string; after: string },
  ) => {
    const anchor = anchorOverride ?? draftAnchor;
    setMalayalamText(next);
    const converted = malayalamToArabi(next, {
      useFa: USE_FA,
      arabicDigits: ARABIC_DIGITS,
    });
    const res = joinSplitDraft(anchor.before, converted, anchor.after);
    setArabiText(res.text);
    selectionRef.current = { start: res.caret, end: res.caret };
    setCaretPos(res.caret);
  };

  const handleTabChange = (nextTab: StudioTab) => {
    if (nextTab === activeTab) return;
    const safePos = Math.min(
      Math.max(selectionRef.current.start, 0),
      arabiText.length,
    );
    setDraftAnchor({
      before: arabiText.slice(0, safePos),
      after: arabiText.slice(safePos),
    });
    setManglishText('');
    setMalayalamText('');
    setMlPreview('');
    setActiveTab(nextTab);
    selectionRef.current = { start: safePos, end: safePos };
    setCaretPos(safePos);
  };

  const handleInsertSmart = (char: string) => {
    const { start, end } = selectionRef.current;
    const safeStart = Math.min(start, arabiText.length);
    const safeEnd = Math.min(end, arabiText.length);
    const res = smartInsert(arabiText, safeStart, safeEnd, char);
    setArabiText(res.text);
    setDraftAnchor({
      before: res.text.slice(0, res.caret),
      after: res.text.slice(res.caret),
    });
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
    setDraftAnchor({
      before: res.text.slice(0, res.caret),
      after: res.text.slice(res.caret),
    });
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
    setDraftAnchor({ before: '', after: '' });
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
        useFa: USE_FA,
        arabicDigits: ARABIC_DIGITS,
      }),
    [arabiText, manglishText, malayalamText, activeTab],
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

    const safePos = Math.min(
      Math.max(selectionRef.current.start, 0),
      arabiText.length,
    );
    const beforeCaret = arabiText.slice(0, safePos);
    const afterCaret = arabiText.slice(safePos);
    const baseBefore =
      sug.isContinuation || !beforeCaret || /\s$/.test(beforeCaret)
        ? beforeCaret
        : beforeCaret.replace(/\S+$/, '');
    const res = joinSplitDraft(baseBefore, `${sug.arabi} `, afterCaret);
    setArabiText(res.text);
    setDraftAnchor({
      before: res.text.slice(0, res.caret),
      after: res.text.slice(res.caret),
    });
    applySelectionToOutput(res.caret);
  };

  const wordCount = arabiText.trim()
    ? arabiText.trim().split(/\s+/).length
    : 0;

  return (
    <div className="flex min-h-dvh flex-col bg-[#F6F5F0] text-stone-900">
      {/* Compact Sticky Emerald Header */}
      <header className="sticky top-0 z-30 bg-[#064E3B] text-white shadow-md">
        <div className="mx-auto flex max-w-6xl items-center justify-between gap-4 px-3.5 py-2 sm:px-5">
          <div className="flex min-w-0 items-center gap-2.5">
            <div className="flex h-9 w-9 shrink-0 items-center justify-center overflow-hidden rounded-xl border border-sky-300/40 bg-[#023B68] shadow-xs">
              <img
                src="/app-icon.png"
                alt="Arabi-Malayalam Studio logo"
                className="h-full w-full object-cover"
              />
            </div>
            <h1 className="truncate text-base font-bold tracking-tight whitespace-nowrap sm:text-lg">
              Arabi-Malayalam Studio
            </h1>
          </div>

          <div className="flex shrink-0 items-center gap-2">
            <a
              href={apkInfo.apkUrl || DIRECT_APK_DOWNLOAD_URL}
              download="arabi-malayalam-studio.apk"
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex min-h-[38px] items-center gap-1.5 rounded-xl bg-amber-400 px-3 text-xs font-bold text-stone-950 transition hover:bg-amber-300 whitespace-nowrap"
            >
              <Download className="h-3.5 w-3.5" />
              {apkInfo.status === 'available' ? `APK v${apkInfo.version}` : 'APK'}
            </a>

            <button
              type="button"
              aria-label="Check app updates"
              onClick={() => setSettingsOpen(true)}
              className="flex min-h-[38px] min-w-[38px] items-center justify-center rounded-xl border border-white/20 bg-white/10 text-white transition hover:bg-white/20"
            >
              <SlidersHorizontal className="h-4 w-4" />
            </button>
          </div>
        </div>
      </header>

      {/* Main Responsive Studio Workspace */}
      <main className="mx-auto w-full max-w-6xl flex-1 px-3 py-2.5 sm:px-5 sm:py-4">
        <div className="grid grid-cols-1 gap-2.5 lg:grid-cols-12 lg:items-start lg:gap-5">
          {/* Left Column: Compact Output + Universal Live Suggestions */}
          <div className="flex flex-col gap-2.5 lg:sticky lg:top-[68px] lg:col-span-5">
            <section className="rounded-2xl border border-stone-200 bg-white p-2.5 shadow-xs">
              <div className="flex items-center justify-between gap-2">
                <div className="flex items-center gap-2">
                  <span className="text-xs font-bold text-[#064E3B]">
                    Output
                  </span>
                  <span className="text-[11px] text-stone-500 tabular-nums">
                    {wordCount} words · {arabiText.length} chars
                  </span>
                </div>

                <div className="flex items-center gap-1.5">
                  <button
                    type="button"
                    onClick={() => copyText(arabiText, 'Copied to clipboard')}
                    className="inline-flex min-h-[32px] items-center gap-1 rounded-lg bg-[#064E3B] px-2.5 text-xs font-semibold text-white transition hover:bg-[#047857] active:scale-95 whitespace-nowrap"
                  >
                    <Copy className="h-3.5 w-3.5" />
                    Copy
                  </button>
                  <button
                    type="button"
                    onClick={handleClearAll}
                    className="inline-flex min-h-[32px] items-center gap-1 rounded-lg border border-stone-200 bg-white px-2 text-xs font-semibold text-stone-700 transition hover:bg-stone-50 active:scale-95 whitespace-nowrap"
                  >
                    <Trash2 className="h-3.5 w-3.5" />
                    Clear
                  </button>
                </div>
              </div>

              <div className="relative mt-1.5">
                <textarea
                  ref={outputRef}
                  dir="rtl"
                  rows={2}
                  readOnly={activeTab !== 'keyboard'}
                  inputMode={activeTab === 'keyboard' ? 'none' : undefined}
                  value={arabiText}
                  onFocus={() => setOutputFocused(true)}
                  onBlur={() => {
                    setOutputFocused(false);
                    const { caretPos: c, arabiText: t } = caretSyncRef.current;
                    syncOutputCaretVisuals(c, t, false);
                  }}
                  onScroll={() =>
                    syncOutputCaretVisuals(caretPos, arabiText, false)
                  }
                  onChange={(e) => {
                    const nextVal = e.target.value;
                    const nextCaret = e.target.selectionStart ?? nextVal.length;
                    setArabiText(nextVal);
                    setDraftAnchor({
                      before: nextVal.slice(0, nextCaret),
                      after: nextVal.slice(nextCaret),
                    });
                    if (activeTab === 'manglish') {
                      setManglishText('');
                      setMlPreview('');
                    } else if (activeTab === 'malayalam') {
                      setMalayalamText('');
                    }
                    selectionRef.current = { start: nextCaret, end: nextCaret };
                    setCaretPos(nextCaret);
                  }}
                  onSelect={syncCaretFromOutput}
                  onClick={handleOutputClick}
                  onKeyUp={syncCaretFromOutput}
                  placeholder="Arabi-Malayalam output appears here..."
                  style={{ fontSize: `${OUTPUT_FONT_SIZE}px` }}
                  className="font-arabi block w-full resize-none rounded-xl border border-emerald-200 bg-[#F0FDF4] px-2.5 py-1.5 text-right leading-[1.6] text-stone-900 placeholder:text-left placeholder:font-sans placeholder:text-xs placeholder:text-stone-400 focus:border-[#064E3B] focus:ring-2 focus:ring-[#064E3B]/15 focus:outline-none"
                />

                {!outputFocused && caretRect.visible && (
                  <div
                    aria-hidden="true"
                    className="pointer-events-none absolute inset-0 overflow-hidden rounded-xl"
                  >
                    <span
                      className="animate-caret-blink absolute w-[2px] rounded-full bg-[#064E3B]"
                      style={{
                        left: `${caretRect.left}px`,
                        top: `${caretRect.top}px`,
                        height: `${caretRect.height}px`,
                      }}
                    />
                  </div>
                )}
              </div>

              {/* 4-Way Cursor Navigation Bar */}
              <div className="mt-1.5 flex items-center justify-between gap-2 border-t border-stone-100 pt-1.5">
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
                    className="flex h-9 min-w-[40px] items-center justify-center rounded-lg border border-stone-200 bg-stone-50 text-stone-700 transition hover:bg-emerald-50 hover:text-[#064E3B] active:scale-95"
                  >
                    <ArrowLeft className="h-4 w-4" />
                  </button>
                  <button
                    type="button"
                    aria-label="Move cursor up a line"
                    title="Previous line"
                    onMouseDown={(e) => e.preventDefault()}
                    onClick={() => moveCaret('up')}
                    className="flex h-9 min-w-[40px] items-center justify-center rounded-lg border border-stone-200 bg-stone-50 text-stone-700 transition hover:bg-emerald-50 hover:text-[#064E3B] active:scale-95"
                  >
                    <ArrowUp className="h-4 w-4" />
                  </button>
                  <button
                    type="button"
                    aria-label="Move cursor down a line"
                    title="Next line"
                    onMouseDown={(e) => e.preventDefault()}
                    onClick={() => moveCaret('down')}
                    className="flex h-9 min-w-[40px] items-center justify-center rounded-lg border border-stone-200 bg-stone-50 text-stone-700 transition hover:bg-emerald-50 hover:text-[#064E3B] active:scale-95"
                  >
                    <ArrowDown className="h-4 w-4" />
                  </button>
                  <button
                    type="button"
                    aria-label="Move cursor right toward start"
                    title="Step back (toward start)"
                    onMouseDown={(e) => e.preventDefault()}
                    onClick={() => moveCaret('right')}
                    className="flex h-9 min-w-[40px] items-center justify-center rounded-lg border border-stone-200 bg-stone-50 text-stone-700 transition hover:bg-emerald-50 hover:text-[#064E3B] active:scale-95"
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
              className="grid grid-cols-3 gap-1 rounded-2xl border border-stone-200 bg-white p-1 shadow-xs"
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
                  ref={manglishInputRef}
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
                  ref={malayalamInputRef}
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
                arabicDigits={ARABIC_DIGITS}
                onInsert={handleInsertSmart}
                onBackspace={handleBackspaceSmart}
              />
            )}
          </div>
        </div>
      </main>

      <SettingsModal
        open={settingsOpen}
        apkInfo={apkInfo}
        onRefreshApk={refreshApkStatus}
        onShareApp={handleShareApp}
        onClose={() => setSettingsOpen(false)}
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
