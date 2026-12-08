import 'package:flutter/material.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class LocationPermissionCard extends StatelessWidget {
  const LocationPermissionCard({
    super.key,
    required this.accessState,
    required this.strings,
    required this.onRequestPermission,
    required this.onOpenSettings,
  });

  final LocationAccessState accessState;
  final AppStrings strings;
  final VoidCallback onRequestPermission;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = context.qiblaColors;
    final surface = Theme.of(context).colorScheme.surface;
    final isPermanentOrDisabled =
        accessState == LocationAccessState.deniedForever ||
            accessState == LocationAccessState.serviceDisabled;

    final description = accessState == LocationAccessState.serviceDisabled
        ? strings.locationServiceDisabledDesc
        : strings.locationPermissionDesc;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: colors.amber.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.amber.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.my_location_rounded,
              size: 20,
              color: colors.amber,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.locationPermissionTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    if (!isPermanentOrDisabled)
                      FilledButton.tonal(
                        onPressed: onRequestPermission,
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.accent.withValues(alpha: 0.14),
                          foregroundColor: colors.accent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(strings.grantPermissionButton),
                      ),
                    OutlinedButton(
                      onPressed: onOpenSettings,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.textPrimary,
                        side: BorderSide(color: colors.border),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(strings.openSettingsButton),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
