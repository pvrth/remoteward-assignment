# Fieldnote — Remoteward feedback

A Flutter application for collecting structured product feedback on a device, with a private local database and owner-only CSV export. The visual direction uses a calm editorial layout, warm orange accents, compact progress, and short animated transitions.

## Features

- Google Sign-In through Firebase Authentication. The first Google account used on a device is recorded as its workspace owner; later accounts are denied.
- Three-step feedback capture for contact details, issue type and description, and optional images/videos.
- SQLite persistence through a database service. Feedback can be captured offline after owner sign-in.
- Media and CSV exports saved to Android's shared `Download/Fieldnote` folder. Android 10 and newer use MediaStore; Android 9 and older request storage permission and write to Downloads. iOS stores media in app Documents and uses the system Save As picker for CSV.
- Biometric or device credential check before exporting all entries as CSV. The export uses the requested five columns: Device Owner, User Details, Bug/Issue, User Device, and Description and Media Links.
- BLoC for screen state and events; GetIt for service registration.
- Automatic return to the next feedback entry after the thank-you screen.

## Run locally

1. Install Flutter 3.44+ and ensure the Android toolchain is available.
2. The Android Firebase configuration and Google Services Gradle plugin are included. Enable **Authentication → Google** in the configured Firebase project and confirm the Android package is `com.example.remoteward`.
3. Add the debug and release SHA-1/SHA-256 signing fingerprints to Firebase.
4. Run `flutter pub get`, then `flutter run`.

To enable Google sign-in on iOS, register the iOS bundle ID `com.example.remoteward` in Firebase, add `GoogleService-Info.plist` to the Runner target, and add its reversed client ID as a URL scheme in `ios/Runner/Info.plist`.

Without valid Firebase configuration or the Google provider enabled, the app still opens and shows the login experience; signing in displays a setup error instead of crashing. Use your own Firebase project configuration for production.

## Storage and privacy

Feedback is stored in the app's SQLite database. On Android 10 and newer, selected media and exported CSV files are copied into `Download/Fieldnote` through MediaStore. Android 9 and older request storage permission and write to Downloads. iOS stores media in app Documents, made visible in Files, and uses the system Save As picker for CSV. CSV export is protected by the system device-authentication prompt. This sample does not upload feedback to a server. The first-owner registration is local to the app install; clearing app data resets that registration.

## Project structure

- `lib/data/` — feedback model, SQLite and platform services
- `lib/logic/` — app BLoC, events, and state
- `lib/ui/` — login and feedback flow screens

See [DESIGN_NOTES.md](DESIGN_NOTES.md) for design choices, constraints, and follow-up improvements.
# remoteward-assignment
