# Manji


![iOS](https://img.shields.io/badge/iOS-11%20-blue)
[![App Store](https://img.shields.io/itunes/v/1464774967?label=App%20Store)](https://apps.apple.com/us/app/manji-learn-kanji/id1464774967#?platform=iphone)
[![App Store](https://img.shields.io/badge/Price-Free-orange)](https://img.shields.io/badge/Price-Free-orange)
[![Play Store](https://img.shields.io/badge/Play%20Store--yellow)](https://play.google.com/store/apps/details?id=jiaqifeng.kanji_dictionary)
[![Visits Badge](https://badges.pufler.dev/visits/livinglist/Manji)](https://badges.pufler.dev)
[![GitHub](https://img.shields.io/github/stars/livinglist/Manji?style=social)](https://img.shields.io/github/stars/livinglist/Manji?style=social)
[![style: effective dart](https://img.shields.io/badge/style-effective_dart-40c4ff.svg)](https://pub.dev/packages/effective_dart)



<p align="center">
  <img width="360" alt="Screen Shot 2020-03-03 at 1 22 57 PM" src="https://user-images.githubusercontent.com/7277662/90493962-d5660b80-e0f7-11ea-9971-dba0951fd60e.png"> 
  <img width="360" alt="Screen Shot 2020-08-20 at 6 16 26 PM" src="https://user-images.githubusercontent.com/7277662/90866236-75b26f00-e348-11ea-82e9-b8af9fd98b3d.png">
<img width="360" alt="Screen Shot 2020-08-20 at 6 16 43 PM" src="https://user-images.githubusercontent.com/7277662/90866275-81059a80-e348-11ea-909d-f2fd1141959c.png">
  <img width="360" alt="Screen Shot 2020-03-03 at 1 25 18 PM" src="https://user-images.githubusercontent.com/7277662/90494379-4d343600-e0f8-11ea-82c2-f462beb91396.png">
<img width="360" alt="Screen Shot 2020-08-20 at 6 21 33 PM" src="https://user-images.githubusercontent.com/7277662/90866315-8e228980-e348-11ea-9df3-35cbcdc71e26.png">
<img width="360" alt="Screen Shot 2020-08-20 at 6 21 48 PM" src="https://user-images.githubusercontent.com/7277662/90866324-8fec4d00-e348-11ea-8d88-e55d66173563.png">
<img width="360" alt="Screen Shot 2020-08-20 at 6 16 50 PM" src="https://user-images.githubusercontent.com/7277662/90866266-7f3bd700-e348-11ea-9bf6-d5a2434f205a.png">
<img width="360" alt="Screen Shot 2020-04-19 at 5 59 00 PM" src="https://user-images.githubusercontent.com/7277662/90494393-51f8ea00-e0f8-11ea-8645-97dd3136844f.png">
  <img width="360" alt="Screen Shot 2020-04-19 at 6 04 58 PM" src="https://user-images.githubusercontent.com/7277662/108948794-029bf500-7618-11eb-9903-ce7a1641f346.png">
<img width="360" alt="Screen Shot 2020-04-20 at 8 01 24 PM" src="https://user-images.githubusercontent.com/7277662/90494401-53c2ad80-e0f8-11ea-8aec-70ebe5e3cb61.png">
</p>


On the surface, Manji is just a Japanese dictionary, but it can actually do more than that:

- Handwritten kanji recognition
- Image kanji extraction
- Kanji card
- Kanji quiz generated dynamically based on selected groups of kanji

Therotically, Manji is cross-platform since it is powered by Flutter, but since I want to maximize the elegance of its user experience and also because I am an Apple fanboy to some degree, I chose to focus on the iOS side. I have already forgotten when the last time was that I debugged and tested on Android but feel free if you want to make it work and optimize for Android.

## Getting Started

1. Because the dictionary file exceeds the size limit of Github, `git-lfs` is used for storing the dictionary file. So make sure you have installed `git-lfs`.
2. Clone this project and run `git lfs pull` in the project root folder.
3. Configure Firebase and the app services described below.
4. Run `flutter pub get`, then `flutter run`.

## Development

Use **Flutter 3.50.1 stable / Dart 3.14.0** (also pinned in `.fvmrc` and CI).
The analyzer follows [Hacki](https://github.com/Livinglist/Hacki)'s
`very_good_analysis` 5.0.0 preset and overrides, with explicit types and package
imports. Keep the existing BLoC/repository architecture; use `dart format` for
formatting.

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test font_awesome_flutter/lib
flutter analyze
flutter test
flutter build apk --debug
```

Android CI uses JDK 21 with Java 17 source compatibility, compile SDK 37 (required
by the current permission plugin), and the Flutter-managed target SDK version. iOS
requires iOS 15 or newer and a current Xcode installation. Run `pod install` in
`ios` on macOS to resolve the upgraded native plugins. The bundled Font Awesome
package is retained to preserve the app's existing icon font and custom icons.

### App services

Firebase configuration is intentionally not committed. Supply
`android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist` for
the existing application IDs before running the app. Enable Google and Apple
providers in Firebase Authentication and configure each platform's OAuth
capabilities/client IDs. Android debug compilation can run without Firebase
configuration; running Firebase features cannot.

Google and Apple login now use Firebase OAuth credentials. The old implementation
created email/password accounts with an email address as the password. Existing
users of those legacy accounts need an account-linking migration before OAuth
sign-in can access their existing data. Keep the original Firebase project and
plan that migration before releasing this upgrade.

OCR no longer requires a service-account private key bundled in the application.
Set `--dart-define=MANJI_OCR_ENDPOINT=https://your-backend.example/ocr` when
building. The endpoint must verify the Firebase bearer ID token, accept a JSON
`image` field containing the base64 image, call Vision with server-side
credentials, and return `{"text": "recognized Japanese text"}`. OCR reports a
configuration error when the endpoint is absent. No backend is deployed by this
repository.

Siri shortcuts use a small native iOS channel, including support for previously
donated activities. Handwriting recognition uses `tflite_flutter` with the
existing model, labels, and pixel normalization. These integrations, camera,
purchases, authentication, and speech still require device testing before a
release. Release signing credentials remain maintainer supplied.

## GitHub Actions

These workflows are adapted from [Hacki's workflows](https://github.com/Livinglist/Hacki/tree/master/.github/workflows).
They use Manji's assets, package identifiers, Firebase configuration, and the
shared Flutter setup action. `.fvmrc` and `environment.flutter` in `pubspec.yaml`
must agree; CI checks both pins before installing the SDK.

| Workflow | Trigger | Result |
| --- | --- | --- |
| Commit Guard | Pull requests, pushes to `master`, or manual run | Helper tests, formatting, analysis, Flutter tests, and a debug APK artifact. No signing secrets required. |
| Build Android APK | Relevant changes pushed to `master`, or manual run | Signed APKs for each ABI and a signed AAB, retained as workflow artifacts for 30 days. |
| Publish (iOS) | Manual run | Signed IPA and dSYM artifacts; optionally upload to TestFlight. |
| Update Flutter Version | Daily at 15:00 UTC, or manual run | A draft PR that updates both Flutter pins and the dependency lockfile after checks pass. |

Dependabot checks pub dependencies and GitHub Actions weekly, as in Hacki.
Hacki's parser, server, server deployment, and website workflows are not used by
Manji. No Google Play upload or public App Store release is configured.

Configure these under **Settings → Secrets and variables → Actions** in the
Manji repository. Matching secret names can be reused from Hacki's setup, but
the keystore, Firebase files, and provisioning profile must belong to Manji.

| Repository secret | Used by | Value |
| --- | --- | --- |
| `KEYSTORE_BASE64` | Android | Base64 of Manji's existing release keystore; keep the same signing identity for app updates. |
| `STORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS` | Android | Keystore credentials and release key alias. |
| `GOOGLE_SERVICES_JSON_BASE64` | Android | Base64 of `google-services.json` for `jiaqifeng.kanji_dictionary`. |
| `GOOGLE_SERVICE_INFO_PLIST_BASE64` | iOS | Base64 of `GoogleService-Info.plist` for `jiaqifeng.kanjiDictionary`. |
| `APP_STORE_CONNECT_API_KEY_KEY` | iOS | Raw `.p8` App Store Connect API private key, including its PEM header/footer. |
| `MATCH_PASSWORD` | iOS | Encryption password for the Fastlane match certificate repository. |
| `SSH_PRIVATE_KEY` | iOS | SSH key with read access to that certificate repository. |

| Repository variable | Value |
| --- | --- |
| `APP_STORE_CONNECT_API_KEY_ID` | App Store Connect API key ID. |
| `APP_STORE_CONNECT_ISSUER_ID` | App Store Connect API issuer ID. |
| `MATCH_GIT_URL` | Optional GitHub SSH URL for match; defaults to `git@github.com:Livinglist/certificates.git`, as in Hacki. |
| `MANJI_OCR_ENDPOINT` | Optional HTTPS OCR endpoint, passed into both release builds. Configure it to enable OCR. |

For Android releases, update the version/build number in `pubspec.yaml` first.
The workflow checks the signing alias and Firebase package before building. It
only uploads artifacts to the workflow run; download the AAB for a separate
Google Play submission. For local signing, copy `android/key.properties.example`
to `android/key.properties` and supply your own values. Keystores and generated
signing configuration are ignored by Git.

For iOS, ensure the certificate repository already contains an App Store profile
and distribution certificate for Manji's bundle ID and team `QMWX3X2NF7`. The
publisher uses read-only match and overrides the old local signing profile with
the fetched profile. It does not create certificates or profiles. Run **Publish
(iOS)** with the App Store version, leave the build number empty to increment
the latest TestFlight build, and select whether to upload. Set
`upload_to_testflight` to false to retain a signed IPA without uploading it.
Artifacts are retained for 14 days. The workflow uses hosted macOS and its latest
stable installed Xcode, rather than Hacki's custom runner label.

The Flutter updater resolves the release tag at Flutter's actual `stable`
branch, avoids automatic downgrades, and preserves the existing Dart SDK
constraint. A manual version can also be supplied. Enable **Allow GitHub Actions
to create and approve pull requests** in the repository's Actions settings so
`GITHUB_TOKEN` can create upgrade PRs. Those PRs do not trigger PR workflows, so
the updater runs its checks before opening the draft. Native builds and device
tests still need review before merging an automatic upgrade.

Adding these workflows does not configure secrets or run a publish job. Complete
the service/account migration described above and validate signed native builds
before distributing an upgraded app.
