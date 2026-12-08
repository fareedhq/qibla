import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/location_service.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/app_colors.dart';
import '../intro/language_selection_screen.dart';
import '../prayer/adzan_service.dart';
import '../prayer/prayer_screen.dart';
import '../prayer/prayer_tracker_controller.dart';
import '../qibla/qibla_screen.dart';
import '../tasbih/tasbih_screen.dart';

/// Main 3-tab shell with minimalist header (brand, language switcher, OLED theme toggle)
/// and a Floating Glass Bottom Navigation Bar.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final LocationController _locationController = LocationController();
  final AdzanController _adzanController = AdzanController();
  final PrayerTrackerController _trackerController = PrayerTrackerController();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _locationController.addListener(_rescheduleAdzan);
    _initServices();
  }

  Future<void> _initServices() async {
    await Future.wait([
      _adzanController.initialize(),
      _trackerController.load(),
    ]);
    await _locationController.initialize();
    _rescheduleAdzan();
  }

  void _rescheduleAdzan() {
    if (!mounted) return;
    final loc = _locationController.location;
    final app = AppScope.of(context);
    _adzanController.scheduleUpcomingPrayers(
      latitude: loc.latitude,
      longitude: loc.longitude,
      cityName: loc.cityName,
      strings: app.strings,
      method: app.calculationMethod,
    );
  }

  @override
  void dispose() {
    _locationController.removeListener(_rescheduleAdzan);
    _locationController.dispose();
    _adzanController.dispose();
    _trackerController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _currentIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  void _openLanguageSelector() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (context, animation, _) => LanguageSelectionScreen(
          isModal: true,
          onLanguageSelected: (_) => Navigator.of(context).pop(),
        ),
        transitionsBuilder: (context, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutExpo,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final strings = app.strings;
    final colors = context.qiblaColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LocationScope(
      controller: _locationController,
      child: AdzanScope(
        controller: _adzanController,
        child: PrayerTrackerScope(
          controller: _trackerController,
          child: Scaffold(
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Clean editorial top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Qibla',
                          style:
                              Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.9,
                                  ),
                        ),
                        Text(
                          '.',
                          style:
                              Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colors.accent,
                                  ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Language Switcher Pill
                    Tooltip(
                      message: strings.switchLanguageTooltip,
                      child: InkWell(
                        onTap: _openLanguageSelector,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: colors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.translate_rounded,
                                size: 15,
                                color: colors.textSecondary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                app.language.code.toUpperCase(),
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Light / OLED Dark Theme Toggle
                    Tooltip(
                      message: strings.switchThemeTooltip,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          app.toggleThemeMode(
                            MediaQuery.platformBrightnessOf(context),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 38,
                          height: 36,
                          decoration: BoxDecoration(
                            color: colors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: colors.border),
                          ),
                          child: Icon(
                            isDark
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                            size: 18,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Active Tab Content (IndexedStack preserves sensor & countdown state)
              Expanded(
                child: IndexedStack(
                  index: _currentIndex,
                  children: const [
                    PrayerScreen(),
                    QiblaScreen(),
                    TasbihScreen(),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _FloatingGlassNavBar(
          currentIndex: _currentIndex,
          onTap: _selectTab,
          items: [
            _NavItemData(
              icon: Icons.schedule_rounded,
              activeIcon: Icons.watch_later_rounded,
              label: strings.tabPrayer,
            ),
            _NavItemData(
              icon: Icons.explore_outlined,
              activeIcon: Icons.explore_rounded,
              label: strings.tabQibla,
            ),
            _NavItemData(
              icon: Icons.adjust_rounded,
              activeIcon: Icons.radio_button_checked_rounded,
              label: strings.tabTasbih,
            ),
          ],
          ),
        ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class _FloatingGlassNavBar extends StatelessWidget {
  const _FloatingGlassNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<_NavItemData> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.qiblaColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: colors.glassFill,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: colors.glassBorder, width: 1.1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final active = index == currentIndex;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onTap(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutExpo,
                        decoration: BoxDecoration(
                          color: active
                              ? colors.accent.withValues(alpha: 0.14)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              active ? item.activeIcon : item.icon,
                              size: 22,
                              color: active
                                  ? colors.accent
                                  : colors.textTertiary,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: active
                                        ? colors.accent
                                        : colors.textTertiary,
                                    fontWeight: active
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
