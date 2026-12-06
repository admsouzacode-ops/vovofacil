# Architecture

Product name: **Alô de Casa**. Play Store title: **Alô de Casa - Cuidado e SOS**.
Application id: `br.com.souzacode.alodecasa`. The GitHub repository stays
`vovofacil`, and the Dart package name stays `vovofacil` (not shown to users).

## What this version is

An Android-only Flutter app (Flutter 3.50, Dart 3.14) for older adults who
want a few very large buttons. There is no account, no backend, no ads, and
no analytics. Every piece of user data stays in `SharedPreferences` on the
device (`app_state_v1`).

iOS can follow later because the UI and storage are Flutter. The Android
project is the only platform scaffolded in this MVP.

## Brand and package id

| What | Where to change it |
| --- | --- |
| Display name and tagline | `lib/app_config.dart` (`appName`, `tagline`) |
| Launcher label | `android/app/src/main/res/values/strings.xml` (`app_name`) |
| Play Store title | `lib/app_config.dart` (`storeTitle`) and `store/listing-pt-BR.md` |
| Play application id | the single `appApplicationId` assignment in `android/app/build.gradle.kts` |

`namespace` and `applicationId` both read that one value. `MainActivity` lives
in `android/app/src/main/kotlin/br/com/souzacode/alodecasa/` with
`package br.com.souzacode.alodecasa`, because the manifest activity name is
relative to the namespace.

A widget test fails if the display name drifts between Dart and `strings.xml`,
or if the application id string appears more than once in the Gradle file.

Docs that still quote the name, and must be edited on a rename:
`docs/privacy-policy.html`, `store/listing-pt-BR.md`, `README.md`.

## Screens

First launch asks for the person's name and one primary family phone, typed
on a large keypad (no contact permission). After that the home screen has
four primary actions:

1. **EMERGÊNCIA** — a 5 second countdown (“Ligando para &lt;nome&gt; em 5…”)
   with a huge cancel button, read aloud. When it finishes, the app places
   `ACTION_CALL` if `CALL_PHONE` was granted and the device has telephony.
   Otherwise it opens the dialer with `tel:`. The target is the SOS contact
   chosen in Ajustes (the primary contact by default), or 192 when nobody is
   saved. After the attempt the screen keeps Ligar de novo, SAMU, and WhatsApp.
2. **ESTOU BEM** — stores today's local date and opens WhatsApp or the share
   sheet with `Estou bem hoje! ❤️`. The button then reads **FEITO HOJE**.
   A second tap asks before sending again.
3. **REMÉDIOS** — name plus one or more times (hour stepper, minutes
   00/15/30/45). Each dose can be marked **TOMEI** or shared with the family.
   A dose 30 minutes past its time and not marked is shown as missed.
4. **FAMÍLIA** — up to five manually typed contacts. One is primary. Each
   card has Ligar and WhatsApp. No gestures beyond tap.

**OUVIR** reads the screen with `flutter_tts` (`pt-BR`). **AJUSTES** switches
text between Grande (22sp) and Muito grande (28sp), and turns button speech
on or off. The system font scale is not overridden, and screens scroll so a
large scale does not clip.

TalkBack labels live on `Semantics` nodes. Decorative icons are excluded so
the button is one focus target. Successful calls, check-ins, and “tomei”
also vibrate.

## Notifications

`flutter_local_notifications` schedules one daily reminder per medicine time
with `AndroidScheduleMode.inexactAllowWhileIdle` and
`DateTimeComponents.time`. Inexact alarms can be delayed by the OS. That is
intentional: the manifest strips `SCHEDULE_EXACT_ALARM` and `USE_EXACT_ALARM`
so the app does not need a special Play declaration.

The notification action **TOMEI** writes the dose into the same local JSON.
If the UI is not running, a background callback does that write. On resume
the app reloads preferences.

`POST_NOTIFICATIONS` is requested when a medicine is saved, not at first
launch. `RECEIVE_BOOT_COMPLETED` lets the plugin restore schedules after
reboot. `VIBRATE` is a normal permission.

A debug build (`flutter build apk --debug`) merged to minSdk 24, targetSdk 36,
versionCode 1, versionName 1.0.0. The merged debug manifest contains
`POST_NOTIFICATIONS`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`, the AndroidX
signature permission `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, and
`INTERNET`. `INTERNET` comes only from the debug/profile manifests so the
Flutter tool can attach. It is not in `src/main`. None of the stripped
permissions above survived the merge. The release app bundle is not built
yet, on purpose.

## Permissions

`CALL_PHONE` is requested during setup and used only to place the SOS call
after the countdown. Telephony is optional (`android.hardware.telephony`
required=false). Tablets without a phone fall back to the dialer.

The manifest removes, if a plugin merges them:

`SEND_SMS`, `READ_SMS`, `READ_CONTACTS`, `WRITE_CONTACTS`,
fine/coarse/background location, `RECORD_AUDIO`, exact-alarm permissions,
and `USE_FULL_SCREEN_INTENT`.

Speech-to-text is not in v1. Android's recognizer sends audio off the device,
which would contradict a Data safety form of “no data collected or shared”.
TTS uses the on-device engine.

## SDK levels

| Setting | Value | Why |
| --- | --- | --- |
| `minSdk` | 24 | `flutter_local_notifications` 23 requires 24. Flutter 3.50 errors below 23 and warns below 24. API 24 is Android 7.0. |
| `targetSdk` | 36 | Play requires API 36 for new apps and updates as of 31 August 2026. |
| `compileSdk` | 37 | Required by the current `flutter_local_notifications` Android library. |
| version | `1.0.0+1` in `pubspec.yaml` | `versionName` 1.0.0, `versionCode` 1. |

## Signing

Release builds read `android/key.properties` when it exists and sign with the
upload keystore. Both the properties file and `*.jks` are gitignored. Without
the file, release falls back to the debug key so a local build still runs.
The upload key itself is produced outside git. See the README.

## Later: family alerts off the phone

v1 cannot tell a relative that a check-in was missed unless the person taps
share. A later version can add an optional backend, hosted on Dokploy:

- accounts for family members, not required for the person using the phone
- the phone keeps working offline for dialing, local reminders, and the
  on-device check-in log
- a missed check-in or an emergency tap sends a Firebase Cloud Messaging push
  to the family
- that version must update the privacy policy and the Play Data safety form
  before it collects or shares anything

Not in this MVP: accounts, FCM, network sync, ads, analytics, speech-to-text,
or exact alarms. The signed release bundle uses versionCode 1 / 1.0.0 and the
original upload key (do not generate a second one).
