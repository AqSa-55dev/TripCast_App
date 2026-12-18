# TripCast — Weather-Smart Trip & Route Planner

**TripCast** is a Flutter mobile application that helps travelers plan journeys around the weather. Instead of checking forecasts city by city, TripCast maps your route, shows live weather conditions along every stop and mile, and uses **Gemini AI** to recommend the best departure time, clothing, and rain/weather precautions.

---

## Screenshots (390×844 Mobile Viewport)

| Splash | Onboarding 1 | Onboarding 2 | Onboarding 3 |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/01_splash.png" width="200" alt="Splash Screen" /> | <img src="screenshots/02_onboarding_1.png" width="200" alt="Onboarding 1" /> | <img src="screenshots/03_onboarding_2.png" width="200" alt="Onboarding 2" /> | <img src="screenshots/04_onboarding_3.png" width="200" alt="Onboarding 3" /> |

| Login | Sign Up | Forgot Password |
| :---: | :---: | :---: |
| <img src="screenshots/05_login.png" width="210" alt="Login Screen" /> | <img src="screenshots/06_signup.png" width="210" alt="Sign Up Screen" /> | <img src="screenshots/07_forgot_password.png" width="210" alt="Forgot Password Screen" /> |

---

## Features

- **Onboarding & Authentication**: 3-step onboarding walkthrough, Email/Password login & registration, Google Sign-In, password reset, and persistent session storage (`GetStorage` + Firebase Auth).
- **Route & Location Selection**: City search powered by Open-Meteo Geocoding API, current GPS location detection, and date/time scheduling.
- **Interactive Route Map & Weather Stops**: Mapbox route visualization with weather markers along intermediate stops and detailed hourly/daily stop forecasts.
- **AI Travel Recommendations**: Gemini AI analyzes route weather forecasts to provide departure time suggestions, packing/clothing advice, and safety precautions.
- **Saved Journeys & History**: Cloud-synced saved trips and journey history in Cloud Firestore.
- **Notifications**: Push and local weather alerts via Firebase Cloud Messaging (`firebase_messaging`) and `flutter_local_notifications`.

---

## Tech Stack

- **Framework**: Flutter (Dart)
- **State Management & Routing**: `get` (GetX)
- **Local Storage**: `get_storage`
- **Backend & Cloud**: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`, `google_sign_in`
- **Maps & Location**: `mapbox_maps_flutter`, `geolocator`, `geocoding`
- **Networking & APIs**: `http` (Open-Meteo Weather & Geocoding APIs, Mapbox Geocoding/Directions, Gemini API)
- **Notifications**: `flutter_local_notifications`
- **UI & Utilities**: `flutter_screenutil`, `google_fonts`, `flutter_svg`, `intl`, `flutter_dotenv`

---

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/AqSa-55dev/TripCast_App.git
   cd TripCast_App
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```
