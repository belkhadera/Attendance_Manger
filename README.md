# attendance_manager

Lightweight attendance manager for classrooms built with Flutter.

## Project Structure

- `lib/` — application source
  - `models/` — data models (`attendance_session.dart`, `classroom.dart`, `student.dart`, `time_slot.dart`)
  - `providers/` — state providers (e.g. `classrooms_provider.dart`, `app_theme_provider.dart`)
  - `screens/` — UI screens and routes
  - `services/` — backend / persistence helpers and platform integrations
  - `widgets/` — reusable UI components
- `android/`, `ios/`, `web/`, `windows/`, `macos/`, `linux/` — platform projects
- `test/` — unit and widget tests

## Features

- Create and manage classrooms
- Start and stop attendance sessions
- Register students and mark presence
- History and export of attendance records
- Light theming and responsive screens

## Prerequisites

- Flutter SDK (stable) — see https://docs.flutter.dev/get-started/install
- Android SDK and tooling for Android builds
- Xcode (macOS) for iOS builds (if targeting iOS)
- Optional: an editor such as VS Code or Android Studio

## Environment & Configuration

This project does not include secrets by default. If you integrate third-party
services (APIs, analytics, cloud storage), keep keys out of git and add them
to `.gitignore` (e.g. create a `lib/.env` or a native platform config file).

## Setup

1. Install Dart/Flutter and platform tools.
2. From the project root, fetch dependencies:

```bash
flutter pub get
```

3. (Optional) On Android, ensure `local.properties` contains the Android SDK path
   or open the project in Android Studio and let it configure.

## Running the App

- Debug on a device or emulator:

```bash
flutter run
```

- Build APK for distribution:

```bash
flutter build apk --release
```

- Build for iOS (macOS only):

```bash
flutter build ios
```

## Testing & Analysis

- Run unit and widget tests:

```bash
flutter test
```

- Static analysis:

```bash
flutter analyze
```

## Notes for GitHub

- Sensitive files (API keys, local platform properties) should not be committed — add them to `.gitignore`.
- The repository already includes a Flutter-focused `.gitignore` and an `LICENSE`.
- Consider adding GitHub Actions for CI (e.g. `flutter analyze` and `flutter test`).

## Helpful Commands

- `flutter pub get` — fetch packages
- `flutter run` — run on connected device
- `flutter build apk` — build Android binary
- `flutter test` — run tests
- `flutter format .` — format source

## Contributing

Contributions and issues are welcome. Please open a GitHub Issue or Pull
Request describing the change.

## License

This project is available under the MIT License. See the `LICENSE` file.

## Contact

If you need help setting up or want me to add CI or push to GitHub, tell me which
GitHub account and repo name to create and I can prepare the commands.
