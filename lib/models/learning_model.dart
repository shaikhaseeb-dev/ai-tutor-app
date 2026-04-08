// models/learning_model.dart
//
// Pure data classes for the AI Tutor app.
// No Flutter imports — these are plain Dart value objects.
// This makes them easy to test and swap when real API data arrives.

// ─────────────────────────────────────────────────────────────────────────────
// A single quiz question + its expected model answer.
// ─────────────────────────────────────────────────────────────────────────────
class Question {
  final String question;
  final String answer; // canonical / model answer

  const Question({
    required this.question,
    required this.answer,
  });

  /// Deserialise from the JSON shape returned by the (mock) API.
  factory Question.fromJson(Map<String, dynamic> json) => Question(
        question: (json['question'] as String?) ?? '',
        answer: (json['answer'] as String?) ?? '',
      );

  Map<String, dynamic> toJson() => {
        'question': question,
        'answer': answer,
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// The full payload the mock service returns for a given topic.
// ─────────────────────────────────────────────────────────────────────────────
class LearningContent {
  final String topic;
  final String explanation;
  final List<Question> questions;

  const LearningContent({
    required this.topic,
    required this.explanation,
    required this.questions,
  });

  factory LearningContent.fromJson(String topic, Map<String, dynamic> json) {
    final rawQ = json['questions'] as List<dynamic>? ?? [];
    return LearningContent(
      topic: topic,
      explanation: (json['explanation'] as String?) ?? '',
      questions:
          rawQ.map((q) => Question.fromJson(q as Map<String, dynamic>)).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// The evaluated result of one answer after submission.
// ─────────────────────────────────────────────────────────────────────────────
class AnswerResult {
  final Question question;
  final String userAnswer;
  final String feedback; // short AI-style encouragement
  final bool isCorrect;

  const AnswerResult({
    required this.question,
    required this.userAnswer,
    required this.feedback,
    required this.isCorrect,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Bundles the whole learning session for the Result screen.
// ─────────────────────────────────────────────────────────────────────────────
class LearningSession {
  final LearningContent content;
  final List<AnswerResult> results;

  const LearningSession({
    required this.content,
    required this.results,
  });

  int get score => results.where((r) => r.isCorrect).length;
  int get total => results.length;
  int get scorePercent => total == 0 ? 0 : ((score / total) * 100).round();
}
