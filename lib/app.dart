import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/localization/app_language.dart';
import 'core/state/app_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/home/main_shell.dart';
import 'features/intro/intro_screen.dart';
import 'features/intro/language_selection_screen.dart';

class QiblaApp extends StatefulWidget {
  const QiblaApp({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<QiblaApp> createState() => _QiblaAppState();
}

enum _AppStage { intro, languageOnboarding, home }

class _QiblaAppState extends State<QiblaApp> {
  _AppStage _stage = _AppStage.intro;

  void _onIntroFinished() {
    if (!mounted) return;
    setState(() {
      _stage = widget.controller.hasCompletedOnboarding
          ? _AppStage.home
          : _AppStage.languageOnboarding;
    });
  }

  void _onLanguageChosen(AppLanguage _) {
    if (!mounted) return;
    setState(() => _stage = _AppStage.home);
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: widget.controller,
      child: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final lang = widget.controller.language;
          return MaterialApp(
            title: 'Qibla.',
            debugShowCheckedModeBanner: false,
            locale: lang.locale,
            supportedLocales:
                AppLanguage.values.map((e) => e.locale).toList(),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            themeMode: widget.controller.themeMode,
            theme: AppTheme.light(lang),
            darkTheme: AppTheme.dark(lang),
            home: Directionality(
              textDirection: lang.textDirection,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 520),
                switchInCurve: Curves.easeOutExpo,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.985, end: 1.0)
                          .animate(animation),
                      child: child,
                    ),
                  );
                },
                child: switch (_stage) {
                  _AppStage.intro => IntroScreen(
                      key: const ValueKey('intro'),
                      onFinished: _onIntroFinished,
                    ),
                  _AppStage.languageOnboarding => LanguageSelectionScreen(
                      key: const ValueKey('language_onboarding'),
                      onLanguageSelected: _onLanguageChosen,
                    ),
                  _AppStage.home => const MainShell(
                      key: ValueKey('main_shell'),
                    ),
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
