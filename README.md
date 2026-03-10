# Vault Gallery

Vault Gallery is a privacy-first, local media vault built with Flutter. It lets
you import photos and videos from the device, organize them with tags, and
protect access with a locally stored password.

Key features
- Secure local password storage (SHA-256 hash, stored using secure storage)
- Import multiple images and videos and store them in app storage
- Organize media using tags and albums (SQLite via `sqflite`)
- Video thumbnails and playback support
- Locks automatically when the app is backgrounded

Built with
- Flutter (Dart)
- flutter_secure_storage
- sqflite
- image_picker
- path_provider
- video_player
- video_thumbnail

Getting started
1. Install Flutter SDK: https://flutter.dev/docs/get-started/install
2. From the project root, fetch packages:

```bash
flutter pub get
```

Run the app

```bash
flutter run
```

Platform notes
- Android & iOS: the app uses `image_picker`, `flutter_secure_storage`, and
	file storage. Make sure required permissions are added in `AndroidManifest.xml`
	and iOS `Info.plist` when building for those platforms.
- Desktop & Web: core features focus on mobile; behavior and permissions may
	vary when running on desktop or web.

Project layout (important files)
- `lib/main.dart` — app entry; wraps app with lifecycle lock handler
- `lib/screens/lock/lock_screen.dart` — lock/unlock UI and change-password flow
- `lib/core/security/password_service.dart` — hashing and secure storage
- `lib/core/database/app_database.dart` — SQLite schema and queries
- `lib/core/storage/media_storage.dart` — media import and file handling
- `lib/theme/app_theme.dart` — app theme and color definitions

Development notes
- First run: set a password on the lock screen. The app will save the SHA-256
	hash in secure storage.
- To change password: open the lock screen and use the "Change password"
	button; you'll be asked for the current password and to confirm the new one.

Contributing
- Bug fixes and improvements are welcome. Please open issues or PRs with a
	short description and steps to reproduce.

License
- This repository does not include a license file. Add one (e.g., MIT) if you
	plan to publish or collaborate publicly.

Contact
- Open an issue in the repository for questions or feature requests.
