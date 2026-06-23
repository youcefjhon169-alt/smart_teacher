// lib/screens/input_screen.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../services/gemini_service.dart';
import '../services/ad_service.dart';
import '../widgets/common_widgets.dart';
import 'result_screen.dart';

class InputScreen extends StatefulWidget {
  final bool startWithCamera;

  const InputScreen({super.key, this.startWithCamera = false});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  File? _selectedImage;
  Uint8List? _imageBytes;
  bool _isLoading = false;
  String _selectedSubject = 'math';
  late AnimationController _fabController;
  late Animation<double> _fabScale;
  bool _isTextMode = true;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      lowerBound: 0,
      upperBound: 1,
    )..value = 1;
    _fabScale =
        CurvedAnimation(parent: _fabController, curve: Curves.elasticOut);

    if (widget.startWithCamera) {
      _isTextMode = false;
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _pickImage(ImageSource.camera));
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    _fabController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1200,
    );
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImage = File(pickedFile.path);
        _imageBytes = bytes;
        _isTextMode = false;
      });
    }
  }

  Future<void> _solve() async {
    final l10n = AppLocalizations.of(context);
    final appState = context.read<AppState>();

    final hasText = _textController.text.trim().isNotEmpty;
    final hasImage = _imageBytes != null;

    if (!hasText && !hasImage) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.get('error_empty'))),
      );
      return;
    }

    if (appState.hasReachedDailyLimit) {
      _showLimitDialog(l10n);
      return;
    }

    // Track request count + show interstitial if needed
    AdService.instance.onRequestMade();

    setState(() => _isLoading = true);

    try {
      final allowed = await appState.incrementRequestCount();
      if (!allowed) {
        _showLimitDialog(l10n);
        return;
      }

      String answer;
      if (hasImage) {
        answer = await GeminiService.solveFromImage(
          imageBytes: _imageBytes!,
          languageCode: appState.locale.languageCode,
          subject: _selectedSubject,
          additionalText: _textController.text.trim(),
        );
      } else {
        answer = await GeminiService.askQuestion(
          question: _textController.text.trim(),
          languageCode: appState.locale.languageCode,
          subject: _selectedSubject,
        );
      }

      // Save to history
      appState.addToHistory(HistoryItem(
        question: hasText
            ? _textController.text.trim()
            : '📸 ${l10n.get('image_selected')}',
        answer: answer,
        timestamp: DateTime.now(),
        wasImage: hasImage,
        subject: _selectedSubject,
      ));

      if (mounted) {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (_, animation, __) => ResultScreen(
              question: hasText
                  ? _textController.text.trim()
                  : l10n.get('image_selected'),
              answer: answer,
              wasImage: hasImage,
              imageBytes: _imageBytes,
            ),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 300),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.get('error_api')}: ${e.toString()}'),
            backgroundColor: AppColors.accentWarm,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showLimitDialog(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('⚡',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 40)),
        content: Text(
          l10n.get('daily_limit'),
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: AppColors.textPrimary, fontFamily: 'Cairo'),
        ),
        actions: [
          GradientButton(
            label: l10n.get('upgrade_now'),
            gradient: AppColors.proGradient,
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AppState>().setProUser(true);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final appState = context.watch<AppState>();
    final isRTL = appState.locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: Icon(
            isRTL
                ? Icons.arrow_forward_ios_rounded
                : Icons.arrow_back_ios_rounded,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isTextMode ? l10n.get('type_question') : l10n.get('photo_homework'),
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        ),
        actions: [
          if (!appState.isProUser)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: QuestionsRemainingBadge(
                  count: appState.questionsRemaining,
                  label: '',
                ),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.surfaceBorder),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ─── Input Mode Toggle ─────────────────────────
                    _ModeToggle(
                      isTextMode: _isTextMode,
                      onTextMode: () => setState(() => _isTextMode = true),
                      onImageMode: () => setState(() => _isTextMode = false),
                      l10n: l10n,
                    ),
                    const SizedBox(height: 20),

                    // ─── Subject Selector ──────────────────────────
                    _SubjectSelector(
                      selected: _selectedSubject,
                      onChanged: (s) => setState(() => _selectedSubject = s),
                      l10n: l10n,
                    ),
                    const SizedBox(height: 20),

                    // ─── Text Input ────────────────────────────────
                    _TextInputArea(
                      controller: _textController,
                      focusNode: _focusNode,
                      hintText: l10n.get('hint_text'),
                      isRTL: isRTL,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),

                    // ─── Image Area ────────────────────────────────
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _isTextMode
                          ? const SizedBox.shrink()
                          : _imageBytes != null
                              ? _ImagePreview(
                                  imageBytes: _imageBytes!,
                                  onRemove: () => setState(() {
                                    _selectedImage = null;
                                    _imageBytes = null;
                                  }),
                                  l10n: l10n,
                                )
                              : _ImagePickerButtons(
                                  onCamera: () =>
                                      _pickImage(ImageSource.camera),
                                  onGallery: () =>
                                      _pickImage(ImageSource.gallery),
                                  l10n: l10n,
                                ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),

            // ─── Bottom Solve Button ───────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: const Border(
                    top: BorderSide(color: AppColors.surfaceBorder)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: GradientButton(
                label: _isLoading ? l10n.get('solving') : l10n.get('solve'),
                isLoading: _isLoading,
                onPressed: _isLoading ? null : _solve,
                gradient: AppColors.primaryGradient,
                icon: _isLoading ? null : Icons.auto_awesome_rounded,
              ),
            ),

            if (!appState.isProUser) const BannerAdWidget(),
          ],
        ),
      ),
    );
  }
}

