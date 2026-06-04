# ecotaqa

EcoTaqa is a Flutter app for tracking energy usage and planning solar gains.

## Secure API key setup

This project reads the Gemini API key from a local `.env` file during development or from `--dart-define` in release builds.

1) Create a local `.env` file from the example:

    ```powershell
    Copy-Item .env.example .env
    ```

2) Edit `.env` and add your key:

    ```
    GEMINI_API_KEY=your_key_here
    ```

3) Run the app:

    ```powershell
    flutter run
    ```

## Release/CI builds (recommended)

Pass the key at build time without storing it in the repo:

```powershell
flutter build apk --dart-define=GEMINI_API_KEY=YOUR_KEY_HERE
```

## Notes

- `.env` is ignored by git, so your key stays local.
- Rotate any key that was previously committed.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
