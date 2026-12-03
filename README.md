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

Android uses Java 17, compile SDK 37 (required by the current permission plugin),
and the Flutter-managed target SDK version. iOS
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
release. Release signing remains local to the maintainer.