// ─── Mode Toggle ──────────────────────────────────────────────────────────
class _ModeToggle extends StatelessWidget {
  final bool isTextMode;
  final VoidCallback onTextMode;
  final VoidCallback onImageMode;
  final AppLocalizations l10n;

  const _ModeToggle({
    required this.isTextMode,
    required this.onTextMode,
    required this.onImageMode,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
              child: _tab(
                  '✍️', l10n.get('type_question'), isTextMode, onTextMode)),
          Expanded(
              child: _tab(
                  '📸', l10n.get('photo_homework'), !isTextMode, onImageMode)),
        ],
      ),
    );
  }

  Widget _tab(String emoji, String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: active ? AppColors.primaryGradient : null,
          borderRadius: BorderRadius.circular(10),
          boxShadow: active
              ? [
                  BoxShadow(
                      color: AppColors.primary.withOpacity(0.3), blurRadius: 8)
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : AppColors.textMuted,
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  fontFamily: 'Cairo',
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Subject Selector ─────────────────────────────────────────────────────
class _SubjectSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  final AppLocalizations l10n;

  const _SubjectSelector({
    required this.selected,
    required this.onChanged,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final subjects = [
      ('math', '📐'),
      ('science', '🔬'),
      ('arabic', '📖'),
      ('history', '🏛️'),
      ('other', '💡'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.get('subject_label'),
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: subjects.map((s) {
              final label = l10n.get(s.$1 == 'history' ? 'history_sub' : s.$1);
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SubjectChip(
                  label: label,
                  emoji: s.$2,
                  selected: selected == s.$1,
                  onTap: () => onChanged(s.$1),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ─── Text Input Area ─────────────────────────────────────────────────────
class _TextInputArea extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final bool isRTL;
  final ValueChanged<String> onChanged;

  const _TextInputArea({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.isRTL,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color:
              focusNode.hasFocus ? AppColors.primary : AppColors.surfaceBorder,
          width: focusNode.hasFocus ? 1.5 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        maxLines: 6,
        minLines: 3,
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        textAlign: isRTL ? TextAlign.right : TextAlign.left,
        onChanged: onChanged,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontFamily: 'Cairo',
          height: 1.6,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 14,
            fontFamily: 'Cairo',
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(18),
        ),
      ),
    );
  }
}

// ─── Image Preview ────────────────────────────────────────────────────────
class _ImagePreview extends StatelessWidget {
  final Uint8List imageBytes;
  final VoidCallback onRemove;
  final AppLocalizations l10n;

  const _ImagePreview({
    required this.imageBytes,
    required this.onRemove,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accent.withOpacity(0.4),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          children: [
            Image.memory(
              imageBytes,
              width: double.infinity,
              fit: BoxFit.cover,
              height: 220,
            ),
            Positioned(
              top: 10,
              right: 10,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 18),
                ),
              ),
            ),
            Positioned(
              bottom: 10,
              left: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        color: Colors.white, size: 14),
                    const SizedBox(width: 5),
                    Text(
                      l10n.get('image_selected'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Image Picker Buttons ─────────────────────────────────────────────────
class _ImagePickerButtons extends StatelessWidget {
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final AppLocalizations l10n;

  const _ImagePickerButtons({
    required this.onCamera,
    required this.onGallery,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onCamera,
          child: Container(
            width: double.infinity,
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.accent.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    gradient: AppColors.accentGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt_rounded,
                      color: Colors.white, size: 28),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.get('take_photo'),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: onGallery,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.surfaceBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.photo_library_rounded,
                    color: AppColors.textSecondary, size: 20),
                const SizedBox(width: 8),
                Text(
                  l10n.get('choose_gallery'),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
