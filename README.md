# Arabi-Malayalam Studio

A React + Vite + TypeScript web application (with synced Flutter Android/Web sources) for converting Manglish and Malayalam text into Arabi-Malayalam (Ponnani) script, featuring a 9-column on-screen keyboard, full-word RTL handwriting recognition, strict live suggestions, and GitHub Releases Android APK integration.

## Development

```bash
npm install
npm run dev
```

## Production Build & Vercel Deployment

```bash
npm run build
```

Vercel is configured via `vercel.json` to build with `npm run build` and serve `dist/`.

## Android APK Signing (GitHub Actions)

`.github/workflows/build-android-apk.yml` caches the fallback signing keystore across runs and optionally uses permanent release signing when these Repository Secrets are configured:

- `ANDROID_KEYSTORE_BASE64` — Base64-encoded `.jks` keystore (`base64 -w0 release-keystore.jks`)
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

Configuring these four secrets guarantees that APK updates never hit Android's *"App not installed as package conflicts with an existing package"* signature mismatch error even after GitHub cache expiration.
