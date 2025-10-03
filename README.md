# Upcomes TV — Mobile App

Flutter app for **Upcomes TV**, an IPTV streaming service, built as my final year project. Users sign up, pick a subscription, and stream live channels, movies and TV shows. The API it talks to lives in [upcomes_tv_backend](https://github.com/Javeria-Batool-77/upcomes_tv_backend).

## Features

- Sign up, log in, email verification and forgot-password flow.
- Subscription plans with in-app checkout.
- Home screen with live channels, movies and TV shows, plus "view all" lists and filters.
- Search with filters.
- Movie, series (seasons and episodes) and live channel detail screens with a built-in video player.
- Favourites and continue watching.
- Profile, settings, about and help screens.

## Tech stack

Flutter (Dart), BLoC state management, `http`, `video_player` and `chewie`, secure token storage.

## Run

1. Install [Flutter](https://docs.flutter.dev/get-started/install).
2. Start the [backend](https://github.com/Javeria-Batool-77/upcomes_tv_backend).
3. Check the API address in `lib/services/auth_service/api_service.dart` (`http://10.0.2.2:8000` points an Android emulator at your machine's localhost).
4. Run:

```bash
flutter pub get
flutter run
```

## Project structure

```
lib/
  blocs/        State management, one folder per feature
  models/       Data models
  services/     API clients
  Screens/      App screens
  widgets/      Reusable UI components
  theme/        Colours and styles
```
