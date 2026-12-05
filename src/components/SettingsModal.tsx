import { useEffect } from 'react';
import { Download, RefreshCw, Share2, X } from 'lucide-react';
import {
  CURRENT_APP_VERSION,
  DIRECT_APK_DOWNLOAD_URL,
  type ApkReleaseInfo,
} from '../services/releaseService';

interface SettingsModalProps {
  open: boolean;
  apkInfo: ApkReleaseInfo;
  onRefreshApk: () => void;
  onShareApp: () => void;
  onClose: () => void;
}

export function SettingsModal({
  open,
  apkInfo,
  onRefreshApk,
  onShareApp,
  onClose,
}: SettingsModalProps) {
  useEffect(() => {
    if (!open) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [open, onClose]);

  if (!open) return null;

  const isChecking = apkInfo.status === 'checking';
  const hasDetectedVersion = apkInfo.status === 'available';
  const downloadUrl = apkInfo.apkUrl || DIRECT_APK_DOWNLOAD_URL;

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
        aria-labelledby="updates-title"
        className="flex w-full max-w-sm flex-col gap-4 rounded-2xl bg-white p-5 shadow-2xl"
      >
        <div className="flex items-start justify-between gap-3">
          <div className="flex items-center gap-3">
            <div className="flex h-12 w-12 shrink-0 items-center justify-center overflow-hidden rounded-2xl border border-sky-200 bg-[#023B68] shadow-xs">
              <img
                src="/app-icon.png"
                alt="Arabi-Malayalam Studio logo"
                className="h-full w-full object-cover"
              />
            </div>
            <div>
              <h2
                id="updates-title"
                className="text-base font-bold text-stone-900"
              >
                App Updates
              </h2>
              <p className="text-xs font-medium text-stone-500 tabular-nums">
                Arabi-Malayalam Studio · v{CURRENT_APP_VERSION}
              </p>
            </div>
          </div>

          <button
            type="button"
            aria-label="Close updates dialog"
            onClick={onClose}
            className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl border border-stone-200 text-stone-600 transition hover:bg-stone-100"
          >
            <X className="h-4 w-4" />
          </button>
        </div>

        <div className="rounded-xl border border-emerald-200 bg-[#F0FDF4] p-3.5">
          <div className="flex items-center justify-between gap-2">
            <span className="text-xs font-bold text-[#064E3B] tabular-nums">
              {isChecking
                ? 'Checking latest release...'
                : hasDetectedVersion
                  ? `Latest Version v${apkInfo.version}`
                  : 'Direct Android APK'}
            </span>

            <button
              type="button"
              onClick={onRefreshApk}
              disabled={isChecking}
              aria-label="Check for updates"
              className="inline-flex h-8 items-center gap-1.5 rounded-lg border border-emerald-300 bg-white px-2.5 text-xs font-semibold text-[#064E3B] transition hover:bg-emerald-50 disabled:opacity-50"
            >
              <RefreshCw
                className={`h-3.5 w-3.5 ${isChecking ? 'animate-spin' : ''}`}
              />
              Check
            </button>
          </div>

          <p className="mt-2 text-xs leading-relaxed text-stone-600">
            {isChecking
              ? 'Checking the latest Android package...'
              : hasDetectedVersion
                ? `Version ${apkInfo.version} is ready for direct Android APK download.`
                : 'Download the latest Android APK directly or share this studio.'}
          </p>
        </div>

        <div className="flex flex-wrap items-center justify-end gap-2">
          <button
            type="button"
            onClick={onShareApp}
            className="inline-flex min-h-[40px] items-center gap-1.5 rounded-xl border border-emerald-200 bg-white px-3.5 text-xs font-semibold text-[#064E3B] transition hover:bg-emerald-50 whitespace-nowrap"
          >
            <Share2 className="h-3.5 w-3.5" />
            Share App
          </button>

          <a
            href={downloadUrl}
            download="arabi-malayalam-studio.apk"
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex min-h-[40px] items-center gap-1.5 rounded-xl bg-[#064E3B] px-4 text-xs font-semibold text-white transition hover:bg-[#047857] whitespace-nowrap"
          >
            <Download className="h-3.5 w-3.5" />
            {hasDetectedVersion ? `Download v${apkInfo.version}` : 'Download APK'}
          </a>
        </div>
      </div>
    </div>
  );
}
