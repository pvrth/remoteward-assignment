# Fieldnote — Remoteward feedback

A Flutter application for collecting structured product feedback on a device, with a private local database and owner-only CSV export. The visual direction uses a calm editorial layout, forest-green accents, compact progress, and short animated transitions.

## Features

- Google Sign-In through Firebase Authentication. The first Google account used on a device is recorded as its workspace owner; later accounts are denied.
- Three-step feedback capture for contact details, issue type and description, and optional images/videos.
- SQLite persistence through a database service. Feedback can be captured offline after owner sign-in.
- Media saved through the platform file saver (Android Downloads/MediaStore; iOS app storage), with saved locations included in the feedback record and CSV. CSV export opens the system Save As flow so the owner can choose a scoped destination.
- Biometric or device credential check before exporting all entries as CSV. The export uses the requested five columns: Device Owner, User Details, Bug/Issue, User Device, and Description and Media Links.
- BLoC for screen state and events; GetIt for service registration.
- Automatic return to the next feedback entry after the thank-you screen.

## Run locally

1. Install Flutter 3.13+ and ensure the Android/iOS toolchains are available.
2. Configure a Firebase project and enable **Authentication → Google**.
3. Register the Android package `com.example.remoteward` and iOS bundle ID `com.example.remoteward` in Firebase.
4. For Android, download `google-services.json` into `android/app/`. Apply the Google Services Gradle plugin by adding `id("com.google.gms.google-services") version "4.4.2" apply false` to the `plugins` block in `android/settings.gradle.kts`, then `id("com.google.gms.google-services")` to `android/app/build.gradle.kts`.
5. For iOS, add `GoogleService-Info.plist` to `ios/Runner` in Xcode and ensure it is included in the Runner target. Add the reversed client ID from that plist as a URL scheme in `ios/Runner/Info.plist` for Google Sign-In.
6. Add each platform's SHA-1/SHA-256 signing fingerprints to Firebase for Android. For a release build, register the release signing fingerprints too.
7. Run `flutter pub get`, then `flutter run`.

Without the Firebase platform files, the app still opens and shows the login experience; signing in displays a setup error instead of crashing. Credentials and platform configuration are deliberately not committed to this repository.

## Storage and privacy

Feedback is stored in the app's SQLite database. Media files selected for an entry are saved via Android MediaStore or iOS app storage, and the resulting locations are attached to that entry. CSV export is protected by the system device-authentication prompt and saved with the platform Save As flow. This sample does not upload feedback to a server. The first-owner registration is local to the app install; clearing app data resets that registration.

## Project structure

- `lib/data/` — feedback model, SQLite and platform services
- `lib/logic/` — app BLoC, events, and state
- `lib/ui/` — login and feedback flow screens

See [DESIGN_NOTES.md](DESIGN_NOTES.md) for design choices, constraints, and follow-up improvements.
# remoteward-assignment
