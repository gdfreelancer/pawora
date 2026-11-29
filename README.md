# Pawora

**Every Paw Matters.**

Pawora is a multi-role pet care and veterinary practice app with one shared, light visual theme.

## Implemented phases

### Phase 0 — Project foundation
- Shared light theme and Nunito Google Fonts typography.
- Lucide icon library; no Flutter built-in app icons.
- Lottie splash animation and SVG illustrations for dogs, cats and horses.
- Secure local role preference and shared preferences for simple settings.
- Reusable cards, buttons, form fields and bottom sheets.
- Separate Owner and Veterinarian role entry points.

### Phase 1 — Pet Owner core experience
- Owner dashboard with Home, My Pets and Profile.
- Multiple pet profiles; add, edit, view and delete.
- Dog, Cat and Horse species, pet photo gallery selection and local SVG fallbacks.
- Name, breed, gender, date of birth, calculated age, weight, color, microchip and notes.
- Pet search, species filters and dashboard pet selector.

### Phase 2 — Pet Owner health and medical care
- Appointments: book, edit/reschedule, filter by status, complete and cancel.
- Treatment plans and medication details: dosage, frequency, start/end dates, instructions, notes and daily dose logging.
- Health tracking: weight entries with a trend chart and observations for temperature, heart rate, respiratory rate, appetite, hydration, digestion and sleep.
- Vaccination history: vaccine name, dose, administration date, next due date, veterinarian and notes.
- Medical history: checkups, diagnoses, lab results, surgery, dental, skin/coat and emergency record categories.
- Health hub with summaries and navigation to treatments, vaccinations and medical records.

## Current scope and limitations

This is a frontend-first implementation. There is no database, backend, API, Firebase or server integration. Pet, appointment and health records use temporary in-memory state and are lost when the app process restarts. SQLite is intentionally deferred to a later phase. Appointments are local records only and are not sent to a clinic or veterinarian. Health tracking records observations and is not a diagnostic tool; medication and treatment instructions should follow a veterinarian's advice. Due-date indicators are displayed in the app; scheduled local notifications are planned for a later phase.

## Run locally
1. Install the Flutter SDK compatible with the SDK constraint in `pubspec.yaml`.
2. Run `flutter pub get`.
3. Run the app on an Android or iOS device/emulator.

Google Fonts may need a first-run internet connection unless font files are bundled locally.

### Phase 3 — Pet Owner daily care
- Feeding diary with meal type, food, portion amount/unit, brand, date and notes.
- Activity and exercise log for walks, play, training, running, hiking, riding or custom activities, including duration, intensity and optional distance.
- Grooming history for baths, brushing, hair trims, nail trims, ear cleaning, dental care and hoof care, with provider and optional next-due date.
- Daily-care overview with pet filter and today's meal/activity summaries.
- Daily care is accessible from the Health & wellness hub.


### Phase 4 — Pet Owner additional tools
- In-app reminders for feeding, medication, vaccination, deworming, appointments, grooming, exercise and dental care, with due date/time, repeat label, completion and notes.
- Positive-reinforcement training guides for dogs, cats and horses, plus simple per-pet practice-session progress.
- Sample pet-shop catalogue with categories, product descriptions, illustrative prices, wishlist and local cart list. No checkout or live stock.
- Emergency contacts for veterinarians, emergency clinics, pet hospitals and trusted contacts.
- General emergency and first-aid guidance with clear direction to seek professional veterinary care.
- New More tab and Home dashboard shortcut for these tools.

