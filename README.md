# TripCast

A Flutter mobile application for route-based weather forecasting, journey planning, and AI-powered travel recommendations.

## Features

- **Weather on Route & Stop Forecasts:** View weather conditions along your planned route and at individual stops (`weather_on_route`, `stop_forecast`).
- **Interactive Journey Maps:** Select locations, plan trips, and visualize weather markers on Mapbox maps.
- **AI Travel Recommendations:** Personalized travel recommendations powered by Google Gemini.
- **Saved Journeys & History:** Save upcoming trips and review past journey history.
- **Authentication & Cloud Sync:** Email/password and Google Sign-In via Firebase Auth, with data stored in Cloud Firestore.
- **Notifications:** Push and local notification support with customizable notification settings.

## Tech Stack

- **Framework:** Flutter (Dart SDK `^3.13.3`)
- **State Management & Storage:** GetX (`get`, `get_storage`)
- **Maps & Location:** Mapbox (`mapbox_maps_flutter`), `geolocator`, `geocoding`
- **Backend & Auth:** Firebase Core, Firebase Auth, Google Sign-In, Cloud Firestore, Firebase Messaging
- **AI & APIs:** Google Gemini services, `http`
- **UI & Utilities:** `flutter_screenutil`, `google_fonts`, `flutter_svg`, `intl`, `flutter_dotenv`

## Project Structure

```text
lib/
├── controller/   # GetX controllers (map, weather, journeys, recommendations)
├── model/        # Data models (journey, route details, weather, city search, notifications)
├── services/     # API, Firebase, Gemini AI, Mapbox, and local storage services
├── utils/        # App colors, assets, and Mapbox configuration
└── view/         # Screens (auth, onboarding, home, explore, maps, forecasts) & components
```

## Getting Started

1. **Clone the repository:**
   ```bash
   git clone https://github.com/AqSa-55dev/TripCast_App.git
   cd TripCast_App
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure environment & Firebase:**
   - Add your `.env` file with the required API keys (e.g., Mapbox, Weather API, Gemini API).
   - Ensure Firebase configuration files (`firebase_options.dart` / platform configs) are set up for your target platform.

4. **Run the app:**
   ```bash
   flutter run
   ```
