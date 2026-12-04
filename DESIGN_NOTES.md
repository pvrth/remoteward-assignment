# Design notes

## Design choices

The interface is intentionally quiet and editorial: warm off-white surfaces keep long forms readable, deep green marks primary actions, and a small citrus accent gives the login screen a memorable focal point. Labels are short, the flow has only one decision per step, and a compact progress indicator clarifies how much remains. Fade and slight slide transitions connect each stage without interrupting data entry.

The app uses a local-first data model. BLoC owns the active feedback draft and screen progression, while services isolate Firebase Authentication, SQLite, media selection, device authentication, and CSV generation. GetIt provides those services at the app boundary. SQLite keeps the records available offline; the first authenticated Google identity is persisted as the device's owner identity and other Google accounts are rejected.

## Challenges and constraints

Firebase credentials and OAuth client configuration are project-specific and were not available in the starter workspace, so real Google sign-in needs the platform setup described in the README. The platform file saver follows Android's Downloads/MediaStore flow and the iOS save/share flow, whose exact destination is controlled by the operating system. The CSV stores media locations rather than embedding media bytes.

The owner lock is local to the app install, not a hardware-backed identity policy. Device owners with root access or app-data reset control can change it. The local database and media files are not encrypted at rest in this sample.

## Improvements with more time

- Add encrypted storage and a stronger owner enrollment/reset path.
- Add attachment removal, previews, size limits, and more explicit save-location feedback.
- Add database migration/versioning, record browsing/search, and optional backup/restore.
- Add integration tests using Firebase and platform-channel fakes, plus usability checks on small screens and assistive technologies.
- Add an admin-controlled cloud sync option with clear consent and retention settings.
