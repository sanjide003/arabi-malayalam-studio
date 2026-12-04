export const APP_REPO = 'sanjide003/arabi-malayalam-studio';
export const CURRENT_APP_VERSION = '2.1.0';

export type ApkStatus = 'checking' | 'available' | 'unavailable';

export interface ApkReleaseInfo {
  status: ApkStatus;
  version: string;
  apkUrl: string;
  releasesPageUrl: string;
  releaseNotes: string;
}

const RELEASES_PAGE_URL = `https://github.com/${APP_REPO}/releases`;
const VERSION_JSON_URL = `https://github.com/${APP_REPO}/releases/latest/download/version.json`;
const GITHUB_API_LATEST_URL = `https://api.github.com/repos/${APP_REPO}/releases/latest`;

export async function fetchApkReleaseStatus(): Promise<ApkReleaseInfo> {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 7000);

  try {
    const res = await fetch(VERSION_JSON_URL, {
      signal: controller.signal,
      cache: 'no-store',
    });

    if (res.ok) {
      const data = (await res.json()) as {
        version?: string;
        apkUrl?: string;
        releaseNotes?: string;
      };
      if (data.apkUrl) {
        return {
          status: 'available',
          version: data.version ?? CURRENT_APP_VERSION,
          apkUrl: data.apkUrl,
          releasesPageUrl: RELEASES_PAGE_URL,
          releaseNotes:
            data.releaseNotes ?? 'Direct native Android APK ready for download.',
        };
      }
    }
  } catch {
    // Fall through to GitHub Releases API check
  }

  try {
    const apiRes = await fetch(GITHUB_API_LATEST_URL, {
      signal: controller.signal,
      headers: { Accept: 'application/vnd.github+json' },
    });

    if (apiRes.ok) {
      const rel = (await apiRes.json()) as {
        tag_name?: string;
        html_url?: string;
        body?: string;
        assets?: Array<{ name?: string; browser_download_url?: string }>;
      };
      const apkAsset =
        rel.assets?.find(
          (a) => a.name?.toLowerCase() === 'arabi-malayalam-studio.apk',
        ) ?? rel.assets?.find((a) => a.name?.toLowerCase().endsWith('.apk'));
      if (apkAsset?.browser_download_url) {
        return {
          status: 'available',
          version: (rel.tag_name ?? CURRENT_APP_VERSION).replace(/^v/i, ''),
          apkUrl: apkAsset.browser_download_url,
          releasesPageUrl: rel.html_url ?? RELEASES_PAGE_URL,
          releaseNotes:
            rel.body?.trim() || 'Direct native Android APK ready for download.',
        };
      }
    }
  } catch {
    // Fall through to safe fallback
  } finally {
    clearTimeout(timer);
  }

  return {
    status: 'unavailable',
    version: CURRENT_APP_VERSION,
    apkUrl: '',
    releasesPageUrl: RELEASES_PAGE_URL,
    releaseNotes:
      'No published APK release was found yet on GitHub. You can open the Releases page or trigger the Android APK workflow.',
  };
}
