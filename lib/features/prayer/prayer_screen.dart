import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/services/location_service.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'prayer_service.dart';
import 'widgets/dynamic_sky_hero_card.dart';
import 'widgets/location_permission_card.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  late DateTime _now;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  IconData _prayerIcon(PrayerType type) {
    switch (type) {
      case PrayerType.fajr:
        return Icons.wb_twilight_rounded;
      case PrayerType.sunrise:
        return Icons.wb_sunny_outlined;
      case PrayerType.dhuhr:
        return Icons.light_mode_rounded;
      case PrayerType.asr:
        return Icons.sunny_snowing;
      case PrayerType.maghrib:
        return Icons.nights_stay_outlined;
      case PrayerType.isha:
        return Icons.bedtime_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final strings = app.strings;
    final locationCtrl = LocationScope.of(context);
    final loc = locationCtrl.location;
    final colors = context.qiblaColors;

    final snapshot = PrayerService.compute(
      latitude: loc.latitude,
      longitude: loc.longitude,
      now: _now,
    );
    final remaining = snapshot.remainingFrom(_now);

    final formattedDate = DateFormat.yMMMMEEEEd(
      app.language.locale.toString(),
    ).format(_now);

    return RefreshIndicator(
      color: colors.accent,
      onRefresh: () => locationCtrl.refreshLocation(requestPermission: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          // Dynamic Sky Hero Card
          DynamicSkyHeroCard(
            snapshot: snapshot,
            remaining: remaining,
            cityName: locationCtrl.isLoading
                ? strings.detectingLocation
                : loc.cityName,
            isFallbackLocation: loc.isFallback,
            strings: strings,
            onRefreshLocation: () =>
                locationCtrl.refreshLocation(requestPermission: true),
          )
              .animate()
              .fadeIn(duration: 550.ms, curve: Curves.easeOutExpo)
              .slideY(
                begin: 0.08,
                end: 0,
                duration: 550.ms,
                curve: Curves.easeOutExpo,
              ),

          // Friendly location permission card when denied or GPS disabled
          if (locationCtrl.needsPermissionAction) ...[
            const SizedBox(height: 16),
            LocationPermissionCard(
              accessState: locationCtrl.state,
              strings: strings,
              onRequestPermission: () =>
                  locationCtrl.refreshLocation(requestPermission: true),
              onOpenSettings: locationCtrl.openSettings,
            )
                .animate()
                .fadeIn(duration: 450.ms, curve: Curves.easeOutExpo),
          ],

          const SizedBox(height: 26),

          // Schedule Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.todayScheduleTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formattedDate,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            color: colors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  strings.calculationMethodLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Staggered Prayer Times List
          ...List.generate(snapshot.entries.length, (index) {
            final entry = snapshot.entries[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _PrayerRowCard(
                icon: _prayerIcon(entry.type),
                name: entry.label(strings),
                time: DateFormat('HH:mm').format(entry.time),
                isNext: entry.isNext,
                isPassed: entry.isPassed,
                nextBadgeText: strings.nowActiveBadge,
              )
                  .animate(delay: Duration(milliseconds: 80 + index * 55))
                  .fadeIn(duration: 480.ms, curve: Curves.easeOutExpo)
                  .slideY(
                    begin: 0.14,
                    end: 0,
                    duration: 480.ms,
                    curve: Curves.easeOutExpo,
                  ),
            );
          }),
        ],
      ),
    );
  }
}

class _PrayerRowCard extends StatelessWidget {
  const _PrayerRowCard({
    required this.icon,
    required this.name,
    required this.time,
    required this.isNext,
    required this.isPassed,
    required this.nextBadgeText,
  });

  final IconData icon;
  final String name;
  final String time;
  final bool isNext;
  final bool isPassed;
  final String nextBadgeText;

  @override
  Widget build(BuildContext context) {
    final colors = context.qiblaColors;
    final surface = Theme.of(context).colorScheme.surface;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutExpo,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: isNext ? colors.accent.withValues(alpha: 0.09) : surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: isNext ? colors.accent : colors.border,
          width: isNext ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isNext
                  ? colors.accent.withValues(alpha: 0.16)
                  : colors.surfaceSubtle,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isNext
                  ? colors.accent
                  : isPassed
                      ? colors.textTertiary
                      : colors.textSecondary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Row(
              children: [
                Text(
                  name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: isNext ? FontWeight.w700 : FontWeight.w600,
                        color: isPassed
                            ? colors.textSecondary
                            : colors.textPrimary,
                      ),
                ),
                if (isNext) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colors.accent,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      nextBadgeText,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            time,
            style: AppTheme.tabular(
              Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: isNext ? FontWeight.w700 : FontWeight.w600,
                    color: isNext
                        ? colors.accent
                        : isPassed
                            ? colors.textTertiary
                            : colors.textPrimary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
