# PILOT ATC — release source 1.0.0

## Included in this source package
- Settings → About App: the supplied Persian creator line, Creator, Radar controller and email.
- Store screen with three selectable folders: AVIATION BOOKS, PILOT ACCESSORY and TRAINING MATERIAL, with the requested COMING SOON notice.
- Weather and NOTAM screens include English and Persian interpretation sections and a language selector for Arabic, Chinese, French, German, Hindi, Italian, Japanese, Portuguese, Russian, Spanish and Turkish.
- Android launcher icon: navy square with a gold circular outline and a simple gold top-view aircraft. App label: `Pilot ATC`.
- GitHub Actions workflow builds a release APK, runs `flutter analyze`, and uploads `pilot-atc-final-apk`.

## Important production limitations
This package targets Android APK and Web only in version 1.0. iOS is intentionally excluded and reserved for version 2.0. This package implements the app-side UI and selection controls. It does **not** contain a connected CMS, admin upload portal, product database, or file storage. Adding products without publishing a new app version requires an owner-controlled online backend/CMS and secure admin access. No CMS project, endpoint, or credentials were supplied, so this cannot truthfully be marked complete or live in this source package.

Likewise, selecting another interpretation language updates the selected language in the UI; actual machine translation requires a translation API/service. Live METAR/TAF/SIGMET and NOTAM feeds are not connected in this project. The app must not be used as an operational source until official data services are integrated and validated.

## Build on GitHub
1. Place the contents of `PILOT_ATC_Flutter_MVP` at the root of the repository (including `.github/workflows/build-apk.yml`).
2. Push to `main` or `master`, or run **Actions → Build Pilot ATC APK → Run workflow**.
3. When the workflow succeeds, download the `pilot-atc-final-apk` artifact from that run.

The Android workflow creates `build/app/outputs/flutter-apk/app-release.apk`. A separate GitHub Pages workflow builds and deploys the Web version.

## Local build
Requires Flutter stable and Android SDK:
```bash
flutter pub get
dart run flutter_launcher_icons
flutter analyze
flutter build apk --release
```

## Platforms in version 1.0
- Android: release APK.
- Web: GitHub Pages deployment (requires repository Settings → Pages → Build and deployment → Source = GitHub Actions).
- iOS: intentionally not generated in version 1.0; planned for version 2.0.
