# 🤖 AI Tutor — Offline Mock Edition

A fully functional AI-powered learning app built with Flutter.  
**No API key required. Works 100% offline.**

---

## ✨ What it does

| Step | Screen | What happens |
|---|---|---|
| 1 | Input | User types or picks a topic |
| 2 | Learning | AI explanation in chat bubbles + typing indicator |
| 3 | Learning | Quiz questions one by one |
| 4 | Result | Score badge + per-question feedback |

---

## 🗂 Architecture

```
lib/
├── main.dart                       # Entry, theme, Provider root
├── screens/
│   ├── input_screen.dart           # Topic entry + suggestion chips
│   ├── learning_screen.dart        # Chat UI, explanation, quiz
│   └── result_screen.dart          # Score + feedback cards
├── models/
│   └── learning_model.dart         # Data classes (no Flutter deps)
├── services/
│   └── api_service.dart            # Mock service with simulated delay
├── providers/
│   └── learning_provider.dart      # ChangeNotifier — all app state
└── widgets/
    └── chat_bubble.dart            # All shared UI components
```

### Key design decisions

- **Separation of concerns** — screens contain zero business logic
- **Pluggable API layer** — swap `ApiService` for a real HTTP client without touching UI
- **Minimal rebuilds** — `context.select` isolates theme vs lesson vs quiz rebuilds
- **Offline-first** — `shared_preferences` persists dark-mode locally; no network required

---

## 🚀 Quick Start

### Requirements

| Tool | Minimum version |
|---|---|
| Flutter SDK | 3.0.0 |
| Dart | 3.0.0 |
| Android Studio / Xcode | Latest stable |

### Run

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on connected device / emulator
flutter run
```

That's it — no `.env`, no API key, no internet.

---

## 📚 Supported Topics (built-in)

The mock service has rich content for:

`Maths` · `Fractions` · `Science` · `Physics` · `Chemistry` · `Biology`  
`History` · `Geography` · `Computer Science` · `English` · `Gravity`  
`Solar System` · `DNA` · `Water Cycle`

Any other topic triggers a **smart fallback** with open-ended questions.

---

## 🔌 Upgrading to a Real API

1. Open `lib/services/api_service.dart`
2. Replace `fetchLearningContent` and `fetchFeedback` with real HTTP calls
3. Add your API key to a `.env` file + `flutter_dotenv` package

The rest of the app is unchanged.

---

## 🏗 Building a Release APK

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `provider` | State management |
| `shared_preferences` | Persist dark-mode preference |
| `google_fonts` | Inter typeface |
| `flutter_spinkit` | Typing / loading animations |

---

## 🛠 Troubleshooting

| Problem | Fix |
|---|---|
| `flutter pub get` fails | Check internet + Flutter SDK version |
| Blank screen on launch | Run `flutter clean && flutter pub get` |
| Font not loading | App falls back to system font — safe to ignore |
| Android license error | Run `flutter doctor --android-licenses` |
