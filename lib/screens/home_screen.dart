// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import 'input_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _cardsController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;
  late Animation<double> _cardsFade;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _cardsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _headerFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(begin: const Offset(0, -0.2), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _headerController, curve: Curves.easeOut));
    _cardsFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _cardsController, curve: Curves.easeOut),
    );

    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _cardsController.forward();
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _cardsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final appState = context.watch<AppState>();
    final isRTL = appState.locale.languageCode == 'ar';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ─── App Bar ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: SlideTransition(
                position: _headerSlide,
                child: FadeTransition(
                  opacity: _headerFade,
                  child: Row(
                    textDirection:
                        isRTL ? TextDirection.rtl : TextDirection.ltr,
                    children: [
                      // Logo
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text('🎓', style: TextStyle(fontSize: 22)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: isRTL
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.get('app_name'),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              l10n.get('powered_by'),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Action buttons
                      Row(
                        children: [
                          if (!appState.isProUser)
                            QuestionsRemainingBadge(
                              count: appState.questionsRemaining,
                              label: l10n.get('questions_left'),
                            ),
                          const SizedBox(width: 8),
                          _LanguageToggle(),
                          const SizedBox(width: 6),
                          _IconBtn(
                            icon: Icons.history_rounded,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const HistoryScreen()),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: FadeTransition(
                  opacity: _cardsFade,
                  child: Column(
                    children: [
                      const SizedBox(height: 8),

                      // ─── Greeting ─────────────────────────────────
                      _GreetingCard(l10n: l10n, isRTL: isRTL),
                      const SizedBox(height: 24),

                      // ─── Main Feature Cards ────────────────────────
                      _FeatureCard(
                        gradient: AppColors.primaryGradient,
                        icon: '✍️',
                        title: l10n.get('type_question'),
                        description: l10n.get('type_desc'),
                        delay: 0,
                        onTap: () => _navigateToInput(context, false),
                      ),
                      const SizedBox(height: 16),
                      _FeatureCard(
                        gradient: AppColors.accentGradient,
                        icon: '📸',
                        title: l10n.get('photo_homework'),
                        description: l10n.get('photo_desc'),
                        delay: 100,
                        onTap: () => _navigateToInput(context, true),
                      ),
                      const SizedBox(height: 24),

                      // ─── Subject Shortcuts ────────────────────────
                      _SubjectsRow(l10n: l10n),
                      const SizedBox(height: 24),

                      // ─── Upgrade Banner (free users) ──────────────
                      if (!appState.isProUser) _UpgradeBanner(l10n: l10n),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            // ─── AdMob Banner ─────────────────────────────────────────
            if (!appState.isProUser) const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  void _navigateToInput(BuildContext context, bool cameraMode) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) =>
            InputScreen(startWithCamera: cameraMode),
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
      ),
    );
  }
}

// ─── Greeting Card ─────────────────────────────────────────────────────────
class _GreetingCard extends StatelessWidget {
  final AppLocalizations l10n;
  final bool isRTL;
  const _GreetingCard({required this.l10n, required this.isRTL});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        children: [
          const Text('👋', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.get('greeting'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.get('app_subtitle'),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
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

// ─── Feature Card ─────────────────────────────────────────────────────────
class _FeatureCard extends StatefulWidget {
  final LinearGradient gradient;
  final String icon;
  final String title;
  final String description;
  final int delay;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.gradient,
    required this.icon,
    required this.title,
    required this.description,
    required this.delay,
    required this.onTap,
  });

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      lowerBound: 0.97,
      upperBound: 1.0,
    )..value = 1.0;
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isRTL = appState.locale.languageCode == 'ar';

    return GestureDetector(
      onTapDown: (_) {
        _hoverController.reverse();
        setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        _hoverController.forward();
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () {
        _hoverController.forward();
        setState(() => _isPressed = false);
      },
      child: ScaleTransition(
        scale: _hoverController,
        child: Container(
          decoration: BoxDecoration(
            gradient: AppColors.cardGradient,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.surfaceBorder),
            boxShadow: _isPressed
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
              children: [
                // Icon container
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: widget.gradient,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: widget.gradient.colors.first.withOpacity(0.4),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child:
                        Text(widget.icon, style: const TextStyle(fontSize: 30)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: isRTL
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        textDirection:
                            isRTL ? TextDirection.rtl : TextDirection.ltr,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.description,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                        textDirection:
                            isRTL ? TextDirection.rtl : TextDirection.ltr,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isRTL
                      ? Icons.arrow_back_ios_rounded
                      : Icons.arrow_forward_ios_rounded,
                  color: AppColors.textMuted,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Subjects Row ─────────────────────────────────────────────────────────
class _SubjectsRow extends StatefulWidget {
  final AppLocalizations l10n;
  const _SubjectsRow({required this.l10n});

  @override
  State<_SubjectsRow> createState() => _SubjectsRowState();
}

class _SubjectsRowState extends State<_SubjectsRow> {
  String _selected = 'math';

  @override
  Widget build(BuildContext context) {
    final subjects = [
      ('math', widget.l10n.get('math'), '📐'),
      ('science', widget.l10n.get('science'), '🔬'),
      ('arabic', widget.l10n.get('arabic'), '📖'),
      ('history', widget.l10n.get('history_sub'), '🏛️'),
      ('other', widget.l10n.get('other'), '💡'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.l10n.get('subjects'),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: subjects.map((s) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SubjectChip(
                  label: s.$2,
                  emoji: s.$3,
                  selected: _selected == s.$1,
                  onTap: () => setState(() => _selected = s.$1),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ─── Upgrade Banner ───────────────────────────────────────────────────────
class _UpgradeBanner extends StatelessWidget {
  final AppLocalizations l10n;
  const _UpgradeBanner({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1630), Color(0xFF0D1420)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          const Text('⚡', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.get('upgrade_pro'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.get('pro_desc'),
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => _showProDialog(context, l10n),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.proGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                l10n.get('upgrade_now'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showProDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('👑', style: TextStyle(fontSize: 50)),
              const SizedBox(height: 16),
              Text(
                'PRO',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  foreground: Paint()
                    ..shader = const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                    ).createShader(const Rect.fromLTWH(0, 0, 100, 40)),
                ),
              ),
              const SizedBox(height: 12),
              ...[
                '✅ إجابات غير محدودة',
                '🚫 بدون إعلانات',
                '⚡ أولوية في الاستجابة',
                '📊 إحصائيات التعلم',
              ].map((f) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(f,
                        style: const TextStyle(color: AppColors.textPrimary)),
                  )),
              const SizedBox(height: 20),
              // In production: integrate with in-app purchase
              GradientButton(
                label: '499 دج / شهر',
                gradient: AppColors.proGradient,
                onPressed: () {
                  Navigator.pop(ctx);
                  context.read<AppState>().setProUser(true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(l10n.get('pro_badge') + ' activated!')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Small helpers ────────────────────────────────────────────────────────
class _LanguageToggle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final langs = ['ar', 'fr', 'en'];
    final icons = ['🇩🇿', '🇫🇷', '🇬🇧'];
    final currentIndex = langs.indexOf(appState.locale.languageCode);

    return GestureDetector(
      onTap: () {
        final next = (currentIndex + 1) % langs.length;
        appState.setLanguage(langs[next]);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          children: [
            Text(icons[currentIndex], style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 4),
            Text(
              langs[currentIndex].toUpperCase(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Icon(icon, color: AppColors.textSecondary, size: 20),
      ),
    );
  }
}
