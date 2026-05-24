# IX-Tips Mobile

A Flutter mobile app for football match predictions, built to consume the [IX-Tips Predictions API](https://ix-tips-predictions.fly.dev/api/v1/).

## Features

| Screen | Description |
|---|---|
| **Home** | Daily summary — league table & competition overview |
| **Predictions** | Full match predictions for the day, filterable by date |
| **Top Picks** | High-confidence selections curated by the model |
| **Correct Score** | Predicted exact scorelines for selected matches |
| **Anytime Scorer** | Goal-scorer predictions for upcoming fixtures |
| **Market Picks** | Alternative market recommendations (BTTS, corners, etc.) |
| **Combo** | Pre-built accumulator slips |
| **Won Slips** | Historical winning slip archive |

## Tech Stack

- **Framework:** Flutter 3 / Dart 3
- **State management:** `flutter_riverpod`
- **Networking:** `dio` with JWT token refresh
- **Navigation:** Named routes with `MaterialApp.onGenerateRoute`
- **Local storage:** `shared_preferences` (dark-mode preference)
- **Images:** `cached_network_image`, `flutter_svg`
- **Charts:** `fl_chart` (confidence bars, form charts)

## Project Structure

```
lib/
├── core/
│   ├── api/          # Dio client + endpoint constants
│   ├── storage/      # SharedPreferences helpers
│   └── theme/        # Light & dark MaterialTheme
├── features/
│   ├── auth/         # JWT token model & service
│   ├── home/
│   ├── predictions/
│   ├── top_picks/
│   ├── correct_score/
│   ├── anytime_scorer/
│   ├── market_picks/
│   ├── combo/
│   └── won_slips/
└── shared/
    └── widgets/      # Reusable UI (ConfidenceBar, DatePickerBar, TeamLogo, FormDots)
```

## Getting Started

### Prerequisites

- Flutter SDK `>=3.0.0`
- Android SDK (API 21+) for Android builds

### Run locally

```bash
flutter pub get
flutter run
```

### Build release APK

```bash
flutter build apk --release
```

## API

The app connects to the REST API at `https://ix-tips-predictions.fly.dev/api/v1/`.  
Authentication uses JWT — tokens are obtained via `/auth/token/` and refreshed automatically via `/auth/token/refresh/`.

## License

MIT
