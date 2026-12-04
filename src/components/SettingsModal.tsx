import { useEffect, useState } from 'react';
import {
  Download,
  ExternalLink,
  RefreshCw,
  Smartphone,
  X,
} from 'lucide-react';
import type { ApkReleaseInfo } from '../services/releaseService';

export interface StudioSettings {
  useFa: boolean;
  arabicDigits: boolean;
  fontSize: number;
}

interface SettingsModalProps {
  open: boolean;
  settings: StudioSettings;
  apkInfo: ApkReleaseInfo;
  onRefreshApk: () => void;
  onClose: () => void;
  onSave: (next: StudioSettings) => void;
}

export function SettingsModal({
  open,
  settings,
  apkInfo,
  onRefreshApk,
  onClose,
  onSave,
}: SettingsModalProps) {
  const [localFa, setLocalFa] = useState(settings.useFa);
  const [localDigits, setLocalDigits] = useState(settings.arabicDigits);
  const [localSize, setLocalSize] = useState(settings.fontSize);

  useEffect(() => {
    if (open) {
      setLocalFa(settings.useFa);
      setLocalDigits(settings.arabicDigits);
      setLocalSize(settings.fontSize);
    }
  }, [open, settings]);

  useEffect(() => {
    if (!open) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [open, onClose]);

  if (!open) return null;

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-black/45 p-4 backdrop-blur-xs"
      onClick={(e) => {
        if (e.target === e.currentTarget) onClose();
      }}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="settings-title"
        className="flex w-full max-w-md flex-col gap-4 rounded-2xl bg-white p-5 shadow-2xl"
      >
        <div className="flex items-center justify-between">
          <h2 id="settings-title" className="text-base font-bold text-stone-900">
            Studio Settings
          </h2>
          <button
            type="button"
            aria-label="Close settings"
            onClick={onClose}
            className="flex h-9 w-9 items-center justify-center rounded-xl border border-stone-200 text-stone-600 transition hover:bg-stone-100"
          >
            <X className="h-4 w-4" />
          </button>
        </div>

        <label className="flex cursor-pointer items-center justify-between gap-3 rounded-xl border border-stone-200 px-3.5 py-2.5">
          <div>
            <div className="text-sm font-medium text-stone-900">
              Use Arabic <span className="font-arabi text-lg font-bold">ف</span>{' '}
              for Pha (ഫ)
            </div>
            <div className="text-xs text-stone-500">
              Off uses traditional <span className="font-arabi">پھ</span>
            </div>
          </div>
          <input
            type="checkbox"
            checked={localFa}
            onChange={(e) => setLocalFa(e.target.checked)}
            className="h-5 w-5 accent-[#064E3B]"
          />
        </label>

        <label className="flex cursor-pointer items-center justify-between gap-3 rounded-xl border border-stone-200 px-3.5 py-2.5">
          <div>
            <div className="text-sm font-medium text-stone-900">
              Arabic-Indic Digits (٠-٩)
            </div>
            <div className="text-xs text-stone-500">
              Converts English &amp; Malayalam numbers
            </div>
          </div>
          <input
            type="checkbox"
            checked={localDigits}
            onChange={(e) => setLocalDigits(e.target.checked)}
            className="h-5 w-5 accent-[#064E3B]"
          />
        </label>

        <div className="flex items-center justify-between gap-3 rounded-xl border border-stone-200 px-3.5 py-2.5">
          <span className="text-sm font-medium text-stone-900">
            Output Font Size
          </span>
          <div className="flex items-center gap-2.5">
            <input
              type="range"
              min={22}
              max={48}
              value={localSize}
              onChange={(e) => setLocalSize(Number(e.target.value))}
              className="w-32 accent-[#064E3B]"
            />
            <span className="w-10 text-right font-mono text-xs font-medium text-stone-600 tabular-nums">
              {localSize}px
            </span>
          </div>
        </div>

        {/* Android APK Release Card with Fallback Status */}
        <div className="rounded-xl border border-amber-200 bg-amber-50 p-3.5">
          <div className="flex items-start justify-between gap-2">
            <div className="flex items-center gap-2">
              <Smartphone className="h-4 w-4 shrink-0 text-amber-800" />
              <div>
                <div className="text-sm font-bold text-amber-950">
                  Android App · v{apkInfo.version}
                </div>
                <div className="text-xs text-amber-800">
                  {apkInfo.status === 'checking'
                    ? 'Checking GitHub Releases...'
                    : apkInfo.status === 'available'
                      ? 'Direct native Android APK available'
                      : 'APK release not published on GitHub yet'}
                </div>
              </div>
            </div>

            <button
              type="button"
              onClick={onRefreshApk}
              aria-label="Check for APK release"
              className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg border border-amber-300 bg-white text-amber-900 transition hover:bg-amber-100"
            >
              <RefreshCw
                className={`h-3.5 w-3.5 ${
                  apkInfo.status === 'checking' ? 'animate-spin' : ''
                }`}
              />
            </button>
          </div>

          <p className="mt-2 text-xs leading-relaxed text-amber-900/90">
            {apkInfo.releaseNotes}
          </p>

          <div className="mt-3 flex flex-wrap items-center gap-2">
            {apkInfo.status === 'available' && apkInfo.apkUrl ? (
              <a
                href={apkInfo.apkUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex min-h-[38px] items-center gap-1.5 rounded-xl bg-amber-500 px-3.5 text-xs font-bold text-stone-950 transition hover:bg-amber-600 hover:text-white"
              >
                <Download className="h-3.5 w-3.5" />
                Download APK
              </a>
            ) : null}

            <a
              href={apkInfo.releasesPageUrl}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex min-h-[38px] items-center gap-1.5 rounded-xl border border-amber-300 bg-white px-3 text-xs font-semibold text-amber-950 transition hover:bg-amber-100"
            >
              <ExternalLink className="h-3.5 w-3.5" />
              GitHub Releases
            </a>
          </div>

          <p className="mt-2.5 text-[11px] leading-relaxed text-amber-900/80">
            Note: If updating from an older build (such as v2.1.6) shows
            &ldquo;package conflicts with an existing package&rdquo;, uninstall
            the old app once before installing this release.
          </p>
        </div>

        <div className="flex justify-end gap-2 pt-1">
          <button
            type="button"
            onClick={onClose}
            className="min-h-[40px] rounded-xl border border-stone-200 px-4 text-xs font-semibold text-stone-700 transition hover:bg-stone-50"
          >
            Cancel
          </button>
          <button
            type="button"
            onClick={() =>
              onSave({
                useFa: localFa,
                arabicDigits: localDigits,
                fontSize: localSize,
              })
            }
            className="min-h-[40px] rounded-xl bg-[#064E3B] px-5 text-xs font-semibold text-white transition hover:bg-[#047857]"
          >
            Save Settings
          </button>
        </div>
      </div>
    </div>
  );
}
