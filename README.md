# SHEEN APK

SHEEN APK is an early Flutter prototype for an Arabic-first creative design editor. It is the first application module intended to live inside the **AI-Creative-Design-Platform-V2** repository.

## Current capabilities

- Arabic-first home screen and navigation.
- Light, dark, and system themes with selectable accent colors.
- Create a canvas with custom dimensions and background presets.
- Add, edit, move, duplicate, and delete text objects.
- Change text color and size.
- Optional design grid.

## Not implemented yet

- Persistent project storage and autosave.
- Image import, cropping, and editing.
- PNG/JPG/WebP export.
- Layer panel, undo/redo, and history.
- Advanced typography and 3D text.
- AI provider integration and secure server-side key management.

## Requirements

- Flutter 3.22 or newer.
- Dart 3.3 or newer (as constrained by `pubspec.yaml`).

## Run locally

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Build Android APK

```bash
flutter build apk --release
```

The APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.

## Repository integration

Recommended location in the parent repository:

```text
apps/sheen_apk/
```

This keeps the Flutter application isolated while allowing the repository to grow into a multi-module AI creative platform.

## Project status

Early prototype. The editor currently keeps projects and text elements in memory only; closing the app loses unsaved work. AI features and export are planned, not yet available.
