# 🛠 Setup Guide — AI Tutor (Offline / Mock)

Zero to running app in under 10 minutes.

---

## 1. Install Flutter

### macOS
```bash
brew install --cask flutter
flutter doctor
```

### Windows
1. Download: https://docs.flutter.dev/get-started/install/windows
2. Extract to `C:\flutter`
3. Add `C:\flutter\bin` to PATH
4. Open a new terminal → `flutter doctor`

### Linux
```bash
sudo snap install flutter --classic
flutter doctor
```

Fix any ❌ items shown by `flutter doctor` before continuing.

---

## 2. Set Up an Editor

**VS Code** (recommended)  
Install extensions: `Flutter` and `Dart`

**Android Studio**  
Plugins → search `Flutter` → install → restart

---

## 3. Set Up a Device or Emulator

### Android Emulator
Android Studio → Device Manager → Create Device → start it

### iOS Simulator (macOS only)
```bash
open -a Simulator
```

### Physical Android Device
Enable Developer Options → USB Debugging → connect via USB

---

## 4. Run the App

```bash
# Install packages
flutter pub get

# Run (no API key needed!)
flutter run
```

First build takes 2–4 minutes. Hot-reload after that is instant.

---

## 5. File Summary

| File | What it does |
|---|---|
| `lib/main.dart` | App root, themes, Provider |
| `lib/screens/input_screen.dart` | Topic input UI |
| `lib/screens/learning_screen.dart` | Chat + quiz |
| `lib/screens/result_screen.dart` | Score + feedback |
| `lib/models/learning_model.dart` | Data classes |
| `lib/services/api_service.dart` | Mock AI responses |
| `lib/providers/learning_provider.dart` | All state |
| `lib/widgets/chat_bubble.dart` | Shared components |
| `pubspec.yaml` | Dependencies |

---

## 6. Switching to a Real API Later

1. Add `flutter_dotenv: ^5.1.0` to `pubspec.yaml`
2. Create a `.env` file with your key:
   ```
   ANTHROPIC_API_KEY=sk-ant-...
   ```
3. Replace the two methods in `api_service.dart` with real HTTP calls
4. Done — no other files need to change

---

Happy learning! 🚀
