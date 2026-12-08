import 'dart:async';
import 'dart:math' as math;
import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../../core/services/location_service.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'widgets/qibla_compass_painter.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen>
    with SingleTickerProviderStateMixin {
  static const double _makkahLat = 21.422487;
  static const double _makkahLng = 39.826206;
  static const double _alignmentToleranceDeg = 2.0;

  StreamSubscription<CompassEvent>? _compassSub;
  late final Ticker _smoothingTicker;

  double _targetHeading = 0.0;
  double _smoothedHeading = 0.0;
  double? _sensorAccuracy;
  bool _hasSensor = true;
  bool _receivedSensorData = false;
  bool _wasAligned = false;

  @override
  void initState() {
    super.initState();
    _smoothingTicker = createTicker(_onTick)..start();
    _initCompass();
  }

  void _initCompass() {
    if (kIsWeb) {
      _hasSensor = false;
      return;
    }

    final stream = FlutterCompass.events;
    if (stream == null) {
      _hasSensor = false;
      return;
    }

    _compassSub = stream.listen(
      (event) {
        if (!mounted) return;
        final heading = event.heading;
        if (heading == null) return;
        final normalized = (heading % 360 + 360) % 360;
        if (!_receivedSensorData) {
          _receivedSensorData = true;
          _smoothedHeading = normalized;
        }
        _targetHeading = normalized;
        _sensorAccuracy = event.accuracy;
        _hasSensor = true;
      },
      onError: (_) {
        if (!mounted) return;
        setState(() => _hasSensor = false);
      },
    );

    // If no magnetometer events arrive within 2.5s (e.g., desktop/emulator),
    // expose the simulation slider so Qibla can still be tested smoothly.
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      if (!_receivedSensorData) {
        setState(() => _hasSensor = false);
      }
    });
  }

  void _onTick(Duration _) {
    // Shortest-arc angular interpolation so crossing 0°/360° never spins backward
    final delta = _shortestAngleDelta(_smoothedHeading, _targetHeading);
    if (delta.abs() < 0.04) return;
    setState(() {
      _smoothedHeading = (_smoothedHeading + delta * 0.16 + 360) % 360;
    });
  }

  static double _shortestAngleDelta(double fromDeg, double toDeg) {
    double diff = (toDeg - fromDeg + 540) % 360 - 180;
    return diff < -180 ? diff + 360 : diff;
  }

  static double _distanceToMakkahKm(double lat, double lng) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(_makkahLat - lat);
    final dLng = _toRad(_makkahLng - lng);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat)) *
            math.cos(_toRad(_makkahLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRad(double deg) => deg * math.pi / 180.0;

  @override
  void dispose() {
    _compassSub?.cancel();
    _smoothingTicker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final strings = app.strings;
    final colors = context.qiblaColors;
    final surface = Theme.of(context).colorScheme.surface;
    final loc = LocationScope.of(context).location;

    final qiblaAngle = Qibla(Coordinates(loc.latitude, loc.longitude)).direction;
    final distanceKm = _distanceToMakkahKm(loc.latitude, loc.longitude);

    final offsetFromQibla = _shortestAngleDelta(_smoothedHeading, qiblaAngle);
    final isAligned = offsetFromQibla.abs() <= _alignmentToleranceDeg;

    // Trigger medium haptic once upon entering Qibla alignment lock
    if (isAligned && !_wasAligned) {
      HapticFeedback.mediumImpact();
    }
    _wasAligned = isAligned;

    final lowAccuracy = _hasSensor &&
        _receivedSensorData &&
        _sensorAccuracy != null &&
        _sensorAccuracy! < 15 &&
        _sensorAccuracy! > 0;

    final qiblaCardinal = strings.cardinalDirection(qiblaAngle);
    final turnHint = isAligned
        ? strings.qiblaAlignedBadge
        : (offsetFromQibla > 0
            ? '${strings.qiblaTurnRight} ${offsetFromQibla.abs().toStringAsFixed(0)}°'
            : '${strings.qiblaTurnLeft} ${offsetFromQibla.abs().toStringAsFixed(0)}°');

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      children: [
        // Alignment Status Pill
        Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutExpo,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: isAligned
                  ? colors.accent.withValues(alpha: 0.14)
                  : surface,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: isAligned ? colors.accent : colors.border,
                width: isAligned ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isAligned ? colors.accent : colors.amber,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  turnHint,
                  style: AppTheme.tabular(
                    Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: isAligned ? colors.accent : colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 450.ms, curve: Curves.easeOutExpo),

        const SizedBox(height: 24),

        // CustomPainter Compass Dial
        Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final dialSize = math.min(constraints.maxWidth, 304.0);
              return SizedBox(
                width: dialSize,
                height: dialSize,
                child: CustomPaint(
                  painter: QiblaCompassPainter(
                    headingDegrees: _smoothedHeading,
                    qiblaDegrees: qiblaAngle,
                    isAligned: isAligned,
                    ringColor: colors.border,
                    surfaceColor: surface,
                    textPrimary: colors.textPrimary,
                    textTertiary: colors.textTertiary,
                    accentColor: colors.accent,
                    northColor: AppColors.danger,
                    cardinalLabels: [
                      strings.cardinalN,
                      strings.cardinalE,
                      strings.cardinalS,
                      strings.cardinalW,
                    ],
                  ),
                ),
              );
            },
          ),
        )
            .animate()
            .fadeIn(duration: 550.ms, curve: Curves.easeOutExpo)
            .scale(
              begin: const Offset(0.92, 0.92),
              end: const Offset(1, 1),
              duration: 550.ms,
              curve: Curves.easeOutExpo,
            ),

        const SizedBox(height: 18),

        // Live Device Heading Readout
        Center(
          child: Column(
            children: [
              Text(
                '${_smoothedHeading.toStringAsFixed(1)}°',
                style: AppTheme.tabular(
                  Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: isAligned ? colors.accent : colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${strings.currentHeadingLabel} • ${loc.cityName}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      color: colors.textSecondary,
                    ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Bottom Metric Cards: Qibla Angle & Distance to Makkah
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: strings.qiblaAngleLabel,
                value: '${qiblaAngle.toStringAsFixed(1)}° $qiblaCardinal',
                icon: Icons.explore_outlined,
                accentColor: colors.accent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                label: strings.distanceToMakkahLabel,
                value: '${distanceKm.toStringAsFixed(0)} ${strings.unitKm}',
                icon: Icons.straighten_rounded,
                accentColor: colors.amber,
              ),
            ),
          ],
        )
            .animate(delay: 120.ms)
            .fadeIn(duration: 500.ms, curve: Curves.easeOutExpo)
            .slideY(begin: 0.1, end: 0, curve: Curves.easeOutExpo),

        // Low Accuracy Calibration Warning
        if (lowAccuracy) ...[
          const SizedBox(height: 14),
          _NoticeBanner(
            icon: Icons.screen_rotation_alt_rounded,
            color: colors.amber,
            title: strings.calibrationWarningTitle,
            description: strings.calibrationWarningDesc,
          ),
        ],

        // Emulator / No-Magnetometer Simulation Card
        if (!_hasSensor) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.sensors_off_rounded,
                      size: 18,
                      color: colors.amber,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        strings.noCompassSensorTitle,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  strings.noCompassSensorDesc,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      strings.simulateHeadingLabel,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const Spacer(),
                    Text(
                      '${_targetHeading.toStringAsFixed(0)}°',
                      style: AppTheme.tabular(
                        Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _targetHeading,
                  min: 0,
                  max: 359.9,
                  activeColor: colors.accent,
                  onChanged: (value) {
                    setState(() => _targetHeading = value);
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.qiblaColors;
    final surface = Theme.of(context).colorScheme.surface;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: accentColor),
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.textSecondary,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.tabular(
              Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = context.qiblaColors;
    final surface = Theme.of(context).colorScheme.surface;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: colors.textSecondary,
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
