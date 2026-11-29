# Pawora

**Every Paw Matters.**

Pawora is a multi-role pet care and veterinary practice app. The initial frontend supports two roles:

- **Pet Owner** — pet care and health management.
- **Veterinarian** — patient and practice management.

## Implemented phases

### Phase 0 — Project foundation

- One shared light theme for both roles.
- Google Fonts typography using Nunito.
- Lucide icon library; Flutter built-in Material and Cupertino icon sets are not used for app icons.
- Lottie splash animation.
- Local SVG illustrations for dogs, cats and horses.
- Secure local role preference.
- Shared preference service for simple settings.
- Reusable cards, buttons, section headings, text fields, icons and bottom sheets.
- Separate role landing screens and navigation entry points.

### Phase 1 — Pet Owner core experience

- Owner dashboard with pet overview, quick actions and role settings.
- Home, My Pets and Profile navigation.
- Multiple pet profiles with a dashboard pet selector.
- Add, edit, view and delete pet profiles.
- Dog, cat and horse species selection with matching SVG illustrations.
- Gallery photo selection for pet profiles.
- Pet name, breed, gender, date of birth, calculated age, weight, color, microchip and notes.
- Pet search and species filters.
- Form validation and confirmation bottom sheet for deleting a profile.
- In-memory pet state only; data is cleared when the app process is restarted.

## Current scope

This development cycle is frontend-first. There is no database, backend, API, Firebase or server integration. Business data is temporary in-memory state and is not persisted. SQLite will be introduced in a later phase. Role selection is a local app preference, not authentication or access control.

The image_picker package is used only to select a local pet photo from the device gallery.

## Run locally

1. Install the Flutter SDK compatible with the SDK constraint in pubspec.yaml.
2. Run flutter pub get.
3. Run the app on an Android or iOS device/emulator.

Google Fonts may require a first-run font download unless font files are bundled locally.
