// providers/learning_provider.dart
//
// Single source of truth for the entire app.
// Uses ChangeNotifier so Widgets subscribe only to what they need via
// context.select() or context.watch(), keeping rebuilds minimal.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/learning_model.dart';
import '../services/api_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Enum describing the lifecycle of any async operation.
// ─────────────────────────────────────────────────────────────────────────────
enum AppStatus { idle, loading, success, error }

class LearningProvider extends ChangeNotifier {
  LearningProvider() {
    _loadDarkModePreference();
  }

  final ApiService _api = ApiService();

  // ── Theme ──────────────────────────────────────────────────────────────────
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  Future<void> _loadDarkModePreference() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('darkMode') ?? false;
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', _isDarkMode);
    notifyListeners();
  }

  // ── Topic ──────────────────────────────────────────────────────────────────
  String _topic = '';
  String get topic => _topic;

  // ── Lesson state ───────────────────────────────────────────────────────────
  AppStatus _lessonStatus = AppStatus.idle;
  AppStatus get lessonStatus => _lessonStatus;
  bool get isLoadingLesson => _lessonStatus == AppStatus.loading;

  LearningContent? _content;
  LearningContent? get content => _content;
  List<Question> get questions => _content?.questions ?? [];

  // ── Quiz navigation ────────────────────────────────────────────────────────
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;
  bool get isLastQuestion =>
      questions.isNotEmpty && _currentIndex == questions.length - 1;
  Question? get currentQuestion =>
      questions.isNotEmpty && _currentIndex < questions.length
          ? questions[_currentIndex]
          : null;

  // ── User answers ───────────────────────────────────────────────────────────
  // Stored in a map so each index persists independently.
  final Map<int, String> _userAnswers = {};
  Map<int, String> get userAnswers => Map.unmodifiable(_userAnswers);

  void setAnswer(int index, String value) {
    _userAnswers[index] = value;
    // No notifyListeners here — TextField manages its own rebuild.
  }

  // ── Feedback / result state ────────────────────────────────────────────────
  AppStatus _feedbackStatus = AppStatus.idle;
  AppStatus get feedbackStatus => _feedbackStatus;
  bool get isLoadingFeedback => _feedbackStatus == AppStatus.loading;

  LearningSession? _session;
  LearningSession? get session => _session;

  // ── Error ──────────────────────────────────────────────────────────────────
  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  // ────────────────────────────────────────────────────────────────────────────
  // Public actions
  // ────────────────────────────────────────────────────────────────────────────

  /// Starts a new lesson for [topic].
  Future<void> startLesson(String topic) async {
    _topic = topic.trim();
    _content = null;
    _session = null;
    _userAnswers.clear();
    _currentIndex = 0;
    _errorMessage = '';
    _lessonStatus = AppStatus.loading;
    notifyListeners();

    try {
      _content = await _api.fetchLearningContent(_topic);
      _lessonStatus = AppStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _lessonStatus = AppStatus.error;
    }
    notifyListeners();
  }

  /// Advances to the next question.
  void nextQuestion() {
    if (_currentIndex < questions.length - 1) {
      _currentIndex++;
      notifyListeners();
    }
  }

  /// Submits all answers for evaluation.
  Future<void> submitAnswers() async {
    _feedbackStatus = AppStatus.loading;
    _errorMessage = '';
    notifyListeners();

    final answers = List.generate(
      questions.length,
      (i) => _userAnswers[i]?.trim() ?? '',
    );

    try {
      final results = await _api.fetchFeedback(
        questions: questions,
        userAnswers: answers,
      );
      _session = LearningSession(content: _content!, results: results);
      _feedbackStatus = AppStatus.success;
    } catch (e) {
      _errorMessage = e.toString();
      _feedbackStatus = AppStatus.error;
    }
    notifyListeners();
  }

  /// Retakes quiz on the same topic (re-fetches fresh content).
  Future<void> retakeSameTopic() => startLesson(_topic);

  /// Fully resets the app so the user can start fresh.
  void reset() {
    _topic = '';
    _content = null;
    _session = null;
    _userAnswers.clear();
    _currentIndex = 0;
    _errorMessage = '';
    _lessonStatus = AppStatus.idle;
    _feedbackStatus = AppStatus.idle;
    notifyListeners();
  }
}
