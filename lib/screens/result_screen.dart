// screens/result_screen.dart
//
// Displays the full session result:
//   • Animated score badge
//   • Motivational message
//   • Per-question feedback cards (correct / incorrect)
//   • "Try another topic" and "Retake this topic" buttons

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/learning_model.dart';
import '../providers/learning_provider.dart';
import '../widgets/chat_bubble.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _scoreCtrl;
  late Animation<double> _scoreScale;

  @override
  void initState() {
    super.initState();
    _scoreCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _scoreScale =
        CurvedAnimation(parent: _scoreCtrl, curve: Curves.elasticOut);
    _scoreCtrl.forward();
  }

  @override
  void dispose() {
    _scoreCtrl.dispose();
    super.dispose();
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LearningProvider>();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final session = provider.session;

    // Safety guard — shouldn't happen in normal flow.
    if (session == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, size: 52),
              const SizedBox(height: 12),
              const Text('No session data found.'),
              TextButton(
                onPressed: () {
                  provider.reset();
                  Navigator.popUntil(context, (r) => r.isFirst);
                },
                child: const Text('Start over'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: dark ? AppColors.bgDark : AppColors.bgLight,
      appBar: _buildAppBar(provider, dark),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          children: [
            // ── Score badge ───────────────────────────────────────────────
            ScaleTransition(
              scale: _scoreScale,
              child: Center(
                child: ScoreBadge(
                    score: session.score, total: session.total),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                _motivation(session.scorePercent),
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: dark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                'Topic: ${session.content.topic}',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: dark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
            ),

            const SizedBox(height: 28),
            SectionHeading('Answer Review'),

            // ── Per-question cards ────────────────────────────────────────
            ...session.results.asMap().entries.map(
              (e) => _FeedbackCard(
                index: e.key,
                result: e.value,
                dark: dark,
              ),
            ),

            const SizedBox(height: 28),

            // ── CTA buttons ───────────────────────────────────────────────
            GradientButton(
              label: 'Try Another Topic',
              icon: Icons.explore_rounded,
              onPressed: () {
                provider.reset();
                Navigator.popUntil(context, (r) => r.isFirst);
              },
            ),
            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: () async {
                // Retake the same topic: pop back to input, then re-fetch.
                Navigator.popUntil(context, (r) => r.isFirst);
                await provider.retakeSameTopic();
                if (!mounted) return;
                if (provider.lessonStatus == AppStatus.success) {
                  Navigator.push(
                    context,
                    _fadeRoute(
                      const _RetakePlaceholder(),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.replay_rounded),
              label: Text(
                'Retake "${session.content.topic}"',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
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
      automaticallyImplyLeading: false,
      title: Text(
        'Results',
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w700,
          fontSize: 22,
          color: dark ? Colors.white : AppColors.textPrimaryLight,
        ),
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

  String _motivation(int pct) {
    if (pct == 100) return 'Perfect score! You\'re a genius! 🏆';
    if (pct >= 80) return 'Excellent work — almost there! 🌟';
    if (pct >= 60) return 'Great effort! Keep practising! 👍';
    if (pct >= 40) return 'Good try! Review and retry! 📖';
    return 'Don\'t give up — every expert was once a beginner! 💪';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Per-question feedback card
// ─────────────────────────────────────────────────────────────────────────────
class _FeedbackCard extends StatelessWidget {
  final int index;
  final AnswerResult result;
  final bool dark;

  const _FeedbackCard({
    required this.index,
    required this.result,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    final ok = result.isCorrect;
    final accent = ok ? AppColors.success : AppColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: dark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(dark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card header ─────────────────────────────────────────────────
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.08),
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    ok
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: accent,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Question ${index + 1}',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: dark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                ),
                _Pill(
                  label: ok ? '✓ Correct' : '✗ Incorrect',
                  color: accent,
                ),
              ],
            ),
          ),

          // ── Body ─────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Row(
                  icon: Icons.help_outline_rounded,
                  iconColor: AppColors.textSecondaryLight,
                  label: 'Question',
                  value: result.question.question,
                  dark: dark,
                ),
                const SizedBox(height: 8),
                _Row(
                  icon: Icons.edit_note_rounded,
                  iconColor: AppColors.primary,
                  label: 'Your answer',
                  value: result.userAnswer.isEmpty
                      ? '(no answer provided)'
                      : result.userAnswer,
                  dark: dark,
                ),
                const SizedBox(height: 8),
                _Row(
                  icon: Icons.lightbulb_outline_rounded,
                  iconColor: AppColors.warning,
                  label: 'Expected',
                  value: result.question.answer,
                  dark: dark,
                ),
                const SizedBox(height: 12),
                // AI feedback chip
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.auto_awesome_rounded,
                          size: 15,
                          color: AppColors.accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          result.feedback,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: dark
                                ? AppColors.textSecondaryDark
                                : AppColors.textPrimaryLight,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Small helper widgets ──────────────────────────────────────────────────────

class _Pill extends StatelessWidget {
  final String label;
  final Color color;

  const _Pill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final bool dark;

  const _Row({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: dark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: dark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
        ),
      ],
    );
  }
}

// Placeholder used when retaking — immediately replaced by LearningScreen
// in a real implementation after the provider emits success.
class _RetakePlaceholder extends StatelessWidget {
  const _RetakePlaceholder();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

Route _fadeRoute(Widget page) => PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, c) =>
          FadeTransition(opacity: a, child: c),
      transitionDuration: const Duration(milliseconds: 300),
    );
