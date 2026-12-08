import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/services/location_service.dart';
import '../../../core/state/app_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../adzan_service.dart';
import '../prayer_service.dart';

/// Minimalist modal bottom sheet for selecting Prayer Calculation Method
/// and Automatic GPS vs Manual City presets.
class PrayerSettingsSheet extends StatelessWidget {
  const PrayerSettingsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PrayerSettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final strings = app.strings;
    final locationCtrl = LocationScope.of(context);
    final adzanCtrl = AdzanScope.of(context);
    final colors = context.qiblaColors;
    final surface = Theme.of(context).colorScheme.surface;

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTheme.radiusLg),
            ),
            border: Border(top: BorderSide(color: colors.border)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.settingsTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: colors.surfaceSubtle,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                  children: [
                    // 1. Calculation Method Section
                    Text(
                      strings.calculationMethodTitle,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: colors.textSecondary,
                            letterSpacing: 0.4,
                          ),
                    ),
                    const SizedBox(height: 10),
                    ...PrayerCalculationMethod.values.map((method) {
                      final selected = app.calculationMethod == method;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () async {
                            HapticFeedback.selectionClick();
                            await app.setCalculationMethod(method);
                            final loc = locationCtrl.location;
                            await adzanCtrl.scheduleUpcomingPrayers(
                              latitude: loc.latitude,
                              longitude: loc.longitude,
                              cityName: loc.cityName,
                              strings: app.strings,
                              method: method,
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? colors.accent.withValues(alpha: 0.1)
                                  : colors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    selected ? colors.accent : Colors.transparent,
                                width: 1.4,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    method.label(strings),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: selected
                                              ? colors.accent
                                              : colors.textPrimary,
                                        ),
                                  ),
                                ),
                                if (selected)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 20,
                                    color: colors.accent,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 22),

                    // 2. City / GPS Selection Section
                    Text(
                      strings.citySelectionTitle,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: colors.textSecondary,
                            letterSpacing: 0.4,
                          ),
                    ),
                    const SizedBox(height: 10),

                    // Automatic GPS option
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () async {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop();
                        await locationCtrl.useAutomaticGps();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: !locationCtrl.isManual
                              ? colors.accent.withValues(alpha: 0.1)
                              : colors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: !locationCtrl.isManual
                                ? colors.accent
                                : Colors.transparent,
                            width: 1.4,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.my_location_rounded,
                              size: 19,
                              color: !locationCtrl.isManual
                                  ? colors.accent
                                  : colors.textSecondary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                strings.useAutoGpsLabel,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: !locationCtrl.isManual
                                          ? colors.accent
                                          : colors.textPrimary,
                                    ),
                              ),
                            ),
                            if (!locationCtrl.isManual)
                              Icon(
                                Icons.check_circle_rounded,
                                size: 20,
                                color: colors.accent,
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Quick City Chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: UserLocationData.presetCities.map((city) {
                        final selected = locationCtrl.isManual &&
                            locationCtrl.location.cityName == city.cityName;
                        return GestureDetector(
                          onTap: () async {
                            HapticFeedback.selectionClick();
                            await locationCtrl.setManualCity(city);
                            if (context.mounted) {
                              Navigator.of(context).pop();
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? colors.accent
                                  : colors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color:
                                    selected ? colors.accent : colors.border,
                              ),
                            ),
                            child: Text(
                              city.cityName,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    fontSize: 13,
                                    color: selected
                                        ? Colors.white
                                        : colors.textPrimary,
                                  ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
