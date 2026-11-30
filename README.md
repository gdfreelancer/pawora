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
- Owner dashboard with Home, My Pets, Health, Visits and More destinations (five bottom navigation items).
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


### Phase 5 — Veterinarian core experience
- Veterinarian overview dashboard with patient totals, today's appointments, upcoming visits and quick actions.
- Independent doctor-side patient registry for dogs, cats, horses and other species, with search by pet, breed or guardian.
- Patient profiles with pet details, guardian contact information, emergency contact, microchip reference, known allergies and clinical overview notes.
- Add, edit and remove patient records; removing a patient also removes its locally stored appointments.
- Appointment creation and editing with patient selection, visit type, reason, date/time, duration and internal notes.
- Daily schedule view with date navigation, appointment status, and actions to edit, complete, cancel or delete visits.
- Practice profile and clinic settings, using the same Pawora light theme as the Pet Owner experience.

### Current scope and limitations
- Veterinarian patient and appointment data is stored separately from Pet Owner data and exists only in memory. There is no patient sharing or booking synchronization between devices or roles.
- The schedule is a local day/agenda view with date navigation, not a connected clinic calendar. No online booking, availability sync, notifications, billing or external contact integration is included yet.
- Owner and veterinarian records are not persisted after the app process restarts. Database and backend integration remain deferred.

### Phase 6 — Veterinarian clinical experience
- Clinical workspace integrated into the veterinarian navigation and patient profiles.
- Treatment plans with diagnosis, medication/treatment, dosage, frequency, duration, administration instructions, side effects, milestones, status and follow-up date.
- Medical records with diagnosis, presenting symptoms, examination findings/results, care provided, record date and a manual attachment reference field.
- Clinical notes with symptoms, findings, assessment/plan and follow-up date.
- Prescription records with patient, medicine, dosage, frequency, duration, administration instructions, prescriber and refill details.
- Edit and delete clinical entries; duplicate prescriptions to create a separate draft record.
- Prescription history with create, edit, duplicate and delete actions; save reusable local prescription templates and apply them when creating a new prescription.
- Prescription preview with native print workflow and shareable PDF export.
- Removing a patient also removes that patient's local clinical entries.

### Phase 6 scope notes
- Clinical data is temporary in-memory data and is not shared with Pet Owner accounts or other devices.
- The attachment field stores a reference/label only; binary document upload and storage are not included.
- PDF export and printing are available through the device's native print/share sheet. Digital signatures, pharmacy transmission and electronic prescribing are not included.
- Clinical content is a record-keeping interface, not automated diagnosis or medication guidance. Veterinarians must verify all clinical decisions and prescriptions.

 
### Phase 7 — Veterinarian healthcare & practice
- Patient vitals and health observations, including measurement/value, units, date and clinical notes.
- Vaccination administration/history with vaccine details, status, administration date and next due date.
- Laboratory test records with result and manually entered reference-range context.
- Preventive-care records and schedules with due dates and statuses for follow-up.
- Clinic and veterinarian profile, contact details, address, opening hours, offered services and fee guide.
- Invoice records with service/reference, amount, due date and manual paid/unpaid status, plus invoiced and outstanding totals.
- Dedicated Healthcare & practice workspace in veterinarian navigation; patient-linked records are removed when the patient is deleted.

### Phase 7 scope notes
- All Phase 7 data is local in-memory state only and is lost when the app process restarts. No database, backend, payment gateway, accounting integration, lab integration or notification scheduling is included.
- Lab reference ranges and clinical interpretations must be entered and reviewed by the veterinarian; the app does not diagnose or automatically validate results.
- Invoice payment status is a manual record only; no money is collected or reconciled.

 
### Phase 8 — Veterinarian additional tools
- Reminder workspace for appointments, follow-ups, vaccinations, preventive care, payments and general tasks.
- Reminder create/edit/delete, optional patient association, due date/time, notes and completion/reopen status.
- Overdue reminder highlighting and pending/completed summary counts.
- Practice reports with patient, appointment, clinical, vaccination, laboratory and billing summaries.
- Shareable PDF practice report with clinic identity and billing totals.
- Doctor Tools and Practice workspaces are grouped under the single More destination; uses existing shared Pawora light theme and bottom-sheet reminder forms.
- Patient-linked reminders are removed when the patient is deleted.

### Phase 8 scope notes
- Reminders are in-app records only; no background scheduling, push notifications or local notification permission flow is included.
- Reports reflect temporary in-memory data and are not audited accounting or clinical reports. PDF export uses the existing native share/print integration.
- No CSV export, database, backend or external integrations are included.


### Phase 9 — Final integration & quality
- Added coordinated pet deletion: removing an Owner pet now also clears that pet's appointments, treatments, weight/vital history, vaccinations, medical records, meals, activities, grooming history, care reminders and training progress.
- Kept emergency contacts and shop wishlist/cart selections independent because they are not tied to an individual pet in the current data model.
- Standardised Owner data-store cleanup methods and ensured observers are notified only when related records were actually removed.
- Confirmed both roles continue to use the same shared light theme, typography, Lucide icon set and bottom-sheet interaction patterns.
- Preserved the frontend-only scope: all records remain temporary in-memory data; no backend, database, authentication or cross-device sync was introduced.

### Final integration notes
- Deleting a pet permanently removes its associated in-memory Owner records for the current app session. This mirrors the Doctor patient-deletion cleanup behavior.
- Owner and Doctor profiles and records remain separate by design. A future shared clinic workflow will require an explicit data-sharing and synchronization layer.
- Automated Flutter analysis, dependency resolution and device builds have not been run as part of this repository update.


## Build Android APK with GitHub Actions
1. Open the repository's **Actions** tab.
2. Select **Build Android APK**.
3. Select **Run workflow**, choose the branch, and confirm **Run workflow**.
4. Wait for the workflow to finish successfully.
5. Open the completed run and download the `pawora-android-release-apk` artifact.

The workflow is triggered only by `workflow_dispatch`. It does not run on pushes, commits, pull requests or releases. The build uses `flutter build apk --release --no-tree-shake-icons` and uploads `app-release.apk` as a downloadable artifact. The `--no-tree-shake-icons` option is intentional: it prevents Flutter's release icon-font subsetting from dropping Lucide variable-font glyphs, which can otherwise appear as missing rectangular boxes. For local release builds, use the same command.


### Navigation and role selection
- Both Pet Owner and Veterinarian dashboards have a maximum of five bottom navigation destinations. Secondary workspaces and profile settings are grouped under More.
- The first role selected is saved locally and cannot be changed from within the app. The role-selection screen redirects to the already selected role if opened again.


## Temporary demo data

Pawora seeds a small set of sample records for both Pet Owner and Veterinarian roles at app startup from `lib/core/data/demo_data.dart`. The sample data is inserted into the same in-memory stores used by the screens, so users can try adding, editing, completing and deleting records without connecting a backend or database.

Demo records include pets, appointments, treatments, health history, daily-care logs, reminders, doctor patients, clinical notes and records, prescriptions, practice records, and invoices. The seed runs once per app process; changes are temporary and sample records are restored on the next fresh app launch. Replace the demo seed with persistent repositories when local database support is introduced.


## Record management

User-created records across both roles now expose edit and delete actions in their respective lists, including owner pets, appointments, treatments, health observations, weight logs, vaccinations, medical history, meals, activities, grooming, care reminders, training progress and emergency contacts; and veterinarian patients, appointments, clinical entries, prescription templates, practice records and reminders. The app continues to use temporary in-memory stores, so changes are not persisted after a fresh app launch.
