# SHEEN APK integration notes

- Source archive: `shin_flutter_starter_v2.zip`.
- App module destination: `apps/sheen_apk/`.
- Flutter package renamed from `shin_app` to `sheen_apk`.
- Visible app title and references updated to SHEEN APK.
- Existing editor widgets and in-memory design interactions retained.
- Added a basic widget smoke test.
- Added root workflow `.github/workflows/sheen-apk.yml` to run `flutter analyze`, `flutter test`, and build a release APK.

## Verification status

Flutter/Dart are not installed in the preparation environment. GitHub Actions must verify dependency resolution, analysis, tests, and the Android build. Do not describe the APK as tested until the workflow succeeds.

## Suggested next steps

1. Review the integration on a feature branch.
2. Verify GitHub Actions passes.
3. Add project persistence and export as separate, tested changes.
4. Add image import and a layer/history model.
5. Add AI integration through a backend; never ship provider API keys in the APK.
