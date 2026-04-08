# 🤖 AI Tutor — Flutter Mobile App

A scalable AI-powered learning experience built with Flutter, following clean architecture and offline-first design.

---

## ✨ Features

* 🎯 Topic-based learning (Fractions, DNA, etc.)
* 💬 Chat-style AI explanation with typing indicator
* 📝 Interactive quiz (question-by-question flow)
* ✅ Instant feedback with evaluation
* 🏆 Score summary with per-question breakdown
* 🌙 Dark mode with local persistence

---

## 🔄 User Flow

Input → AI Explanation → Quiz → Answer Submission → Feedback → Result

---

## 🧠 Key Design Decisions

* **Clean Architecture**
  Separation between UI, state management, and service layer

* **Scalable State Management**
  Provider used for centralized and efficient state handling

* **Pluggable AI Layer**
  Mock service designed to be easily replaced with real APIs (OpenAI / Claude)

* **Offline-first Approach**
  Ensures reliability and smooth UX without external dependencies

* **Optimized Rebuilds**
  Used selective rebuild strategies to improve performance

---

## 🗂 Project Structure

lib/
├── screens/        # UI layer (no business logic)
├── providers/      # State management
├── services/       # API / data layer
├── models/         # Pure Dart models
└── widgets/        # Reusable components

---

## 🚀 Running the App

```bash
flutter pub get
flutter run
```

No API key required — fully offline.

---

## 🔌 Future Improvements

* Integrate real AI APIs (OpenAI / Claude)
* Add user progress tracking
* Personalization engine based on learning patterns
* Backend integration for scalability

---

## 📦 Build APK

```bash
flutter build apk --release
```

---

## 🧠 Scalability Consideration

At scale (~5000+ users), key challenges would include:

* API latency and cost
* Repeated data fetching

Solutions:

* Response caching
* Rate limiting
* Serverless backend (e.g., Firebase / AWS Lambda)

---

## 🛠 Tech Stack

* Flutter (UI)
* Provider (state management)
* SharedPreferences (local storage)

---
