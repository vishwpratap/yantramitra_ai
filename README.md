# YantraMitra AI

Offline-first Flutter app for farmers to diagnose tractor and farm machinery problems with bilingual support (English + Marathi), guided safety steps, and optional Groq image-assist.

## Features

- Offline diagnosis from local SQLite problem knowledge base
- Candidate-based matching with category filtering
- Bilingual UI and problem/solution content (English/Marathi)
- Solution severity guidance (`green`, `orange`, `red`)
- Voice playback of solution steps (TTS)
- Search history (last 50 entries)
- Optional photo-assisted hinting with Groq Vision
- Nearby Mechanics demo page (future map integration ready)
- Saved mechanic details for one-tap call flow

## Current Screens

- Home
- Diagnose Problem
- Solution
- Search History
- Nearby Mechanics (demo contacts)

## Tech Stack

- Flutter (Material 3)
- Provider (state management)
- SQLite via `sqflite`
- `shared_preferences` for app settings/local saved details
- `flutter_tts` for voice guidance
- `image_picker` + `flutter_image_compress`
- `http` for Groq API calls
- `url_launcher` and `share_plus` for utility actions

## Project Structure

- `lib/screens` UI pages
- `lib/providers` state providers
- `lib/services` app services (diagnosis, Groq, mechanic, TTS, language)
- `lib/database` DB helper + seeded problems
- `lib/models` data models
- `lib/widgets` reusable UI widgets
- `lib/utils` utility helpers and colors

## Run Locally

```bash
flutter clean
flutter pub get
flutter run
```

## Groq Photo Assist

Photo assist is optional. You can run with compile-time key:

```bash
flutter run --dart-define=GROQ_API_KEY=your_groq_key
```

Note: For local demo convenience, a fallback key may be present in source during development. Remove/rotate before public release.

## Nearby Mechanics (Demo)

- Demo contacts currently use:
  - `+91 9022270070`
- Users can save/update their preferred mechanic details in-app.
- This page is intended for future Google Maps + nearby service integration.

## Safety Note

This app provides decision support, not a replacement for professional inspection. For severe (`red`) issues, users should stop machine operation and contact a mechanic immediately.
