# WordDay — Daily Word Puzzle Game

A **fully functional Wordle-style daily word puzzle game** built with Flutter. Guess the word of the day in 6 tries with color-coded feedback.

![Flutter](https://img.shields.io/badge/Flutter-3.38.4-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.10.3-blue?logo=dart)
![License](https://img.shields.io/badge/License-MIT-green)

## 🎮 Features

### Core Gameplay
- **Daily Puzzle**: One unique word per day (UTC-based) — no repeats all year
- **6 Tries**: Classic Wordle rules, 5-letter words only
- **Color Feedback**:
  - 🟩 **Green**: Correct letter, correct position
  - 🟨 **Yellow**: Correct letter, wrong position
  - ⬛ **Gray**: Letter not in word
- **Hard Mode**: Revealed green/yellow letters must be used in subsequent guesses
- **Hint System**: Daily reward ad reveals one hidden letter position
- **Streak Tracking**: Maintain your winning streak with fire emoji 🔥
- **Statistics**: Win rate, guess distribution, best/current streaks
- **Share Results**: Copy emoji grid (🟩🟨⬛) to clipboard

### Visual Polish ✨
- **Smooth Animations**: Tile flip (150ms), shake on invalid, bounce on win, confetti
- **Light/Dark Mode**: Auto theme switching
- **Interactive Keyboard**: On-screen QWERTY with state-based colors
- **Stats Dashboard**: Draggable bottom sheet with emoji grid sharing
- **Haptic Feedback**: Vibration for key presses, wins, errors
- **Countdown Timer**: See how long until tomorrow's puzzle

### User Experience
- **Offline First**: Play 100% offline — no internet required
- **Cloud Sync**: Auto-sync stats to Firebase (when connected)
- **Cross-Device**: Sign in anonymously and restore progress
- **Instant Feedback**: Real-time validation + haptics

### Monetization
- 🎬 **Banner Ads**: Bottom of screen after game ends
- 🎥 **Interstitial Ads**: Full-screen ad after each game
- 🏆 **Rewarded Ads**: Watch ad to get daily hint

## 📱 Platforms

| Platform | Status | Notes |
|----------|--------|-------|
| **iOS** | ✅ Ready | Requires Firebase & AdMob setup |
| **Android** | ✅ Ready | Requires Firebase & AdMob setup |
| **Web** | ⚠️ Partial | No ads/FCM; works offline |

## 🚀 Quick Start

### Prerequisites
- Flutter 3.38.4+ (uses [FVM](https://fvm.app))
- Dart 3.10.3+
- Xcode 14+ (iOS) or Android Studio (Android)

### Installation

```bash
# Set Flutter version
fvm use 3.38.4

# Install dependencies
fvm flutter pub get

# Run
fvm flutter run
```

## 🔧 Configuration (Before Publishing)

### 1. Firebase Setup

```bash
fvm flutter pub global activate flutterfire_cli
flutterfire configure
```
This auto-updates `lib/core/firebase_options.dart`.

### 2. AdMob IDs

Replace test IDs in `lib/screens/game_screen.dart` lines 19–25 with real ad unit IDs from [Google AdMob](https://admob.google.com).

### 3. iOS Bundle ID

Update in Xcode: `Runner` → `General` → `Bundle Identifier`
- Example: `com.yourcompany.wordday`

### 4. Android Package Name

Update in `android/app/build.gradle`:
```gradle
applicationId "com.yourcompany.wordday"
```

## 📊 Key Features Deep Dive

### Game Mechanics
- **Today's Word**: Synced globally via UTC day index (`words[daysSinceEpoch % 365]`)
- **Evaluation**: Two-pass algorithm (correct position → present → absent)
- **Hard Mode**: Enforces revealed letters in future guesses
- **Streaks**: Track consecutive daily wins; resets on loss or skip

### Animations & Feedback
| Event | Effect | Duration |
|-------|--------|----------|
| Type letter | Vibration tap | 10ms |
| Invalid word | Shake + error haptic | 400ms |
| Valid word | Tile flip + success haptic | 150ms/tile |
| Win | Bounce + confetti + celebration haptic | 3s |

### Colors (Wordle-exact)
- Green: `#538D4E`
- Yellow: `#B59F3B`
- Gray: `#3A3A3C`

## 📁 Project Structure

```
lib/
├── main.dart                       # Entry point
├── app.dart                        # App widget with themes
├── core/
│   ├── constants.dart              # Colors, sizes, strings
│   ├── theme.dart                  # Light/dark themes
│   └── firebase_options.dart       # Firebase config (auto-generated)
├── data/
│   ├── word_service.dart           # Word selection & validation
│   ├── stats_service.dart          # SharedPreferences
│   ├── firebase_service.dart       # Firebase integration
│   └── haptics_service.dart        # Haptic feedback (Flutter's HapticFeedback)
├── models/
│   ├── game_state.dart             # Game state model
│   └── user_stats.dart             # Stats model
├── providers/
│   └── game_provider.dart          # State management (ChangeNotifier)
├── screens/
│   ├── splash_screen.dart
│   ├── game_screen.dart            # Main game UI
│   ├── stats_screen.dart           # Stats & sharing
│   └── settings_screen.dart        # Settings
└── widgets/
    ├── tile.dart                   # Letter tile
    ├── game_board.dart             # 6×5 board
    ├── keyboard.dart               # QWERTY keyboard
    ├── stats_bar_chart.dart        # Stats visualization
    └── streak_badge.dart           # Streak display

assets/data/
├── words.json                      # 365 daily words
└── valid_guesses.json              # 9,981 valid words
```

## 🛠️ Troubleshooting

### Build Errors
```bash
fvm flutter clean
fvm flutter pub get
fvm flutter pub upgrade
```

### Firebase Errors
- App works 100% offline — errors are silent
- Verify `flutterfire configure` ran successfully
- Check Firebase project has Anonymous Auth enabled

### AdMob Issues
- Using Google test IDs? That's correct for development
- Register app in AdMob console
- Verify ad unit IDs match your code

### Keyboard Overflow Fixed ✅
- Keyboard now scrolls horizontally on small screens
- Uses `SingleChildScrollView` for robustness

## 📚 Dependencies

| Package | Purpose |
|---------|---------|
| `provider` | State management |
| `firebase_core`, `firebase_auth`, `cloud_firestore` | Backend |
| `firebase_analytics`, `firebase_messaging` | Engagement |
| `google_mobile_ads` | Monetization |
| `shared_preferences` | Local storage |
| `confetti` | Win animation |
| `flutter/services` (built-in) | Haptic feedback via `HapticFeedback` |
| `clipboard` | Share emoji grid |

## 📈 Statistics Tracked

- Total games, wins, win %
- Current streak 🔥, best streak
- Guess distribution (1–6 guesses)
- Last played date
- Synced to Firebase

## 🎯 Game Mechanics

### Streak Logic
- **Increment**: Win + played yesterday
- **Reset**: Loss or skip
- **Best Streak**: Persisted highest streak

### Hard Mode
- Green letters must stay in same position
- Yellow letters must appear somewhere
- Violations trigger warning haptic

### Hint System
- One per day, unlocked with rewarded ad
- Reveals correct letter position
- Stored locally with date stamp

## 🚢 Build & Deploy

```bash
# Debug
fvm flutter run

# Release builds
fvm flutter build ios
fvm flutter build appbundle  # Play Store

# Analyze code
fvm flutter analyze

# Run tests
fvm flutter test
```

## 📄 License

MIT License — Free to use, modify, and distribute.

## 🤝 Support

**Issues?** Check the troubleshooting section or verify Firebase/AdMob setup.

---

**Built with ❤️ using Flutter 3.38.4 + Dart 3.10.3**
