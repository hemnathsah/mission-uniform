# Mission Uniform

Mission Uniform is an Android-focused Flutter application that brings fitness activity, daily missions, recruitment preparation, and study tools into one place.

> **Project status:** actively developed. This repository is a work in progress; verify features and recruitment information before relying on them.

## What is included

- **Dashboard:** a home view for the app's main sections and daily progress.
- **Activity:** activity-tracking screens and location-aware functionality where supported and permission is granted.
- **Missions:** daily tasks with completion tracking.
- **Recruitment:** a section for recruitment-related information and preparation.
- **Study:** study and revision tools.
- **Profile:** app preferences and settings.

The exact capabilities available in a build may change as development continues.

## Technology

- Flutter and Dart
- SQLite/local persistence through the Flutter database packages used by the project
- Android platform build using Gradle

## Requirements

- Flutter SDK (stable channel recommended)
- Android SDK and Android build tools
- A compatible JDK (the JDK bundled with a current Android Studio installation is suitable for many Flutter setups)

Check your local installation with:

```bash
flutter doctor -v
```

## Run locally

Clone the repository, enter the project directory, and fetch dependencies:

```bash
git clone https://github.com/hemnathsah/mission-uniform.git
cd mission-uniform
flutter pub get
flutter run
```

Open the `android` folder through Android Studio only when you need to inspect or configure the native Android project. For normal Flutter development, open the repository root.

## Build an Android APK

```bash
flutter build apk --release
```

The release APK is normally generated at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

A release build intended for distribution should be signed with your own private signing key. **Never commit the keystore, passwords, `key.properties`, or other signing credentials.**

## Location and privacy

Some activity features may request location access. Grant location permission only when using a feature that needs it. Review the Android permissions in `android/app/src/main/AndroidManifest.xml` before installing or distributing a build.

Do not commit personal activity history, local databases, contact details, credentials, API tokens, signing keys, private configuration files, or screenshots containing personal information. Keep real user data out of source control and test fixtures.

## Recruitment information

Recruitment rules, eligibility conditions, dates, and notices can change. Treat in-app material as preparation support and verify official notifications from the relevant recruiting authority before making decisions or applying.

## Contributing

Issues and pull requests are welcome. Please avoid including personal information, private user records, credentials, or copyrighted material that you do not have permission to redistribute.

## License

No license is granted unless a `LICENSE` file is present in this repository. Public visibility on GitHub does not by itself grant permission to reuse, modify, or redistribute this project's code. Add a license only after choosing the terms you want.