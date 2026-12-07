# Weatherly

A polished Flutter weather app using Open-Meteo, Dio, and Riverpod. It fetches current temperature and wind speed for Cairo, Amman, Riyadh, Dubai, and London without an API key.

## Requirements

- Flutter 3.29 or newer with Dart 3.7+
- Android Studio / Xcode for mobile targets, or a supported Flutter desktop/web target
- Internet access when running the app

## Run

From the project directory:

```sh
flutter pub get
flutter run
```

To select a device first, run `flutter devices`, then `flutter run -d <device-id>`. The Android, iOS, and web platform folders are included.

## Architecture

- `lib/main.dart` starts the app inside `ProviderScope` and defines the app theme.
- `lib/models/city.dart` contains the immutable city model and supported locations.
- `lib/models/weather.dart` parses current conditions and the API timestamp.
- `lib/repo/weather_repo.dart` owns the Dio request and converts its response to a model.
- `lib/providers/weather_providers.dart` wires Dio, repository, selected city, and reactive weather loading.
- `lib/screens/weather_screen.dart` presents the responsive UI, loading/error states, refresh, and city selector.

Changing the selected city updates `weatherProvider` through `ref.watch`; refresh and retry invalidate that provider so the API request runs again. All asynchronous weather state is managed by Riverpod.

