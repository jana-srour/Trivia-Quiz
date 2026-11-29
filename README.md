# Space Trivia Mission App

A space-themed Flutter trivia application featuring sector progression, toggleable Math Mode, web-compatible audio feedback, Firebase Google Sign-In + anonymous guest support, Cloud Firestore progress sync, and a real-time live leaderboard.

## Features
- **Dart Data & State Classes (`MissionState`, `MissionNotifier`):** Manages unlocked sectors, active sector index, audio preferences, Math Mode, and `toMap()`/`fromMap()` serialization via Riverpod.
- **Multi-Screen Navigation:** Move across `SplashScreen`, `HomeScreen`, `LevelsScreen` (Mission Sectors), and `TriviaScreen`, plus a settings modal (`showSettingsBox`).
- **Live Trivia from Open Trivia DB:** Fetches 10 multiple-choice questions per mission (Science or Math category, scaling difficulty by sector), decodes text, shows a loading spinner while fetching, and displays an error state with a **RETRY TRANSMISSION** button if the request fails.
- **Google Sign-In & Firestore Sync:** Supports Google sign-in (`signInWithPopup` on web, `signInWithProvider` on mobile/desktop) and persists user progress under `users/{uid}` in Cloud Firestore.
- **Live Global Leaderboard:** Publishes pilot scores to `leaderboard/{uid}` (with anonymous `Guest...` fallback when playing without Google sign-in, where guests will not show in the leaderbard) and streams top pilots in real time via `StreamBuilder`.
- **Audio & HUD Styling:** Dark space theme (`#0B0F17` with amber accents), background track (`sci-fi-bass.wav`) on home/sectors screens, and sound effects for right/wrong answers.

## Project Structure
- `lib/main.dart` — App entry point, Firebase initialization, and route setup.
- `lib/mission_provider.dart` — `MissionState`, `MissionNotifier`, and `missionProvider`.
- `lib/firebase_progress.dart` — Firebase Auth, Firestore progress persistence, and live leaderboard stream/submission. Auto-created by firebase CLI.
- `lib/screens/` — `SplashScreen`, `HomeScreen`, `LevelsScreen`, and `TriviaScreen`.
- `test/` — Unit and widget tests.

## Running the App & Tests
1. Install dependencies:
   ```bash
   flutter pub get