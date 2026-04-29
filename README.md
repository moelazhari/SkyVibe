# 🌤️ SkyVibe — Weather Forecast App

A polished Flutter weather app that delivers local and global forecasts with intuitive search, GPS lookup, and rich visualizations.

---

## Features

- GPS-based location detection with one-tap refresh
- Searchable city autocomplete using Open-Meteo geocoding
- Current weather overview with temperature, wind speed, and condition
- Today view with hourly temperature chart and detailed hour-by-hour forecast
- Weekly forecast view with min/max temperature trends and daily conditions
- Smooth tab navigation between Currently, Today, and Weekly screens
- Responsive glassmorphism-inspired UI with atmospheric background styling
- Error handling for location permission, network issues, and search failures

## Tech Stack

| Category | Library |
|----------|---------|
| Framework | Flutter |
| Location | geolocator |
| Networking | http |
| Charts | fl_chart |
| Weather API | Open-Meteo |
| Geocoding | Open-Meteo search + Nominatim reverse geocoding |

## Architecture

SkyVibe is built with a clean, service-oriented structure:

- `lib/main.dart` — app entry point, theme, and main page state management
- `lib/services/` — reusable service classes for location, geocoding, and weather fetching
- `lib/models/` — typed weather and location data models
- `lib/views/` — composable UI views for current, today, and weekly forecasts
- `lib/constants/` — shared color definitions and theme helpers

## API Data Flow

1. `LocationService` requests the device location via `geolocator`
2. `GeocodingService` reverse geocodes coordinates to a city name
3. `WeatherService` fetches forecast data from Open-Meteo
4. UI rebuilds automatically with current weather, hourly chart, and weekly trend data

## Project Structure

```text
lib/
├── main.dart
├── constants/
│   └── colors.dart
├── models/
│   ├── city_suggestion.dart
│   └── weather_data.dart
├── services/
│   ├── geocoding_api_service.dart
│   ├── location_service.dart
│   └── weather_service.dart
└── views/
    ├── core.dart
    ├── currently_view.dart
    ├── today_view.dart
    └── weekly_view.dart
```

## Setup

### Prerequisites

- Flutter SDK 3.x
- Dart SDK compatible with Flutter 3.x
- Android emulator / physical device

### Run Locally

```bash
cd SkyVibe
flutter pub get
flutter run
```

### Notes

- The app uses Open-Meteo for weather forecasts and geocoding.
- Reverse geocoding uses Nominatim from OpenStreetMap, so a stable internet connection is required.
- Location permissions must be granted for GPS weather lookup.

## Author

**Mohamed Elazhari** — 1337 Coding School
[github.com/moelazhari](https://github.com/moelazhari) · [linkedin.com/in/moelazhari](https://linkedin.com/in/moelazhari)
