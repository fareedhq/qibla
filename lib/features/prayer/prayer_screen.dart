import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/services/location_service.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/hijri_date.dart';
import 'adzan_service.dart';
import 'prayer_service.dart';
import 'prayer_tracker_controller.dart';
import 'widgets/dynamic_sky_hero_card.dart';
import 'widgets/location_permission_card.dart';
import 'widgets/prayer_settings_sheet.dart';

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
      final now = DateTime.now();
      setState(() => _now = now);

      final app = AppScope.of(context);
      final loc = LocationScope.of(context).location;
      final snapshot = PrayerService.compute(
        latitude: loc.latitude,
        longitude: loc.longitude,
        now: now,
        method: app.calculationMethod,
      );
      AdzanScope.of(context).checkForegroundPrayerTrigger(
        snapshot: snapshot,
        now: now,
      );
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
    final adzanCtrl = AdzanScope.of(context);
    final trackerCtrl = PrayerTrackerScope.of(context);
    final loc = locationCtrl.location;
    final colors = context.qiblaColors;
    final surface = Theme.of(context).colorScheme.surface;

    final snapshot = PrayerService.compute(
      latitude: loc.latitude,
      longitude: loc.longitude,
      now: _now,
      method: app.calculationMethod,
    );
    final remaining = snapshot.remainingFrom(_now);
    final hijriText = HijriDate.fromGregorian(_now).format(app.language);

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
          // Dynamic Sky Hero Card with Offline Hijri Date
          DynamicSkyHeroCard(
            snapshot: snapshot,
            remaining: remaining,
            cityName: locationCtrl.isLoading
                ? strings.detectingLocation
                : loc.cityName,
            hijriDateText: hijriText,
            isFallbackLocation: loc.isFallback,
            strings: strings,
            onRefreshLocation: () => PrayerSettingsSheet.show(context),
          )
              .animate()
              .fadeIn(duration: 550.ms, curve: Curves.easeOutExpo)
              .slideY(
                begin: 0.08,
                end: 0,
                duration: 550.ms,
                curve: Curves.easeOutExpo,
              ),

          const SizedBox(height: 14),

          // Minimalist Adzan Status & Test/Stop Player Bar
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutExpo,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: adzanCtrl.isPlaying
                  ? colors.accent.withValues(alpha: 0.1)
                  : surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: adzanCtrl.isPlaying ? colors.accent : colors.border,
                width: adzanCtrl.isPlaying ? 1.4 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: adzanCtrl.isPlaying
                        ? colors.accent
                        : colors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    adzanCtrl.isPlaying
                        ? Icons.graphic_eq_rounded
                        : Icons.notifications_active_outlined,
                    size: 20,
                    color: adzanCtrl.isPlaying ? Colors.white : colors.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        adzanCtrl.isPlaying
                            ? strings.adzanPlayingStatus
                            : (adzanCtrl.enabledCount > 0
                                ? '${strings.adzanScheduledSummary} (${adzanCtrl.enabledCount}/5)'
                                : strings.adzanAllMutedSummary),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: adzanCtrl.isPlaying
                                  ? colors.accent
                                  : colors.textPrimary,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        app.calculationMethod.label(strings),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    adzanCtrl.toggleTestAdzan(
                      cityName: loc.cityName,
                      strings: strings,
                    );
                  },
                  icon: Icon(
                    adzanCtrl.isPlaying
                        ? Icons.stop_rounded
                        : Icons.play_arrow_rounded,
                    size: 18,
                  ),
                  label: Text(
                    adzanCtrl.isPlaying
                        ? strings.adzanStopButton
                        : strings.adzanTestButton,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: adzanCtrl.isPlaying
                        ? AppColors.danger.withValues(alpha: 0.14)
                        : colors.accent.withValues(alpha: 0.14),
                    foregroundColor: adzanCtrl.isPlaying
                        ? AppColors.danger
                        : colors.accent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          )
              .animate(delay: 50.ms)
              .fadeIn(duration: 450.ms, curve: Curves.easeOutExpo),

          const SizedBox(height: 12),

          // Daily Prayer Tracker Summary Card (Pillars-inspired)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(
                color: trackerCtrl.isAllCompleted
                    ? colors.accent
                    : colors.border,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        trackerCtrl.isAllCompleted
                            ? strings.trackerAllDone
                            : strings.trackerTitle,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: trackerCtrl.isAllCompleted
                                  ? colors.accent
                                  : colors.textPrimary,
                            ),
                      ),
                    ),
                    if (trackerCtrl.streakDays > 0) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.amber.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 13,
                              color: colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              strings.trackerStreakLabel(trackerCtrl.streakDays),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: colors.amber,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      '${trackerCtrl.completedCount}/${trackerCtrl.totalCount}',
                      style: AppTheme.tabular(
                        Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: colors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      end: trackerCtrl.completedCount / trackerCtrl.totalCount,
                    ),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutExpo,
                    builder: (context, value, _) {
                      return LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: colors.surfaceSubtle,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors.accent,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          )
              .animate(delay: 90.ms)
              .fadeIn(duration: 450.ms, curve: Curves.easeOutExpo),

          // Friendly location permission card when denied or GPS disabled
          if (locationCtrl.needsPermissionAction) ...[
            const SizedBox(height: 14),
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

          const SizedBox(height: 22),

          // Schedule Header + Method/City Settings Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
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
              Tooltip(
                message: strings.settingsTooltip,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    PrayerSettingsSheet.show(context);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.border),
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Staggered Prayer Times List with Tracker Check + Adzan Bell
          ...List.generate(snapshot.entries.length, (index) {
            final entry = snapshot.entries[index];
            final isTrackable =
                PrayerTrackerController.trackablePrayers.contains(entry.type);
            final isCompleted = trackerCtrl.isCompleted(entry.type);
            final adzanEnabled = adzanCtrl.isEnabled(entry.type);

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _PrayerRowCard(
                icon: _prayerIcon(entry.type),
                name: entry.label(strings),
                time: DateFormat('HH:mm').format(entry.time),
                isNext: entry.isNext,
                isPassed: entry.isPassed,
                nextBadgeText: strings.nowActiveBadge,
                showControls: isTrackable,
                isCompleted: isCompleted,
                checkTooltip: strings.trackerCheckTooltip,
                onToggleCompleted: isTrackable
                    ? () {
                        HapticFeedback.lightImpact();
                        trackerCtrl.toggle(entry.type);
                      }
                    : null,
                adzanEnabled: adzanEnabled,
                adzanTooltip: adzanEnabled
                    ? strings.adzanEnabledTooltip
                    : strings.adzanMutedTooltip,
                onToggleAdzan: isTrackable
                    ? () {
                        HapticFeedback.selectionClick();
                        adzanCtrl.togglePrayerAdzan(
                          entry.type,
                          latitude: loc.latitude,
                          longitude: loc.longitude,
                          cityName: loc.cityName,
                          strings: strings,
                          method: app.calculationMethod,
                        );
                      }
                    : null,
              )
                  .animate(delay: Duration(milliseconds: 80 + index * 50))
                  .fadeIn(duration: 450.ms, curve: Curves.easeOutExpo)
                  .slideY(
                    begin: 0.14,
                    end: 0,
                    duration: 450.ms,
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
    required this.showControls,
    required this.isCompleted,
    required this.checkTooltip,
    required this.adzanEnabled,
    required this.adzanTooltip,
    this.onToggleCompleted,
    this.onToggleAdzan,
  });

  final IconData icon;
  final String name;
  final String time;
  final bool isNext;
  final bool isPassed;
  final String nextBadgeText;
  final bool showControls;
  final bool isCompleted;
  final String checkTooltip;
  final bool adzanEnabled;
  final String adzanTooltip;
  final VoidCallback? onToggleCompleted;
  final VoidCallback? onToggleAdzan;

  @override
  Widget build(BuildContext context) {
    final colors = context.qiblaColors;
    final surface = Theme.of(context).colorScheme.surface;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutExpo,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
          // Tracker check circle (or icon for Sunrise)
          if (showControls)
            Tooltip(
              message: checkTooltip,
              child: GestureDetector(
                onTap: onToggleCompleted,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutExpo,
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? colors.accent
                        : (isNext
                            ? colors.accent.withValues(alpha: 0.14)
                            : colors.surfaceSubtle),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    isCompleted ? Icons.check_rounded : icon,
                    size: 19,
                    color: isCompleted
                        ? Colors.white
                        : (isNext
                            ? colors.accent
                            : isPassed
                                ? colors.textTertiary
                                : colors.textSecondary),
                  ),
                ),
              ),
            )
          else
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                icon,
                size: 19,
                color: colors.textTertiary,
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight:
                              isNext ? FontWeight.w700 : FontWeight.w600,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: isCompleted
                              ? colors.textTertiary
                              : (isPassed
                                  ? colors.textSecondary
                                  : colors.textPrimary),
                        ),
                  ),
                ),
                if (isNext) ...[
                  const SizedBox(width: 8),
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
          const SizedBox(width: 8),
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
          if (showControls) ...[
            const SizedBox(width: 8),
            Tooltip(
              message: adzanTooltip,
              child: InkWell(
                onTap: onToggleAdzan,
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: adzanEnabled
                        ? colors.accent.withValues(alpha: 0.12)
                        : colors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    adzanEnabled
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_off_outlined,
                    size: 17,
                    color: adzanEnabled ? colors.accent : colors.textTertiary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
