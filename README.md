# Alô de Casa

Ultra-simple Android app for older adults: huge buttons, Brazilian Portuguese,
no account. Emergency call, daily “I’m fine” check-in, medicine reminders,
and up to five family phones. Everything stays on the device.

Launcher name: **Alô de Casa**. Play Store title: **Alô de Casa - Cuidado e SOS**.
Application id: `br.com.souzacode.alodecasa`. The GitHub repo stays `vovofacil`.

## Run

```bash
flutter pub get
flutter run
```

`minSdk` 24, `targetSdk` 36, `compileSdk` 37. Version `1.0.1+2`
(versionName 1.0.1, versionCode 2) lives in `pubspec.yaml`.

```bash
flutter analyze
flutter test
```

Release, when `android/key.properties` is present:

```bash
flutter build appbundle --release
flutter build apk --release
```

## Where the brand lives

1. `lib/app_config.dart` — `appName`, `tagline`, `storeTitle`.
2. `android/app/src/main/res/values/strings.xml` — `app_name` (same as `appName`).
3. `android/app/build.gradle.kts` — the single line `val appApplicationId = "..."`.
4. `MainActivity` package `br.com.souzacode.alodecasa` (must match the namespace).
5. This README, `docs/privacy-policy.html`, and `store/listing-pt-BR.md`.

## Signing

The upload key is not in git. `android/key.properties` and `*.jks` are ignored.
Alias `upload`, RSA 2048. PKCS12 uses the same password for the store and the
key. Keep this key: a new one cannot update the Play app.

`android/key.properties`, store file path relative to `android/app/`:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=upload-keystore.jks
```

When that file exists, release builds sign with it. When it does not, release
falls back to the debug key so a developer can still run the app.

## Privacy policy on GitHub Pages

`docs/privacy-policy.html` is the page to host. Settings → Pages → Deploy from
a branch → `main` → folder `/docs`.

`https://admsouzacode-ops.github.io/vovofacil/privacy-policy.html`

Use that URL in the Play Console.

## What v1 deliberately skips

No backend, ads, or analytics. No `CALL_PHONE`, `SEND_SMS`, contacts, or
location. No microphone. Text-to-speech uses the on-device Android engine.
Medicine alarms are inexact.

A later version can add a Dokploy backend and FCM so family members hear
about a missed check-in without the person having to tap share. That needs a
new privacy policy and a new Data safety declaration. See
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
