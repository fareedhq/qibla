import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/prayer/prayer_service.dart';
import '../localization/app_language.dart';
import '../localization/app_strings.dart';

/// Application-wide state controller for language, theme mode, calculation method, and onboarding persistence.
class AppController extends ChangeNotifier {
  static const _keyLanguage = 'qibla_language_code';
  static const _keyThemeMode = 'qibla_theme_mode';
  static const _keyOnboardingDone = 'qibla_onboarding_done';
  static const _keyCalcMethod = 'qibla_calc_method';

  AppLanguage _language = AppLanguage.id;
  ThemeMode _themeMode = ThemeMode.system;
  PrayerCalculationMethod _calculationMethod = PrayerCalculationMethod.kemenag;
  bool _hasCompletedOnboarding = false;
  bool _initialized = false;

  AppLanguage get language => _language;
  AppStrings get strings => AppStrings.of(_language);
  ThemeMode get themeMode => _themeMode;
  PrayerCalculationMethod get calculationMethod => _calculationMethod;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get initialized => _initialized;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString(_keyLanguage);
    if (savedLang != null) {
      _language = AppLanguage.fromCode(savedLang);
    }

    final savedTheme = prefs.getString(_keyThemeMode);
    _themeMode = switch (savedTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    _calculationMethod = PrayerCalculationMethod.fromCode(
      prefs.getString(_keyCalcMethod),
    );

    _hasCompletedOnboarding = prefs.getBool(_keyOnboardingDone) ?? false;
    _initialized = true;
    notifyListeners();
  }

  Future<void> setCalculationMethod(PrayerCalculationMethod method) async {
    if (_calculationMethod == method) return;
    _calculationMethod = method;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCalcMethod, method.code);
  }

  Future<void> setLanguage(
    AppLanguage lang, {
    bool completeOnboarding = false,
  }) async {
    _language = lang;
    if (completeOnboarding) {
      _hasCompletedOnboarding = true;
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, lang.code);
    if (completeOnboarding) {
      await prefs.setBool(_keyOnboardingDone, true);
    }
  }

  Future<void> toggleThemeMode(Brightness currentPlatformBrightness) async {
    final currentlyDark = _themeMode == ThemeMode.dark ||
        (_themeMode == ThemeMode.system &&
            currentPlatformBrightness == Brightness.dark);

    _themeMode = currentlyDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyThemeMode,
      _themeMode == ThemeMode.dark ? 'dark' : 'light',
    );
  }
}

/// InheritedNotifier wrapper to access [AppController] cleanly anywhere in the widget tree.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found in context');
    return scope!.notifier!;
  }
}
