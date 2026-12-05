# VovôFácil

Ultra-simple Android app for older adults: huge buttons, Brazilian Portuguese,
no account. Emergency call, daily “I’m fine” check-in, medicine reminders,
and up to five family phones. Everything stays on the device.

The name **VovôFácil** and the id `com.souzacode.vovofacil` are provisional.
Change them in the three places listed in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
before any Play listing. Store graphics and the release app bundle are
intentionally not in this change.

## Run

```bash
flutter pub get
flutter run
```

`minSdk` 24, `targetSdk` 36, `compileSdk` 37. Version `1.0.0+1`
(versionName 1.0.0, versionCode 1) lives in `pubspec.yaml`.

```bash
flutter analyze
flutter test
```

## Rename

1. `lib/app_config.dart` — `appName` and `tagline`.
2. `android/app/src/main/res/values/strings.xml` — `app_name` (same text).
3. `android/app/build.gradle.kts` — the single line `val appApplicationId = "..."`.
4. This README, `docs/privacy-policy.html`, and `store/listing-pt-BR.md`.

## Signing

The upload key is not in git. `android/key.properties` and `*.jks` are ignored.

`android/key.properties`, store file path relative to `android/app/`:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=upload-keystore.jks
```

When that file exists, `flutter build appbundle --release` signs with it.
When it does not, release builds use the debug key so a developer can still
run the app.

Generate a new upload key only if you do not already have one (RSA 2048,
alias `upload`, validity at least 10000 days). Losing this key means you
cannot update the Play listing.

Do not build the release bundle until the final name and application id are set.

## Privacy policy on GitHub Pages

`docs/privacy-policy.html` is written to be hosted as a static page.
In the GitHub repo: Settings → Pages → Deploy from a branch → branch `main`
(or the default branch) → folder `/docs`.

For this repository the public URL will be:

`https://admsouzacode-ops.github.io/vovofacil/privacy-policy.html`

Use that URL in the Play Console. This repo cannot turn Pages on by itself.

## What v1 deliberately skips

No backend, ads, or analytics. No `CALL_PHONE`, `SEND_SMS`, contacts, or
location. No microphone: speech-to-text would send audio to Google’s
recognizer and would spoil a “no data shared” Data safety form. Text-to-speech
uses the on-device Android engine. Medicine alarms are inexact.

A later version can add a Dokploy backend and FCM so family members hear
about a missed check-in without the person having to tap share. That needs a
new privacy policy and a new Data safety declaration. See
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
