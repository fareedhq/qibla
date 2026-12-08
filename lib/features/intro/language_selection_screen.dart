import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/localization/app_language.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Interactive onboarding & language selection screen with staggered entrance,
/// subtle scale micro-interaction, haptic feedback, and SharedPreferences persistence.
class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({
    super.key,
    required this.onLanguageSelected,
    this.isModal = false,
  });

  final ValueChanged<AppLanguage> onLanguageSelected;
  final bool isModal;

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  AppLanguage? _tappedLanguage;

  Future<void> _handleSelect(AppLanguage lang) async {
    if (_tappedLanguage != null) return;
    setState(() => _tappedLanguage = lang);
    HapticFeedback.lightImpact();

    final controller = AppScope.of(context);
    await controller.setLanguage(lang, completeOnboarding: true);

    await Future.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    widget.onLanguageSelected(lang);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final strings = controller.strings;
    final colors = context.qiblaColors;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Qibla',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.6,
                            ),
                      ),
                      Text(
                        '.',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.accent,
                            ),
                      ),
                    ],
                  ),
                  if (widget.isModal)
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: colors.surfaceSubtle,
                        foregroundColor: colors.textPrimary,
                      ),
                    ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 450.ms, curve: Curves.easeOutExpo),
              const Spacer(flex: 2),
              Text(
                strings.chooseLanguageTitle,
                style: Theme.of(context).textTheme.displayMedium,
              )
                  .animate(delay: 80.ms)
                  .fadeIn(duration: 550.ms, curve: Curves.easeOutExpo)
                  .slideY(
                    begin: 0.2,
                    end: 0,
                    duration: 550.ms,
                    curve: Curves.easeOutExpo,
                  ),
              const SizedBox(height: 10),
              Text(
                strings.chooseLanguageSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
              )
                  .animate(delay: 150.ms)
                  .fadeIn(duration: 550.ms, curve: Curves.easeOutExpo)
                  .slideY(
                    begin: 0.2,
                    end: 0,
                    duration: 550.ms,
                    curve: Curves.easeOutExpo,
                  ),
              const SizedBox(height: 32),
              ...List.generate(AppLanguage.values.length, (index) {
                final lang = AppLanguage.values[index];
                final isSelected = _tappedLanguage == lang ||
                    (_tappedLanguage == null &&
                        widget.isModal &&
                        controller.language == lang);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _LanguageCard(
                    language: lang,
                    isSelected: isSelected,
                    isPressed: _tappedLanguage == lang,
                    onTap: () => _handleSelect(lang),
                  )
                      .animate(delay: Duration(milliseconds: 220 + index * 95))
                      .fadeIn(duration: 600.ms, curve: Curves.easeOutExpo)
                      .slideY(
                        begin: 0.22,
                        end: 0,
                        duration: 600.ms,
                        curve: Curves.easeOutExpo,
                      ),
                );
              }),
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatefulWidget {
  const _LanguageCard({
    required this.language,
    required this.isSelected,
    required this.isPressed,
    required this.onTap,
  });

  final AppLanguage language;
  final bool isSelected;
  final bool isPressed;
  final VoidCallback onTap;

  @override
  State<_LanguageCard> createState() => _LanguageCardState();
}

class _LanguageCardState extends State<_LanguageCard> {
  bool _holding = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.qiblaColors;
    final surface = Theme.of(context).colorScheme.surface;
    final isArabic = widget.language == AppLanguage.ar;
    final active = widget.isSelected || _holding;

    return GestureDetector(
      onTapDown: (_) => setState(() => _holding = true),
      onTapCancel: () => setState(() => _holding = false),
      onTapUp: (_) => setState(() => _holding = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: (widget.isPressed || _holding) ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutExpo,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutExpo,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          decoration: BoxDecoration(
            color: active
                ? colors.accent.withValues(alpha: 0.08)
                : surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            border: Border.all(
              color: active ? colors.accent : colors.border,
              width: active ? 1.6 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active
                      ? colors.accent.withValues(alpha: 0.16)
                      : colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  widget.language.code.toUpperCase(),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: active ? colors.accent : colors.textSecondary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.language.nativeName,
                      style: isArabic
                          ? AppTheme.arabicText(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                              height: 1.35,
                            )
                          : Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.language.greeting,
                      style: isArabic
                          ? AppTheme.arabicText(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: colors.textSecondary,
                              height: 1.4,
                            )
                          : Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colors.textSecondary,
                              ),
                    ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? colors.accent : Colors.transparent,
                  border: Border.all(
                    color: active ? colors.accent : colors.border,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  active
                      ? Icons.check_rounded
                      : Icons.arrow_forward_rounded,
                  size: 16,
                  color: active ? Colors.white : colors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
