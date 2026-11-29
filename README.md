# Pawora

**Every Paw Matters.**

Pawora is a multi-role pet care and veterinary practice app. The initial frontend supports two roles:

- **Pet Owner** — pet care and health management.
- **Veterinarian** — patient and practice management.

## Phase 0 foundation

- One shared light theme for both roles.
- Google Fonts typography using Nunito.
- Lucide icon library; Flutter built-in Material and Cupertino icon sets are not used.
- Lottie splash animation.
- Local SVG illustrations for dogs, cats and horses.
- Secure local role preference.
- Shared preference service for simple settings.
- Reusable cards, buttons, section headings, text fields, icons and bottom sheets.
- Separate role landing screens and navigation entry points.

## Current scope

This phase is frontend foundation only. There is no database, backend, API, Firebase or server integration. Business data persistence will be introduced in a later SQLite phase. Role selection is a local app preference, not authentication or access control.

## Run locally

1. Install the Flutter SDK compatible with the SDK constraint in `pubspec.yaml`.
2. Run `flutter pub get`.
3. Run the app on an Android or iOS device/emulator.

Google Fonts may require a first-run font download unless font files are bundled locally.
