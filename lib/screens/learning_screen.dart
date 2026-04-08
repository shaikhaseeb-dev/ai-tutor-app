// screens/learning_screen.dart
//
// Chat-style screen that:
//   1. Shows the AI explanation bubble (with typing indicator while loading).
//   2. Asks the user to confirm they're ready ("Got it!").
//   3. Presents each quiz question one at a time.
//   4. Collects answers and navigates to ResultScreen on submission.
//
// ALL state lives in LearningProvider — this screen is pure presentation.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/learning_provider.dart';
import '../widgets/chat_bubble.dart';
import 'result_screen.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  // One TextField controller per question — answers persist as user scrolls.
  final List<TextEditingController> _answerCtrl = [];
  final ScrollController _scroll = ScrollController();

  // Controls whether the quiz phase is visible yet.
  bool _quizStarted = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<LearningProvider>();
    _answerCtrl.addAll(
      List.generate(provider.questions.length,
          (_) => TextEditingController()),
    );
    // Mirror each typed answer into the provider without triggering rebuilds.
    for (int i = 0; i < _answerCtrl.length; i++) {
      final idx = i;
      _answerCtrl[idx].addListener(
          () => provider.setAnswer(idx, _answerCtrl[idx].text));
    }
  }

  @override
  void dispose() {
    for (final c in _answerCtrl) {
      c.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 160,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _showSnack(String msg, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color ?? AppColors.warning,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ── Submit all answers ─────────────────────────────────────────────────────

  Future<void> _submitAnswers(LearningProvider provider) async {
    // Guard: all questions must have an answer.
    for (int i = 0; i < _answerCtrl.length; i++) {
      if (_answerCtrl[i].text.trim().isEmpty) {
        _showSnack('Please answer question ${i + 1} before submitting.');
        return;
      }
    }
    FocusScope.of(context).unfocus();

    await provider.submitAnswers();
    if (!mounted) return;

    if (provider.feedbackStatus == AppStatus.success) {
      Navigator.push(context, _slideRoute(const ResultScreen()));
    } else if (provider.feedbackStatus == AppStatus.error) {
      _showSnack(provider.errorMessage, color: AppColors.error);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LearningProvider>();
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: dark ? AppColors.bgDark : AppColors.bgLight,
      appBar: _buildAppBar(provider, dark),
      body: SafeArea(
        child: Column(
          children: [
            _ProgressBar(
              current: _quizStarted ? provider.currentIndex + 1 : 0,
              total: provider.questions.length,
              dark: dark,
            ),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
                children: [
                  // ── Explanation phase ──────────────────────────────────
                  if (provider.isLoadingLesson)
                    const TypingIndicator()
                  else if (provider.content != null) ...[
                    ChatBubble(
                      type: BubbleType.ai,
                      text:
                          '📚 Here\'s what you need to know about '
                          '**${provider.topic}**:\n\n'
                          '${provider.content!.explanation}',
                    ),

                    if (!_quizStarted) ...[
                      const SizedBox(height: 4),
                      ChatBubble(
                        type: BubbleType.ai,
                        text:
                            'Take your time to read the explanation above. '
                            'Tap "Got it — Let\'s Quiz!" when you\'re ready.',
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: _GotItButton(onTap: () {
                          setState(() => _quizStarted = true);
                          _scrollToBottom();
                        }),
                      ),
                    ] else ...[
                      // ── Quiz phase ─────────────────────────────────────
                      const SizedBox(height: 6),
                      ...List.generate(
                        provider.currentIndex + 1,
                        (i) => _QuestionTile(
                          index: i,
                          question: provider.questions[i].question,
                          controller: _answerCtrl[i],
                          dark: dark,
                          isActive: i == provider.currentIndex,
                          onNext: (i < provider.questions.length - 1)
                              ? () {
                                  if (_answerCtrl[i].text.trim().isEmpty) {
                                    _showSnack(
                                        'Please write an answer first.');
                                    return;
                                  }
                                  provider.nextQuestion();
                                  _scrollToBottom();
                                }
                              : null,
                        ),
                      ),

                      // ── Submit button (after last question shown) ──────
                      if (provider.isLastQuestion) ...[
                        const SizedBox(height: 16),
                        GradientButton(
                          label: provider.isLoadingFeedback
                              ? 'Checking…'
                              : 'Submit Answers',
                          icon: Icons.check_circle_outline_rounded,
                          isLoading: provider.isLoadingFeedback,
                          onPressed: provider.isLoadingFeedback
                              ? null
                              : () => _submitAnswers(provider),
                        ),
                      ],
                    ],
                  ] else if (provider.lessonStatus == AppStatus.error)
                    ErrorCard(
                      message: provider.errorMessage,
                      onRetry: () => provider.retakeSameTopic(),
                    ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar(LearningProvider provider, bool dark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new_rounded,
            color: dark ? Colors.white : AppColors.textPrimaryLight),
        onPressed: () {
          provider.reset();
          Navigator.popUntil(context, (r) => r.isFirst);
        },
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            provider.topic,
            style: GoogleFonts.inter(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: dark ? Colors.white : AppColors.textPrimaryLight,
            ),
          ),
          Text(
            'AI Lesson',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: dark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(
            dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            color: dark
                ? AppColors.textSecondaryDark
                : AppColors.primary,
          ),
          onPressed: provider.toggleDarkMode,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Progress bar
// ─────────────────────────────────────────────────────────────────────────────
class _ProgressBar extends StatelessWidget {
  final int current;
  final int total;
  final bool dark;

  const _ProgressBar(
      {required this.current, required this.total, required this.dark});

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : current / total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            total == 0 ? 'Reading…' : 'Question $current of $total',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: dark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 5,
              backgroundColor: dark
                  ? AppColors.cardDark
                  : AppColors.borderLight,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// "Got it" pill button
// ─────────────────────────────────────────────────────────────────────────────
class _GotItButton extends StatelessWidget {
  final VoidCallback onTap;
  const _GotItButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.accent],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.35),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Got it — Let's Quiz!",
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward_rounded,
                color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// A single question + answer input card
// ─────────────────────────────────────────────────────────────────────────────
class _QuestionTile extends StatelessWidget {
  final int index;
  final String question;
  final TextEditingController controller;
  final bool dark;
  final bool isActive;
  final VoidCallback? onNext;

  const _QuestionTile({
    required this.index,
    required this.question,
    required this.controller,
    required this.dark,
    required this.isActive,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI question bubble
          ChatBubble(
            type: BubbleType.ai,
            text: 'Q${index + 1}: $question',
          ),
          const SizedBox(height: 8),

          if (isActive) ...[
            // Active answer input row
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 3,
                    minLines: 1,
                    style: GoogleFonts.inter(
                      color: dark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                      fontSize: 14.5,
                    ),
                    decoration: appInputDecoration(
                      dark: dark,
                      hint: 'Type your answer…',
                    ),
                  ),
                ),
                if (onNext != null) ...[
                  const SizedBox(width: 10),
                  _NextArrow(onTap: onNext!),
                ],
              ],
            ),
          ] else ...[
            // Answered — show as a user bubble
            ChatBubble(
              type: BubbleType.user,
              text: controller.text.isNotEmpty
                  ? controller.text
                  : '(no answer)',
            ),
          ],
        ],
      ),
    );
  }
}

class _NextArrow extends StatelessWidget {
  final VoidCallback onTap;
  const _NextArrow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.accent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.arrow_forward_rounded,
            color: Colors.white, size: 22),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Slide-left page route reused here.
// ─────────────────────────────────────────────────────────────────────────────
Route _slideRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) => SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: child,
    ),
    transitionDuration: const Duration(milliseconds: 350),
  );
}
