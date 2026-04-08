// screens/input_screen.dart
//
// Landing screen. The user picks or types a topic, validates it, and triggers
// the lesson fetch. No business logic lives here — everything is delegated
// to LearningProvider.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/learning_provider.dart';
import '../widgets/chat_bubble.dart';
import 'learning_screen.dart';

// Curated topic chips shown below the text field.
const _kSuggestions = [
  ('📐', 'Maths'),
  ('🔬', 'Science'),
  ('⚗️', 'Chemistry'),
  ('🧬', 'Biology'),
  ('⚡', 'Physics'),
  ('🌍', 'Geography'),
  ('📜', 'History'),
  ('💻', 'Computer Science'),
  ('🧬', 'DNA'),
  ('🌊', 'Water Cycle'),
  ('🪐', 'Solar System'),
  ('🌌', 'Gravity'),
  ('📖', 'English'),
  ('➗', 'Fractions'),
];

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  late AnimationController _heroCtrl;
  late Animation<double> _heroFade;
  late Animation<Offset> _heroSlide;

  @override
  void initState() {
    super.initState();
    _heroCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 650));
    _heroFade =
        CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOut);
    _heroSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOutCubic));
    _heroCtrl.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _heroCtrl.dispose();
    super.dispose();
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _startLearning() async {
    if (!_formKey.currentState!.validate()) return;
    _focusNode.unfocus();

    final provider = context.read<LearningProvider>();
    await provider.startLesson(_controller.text);
    if (!mounted) return;

    if (provider.lessonStatus == AppStatus.success) {
      Navigator.push(
        context,
        _slideRoute(const LearningScreen()),
      );
    } else if (provider.lessonStatus == AppStatus.error) {
      _showSnack(provider.errorMessage, isError: true);
    }
  }

  void _pickSuggestion(String label) {
    _controller.text = label;
    setState(() {});
    _focusNode.unfocus();
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LearningProvider>();
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          dark ? AppColors.bgDark : AppColors.bgLight,
      appBar: _buildAppBar(provider, dark),
      body: GestureDetector(
        onTap: _focusNode.unfocus,
        behavior: HitTestBehavior.opaque,
        child: SafeArea(
          child: FadeTransition(
            opacity: _heroFade,
            child: SlideTransition(
              position: _heroSlide,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeroHeader(dark: dark),
                    const SizedBox(height: 28),
                    _buildTopicField(provider, dark),
                    const SizedBox(height: 20),
                    _buildSuggestions(dark),
                    const SizedBox(height: 30),
                    GradientButton(
                      label: 'Start Learning',
                      icon: Icons.rocket_launch_rounded,
                      isLoading: provider.isLoadingLesson,
                      onPressed:
                          provider.isLoadingLesson ? null : _startLearning,
                    ),
                    const SizedBox(height: 20),
                    _InfoTile(dark: dark),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(LearningProvider provider, bool dark) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      actions: [
        IconButton(
          tooltip: dark ? 'Light mode' : 'Dark mode',
          icon: Icon(
            dark
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
            color: dark
                ? AppColors.textSecondaryDark
                : AppColors.primary,
          ),
          onPressed: provider.toggleDarkMode,
        ),
      ],
    );
  }

  Widget _buildTopicField(LearningProvider provider, bool dark) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Topic',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: dark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _controller,
            focusNode: _focusNode,
            enabled: !provider.isLoadingLesson,
            textCapitalization: TextCapitalization.sentences,
            style: GoogleFonts.inter(
              fontSize: 15,
              color: dark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
            decoration: appInputDecoration(
              dark: dark,
              hint: 'e.g. Fractions, DNA, World War II…',
              prefix: const Icon(Icons.search_rounded,
                  color: AppColors.primary),
              suffix: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _controller.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
            onChanged: (_) => setState(() {}),
            onFieldSubmitted: (_) => _startLearning(),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Please enter a topic to get started.';
              }
              if (v.trim().length < 2) {
                return 'Topic must be at least 2 characters.';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(bool dark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick topics',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: dark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _kSuggestions
              .map((s) => _Chip(
                    emoji: s.$1,
                    label: s.$2,
                    dark: dark,
                    onTap: () => _pickSuggestion(s.$2),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets private to this screen
// ─────────────────────────────────────────────────────────────────────────────

class _HeroHeader extends StatelessWidget {
  final bool dark;
  const _HeroHeader({required this.dark});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.45),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.auto_awesome_rounded,
              color: Colors.white, size: 30),
        ),
        const SizedBox(height: 20),
        Text(
          'AI Tutor',
          style: GoogleFonts.inter(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: dark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'What would you like to learn today?',
          style: GoogleFonts.inter(
            fontSize: 16,
            color: dark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String emoji;
  final String label;
  final bool dark;
  final VoidCallback onTap;

  const _Chip({
    required this.emoji,
    required this.label,
    required this.dark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: dark
              ? AppColors.cardDark
              : AppColors.primary.withOpacity(0.07),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: dark
                ? AppColors.borderDark
                : AppColors.primary.withOpacity(0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final bool dark;
  const _InfoTile({required this.dark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark
            ? AppColors.primary.withOpacity(0.1)
            : AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded,
              color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Works completely offline — no internet required.',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Page route with a horizontal slide transition.
// ─────────────────────────────────────────────────────────────────────────────
Route _slideRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 350),
  );
}
