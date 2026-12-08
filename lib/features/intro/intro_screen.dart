import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/app_colors.dart';

/// Cinematic ~2 second intro screen with a CustomPainter geometric compass draw
/// followed by "Qibla." logo fade + slide with easeOutExpo choreography.
class IntroScreen extends StatefulWidget {
  const IntroScreen({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _compassController;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _compassController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )..forward();

    Future.delayed(const Duration(milliseconds: 2250), () {
      if (!mounted || _navigated) return;
      _navigated = true;
      widget.onFinished();
    });
  }

  @override
  void dispose() {
    _compassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.qiblaColors;
    final strings = AppScope.of(context).strings;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 144,
                height: 144,
                child: AnimatedBuilder(
                  animation: _compassController,
                  builder: (context, _) {
                    final progress = Curves.easeOutExpo.transform(
                      _compassController.value,
                    );
                    return CustomPaint(
                      painter: _IntroCompassPainter(
                        progress: progress,
                        ringColor: colors.border,
                        accentColor: colors.accent,
                        primaryColor: colors.textPrimary,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 36),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'Qibla',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1.5,
                        ),
                  ),
                  Text(
                    '.',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.accent,
                        ),
                  ),
                ],
              )
                  .animate(delay: 680.ms)
                  .fadeIn(duration: 700.ms, curve: Curves.easeOutExpo)
                  .slideY(
                    begin: 0.28,
                    end: 0,
                    duration: 750.ms,
                    curve: Curves.easeOutExpo,
                  ),
              const SizedBox(height: 10),
              Text(
                strings.appTagline,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                      letterSpacing: 0.2,
                    ),
              )
                  .animate(delay: 980.ms)
                  .fadeIn(duration: 650.ms, curve: Curves.easeOutExpo)
                  .slideY(
                    begin: 0.35,
                    end: 0,
                    duration: 650.ms,
                    curve: Curves.easeOutExpo,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroCompassPainter extends CustomPainter {
  const _IntroCompassPainter({
    required this.progress,
    required this.ringColor,
    required this.accentColor,
    required this.primaryColor,
  });

  final double progress;
  final Color ringColor;
  final Color accentColor;
  final Color primaryColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.45;
    final innerRadius = size.width * 0.31;

    // Outer geometric circle drawing progressively
    final outerPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final sweep = (progress.clamp(0.0, 0.72) / 0.72) * math.pi * 2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      -math.pi / 2,
      sweep,
      false,
      outerPaint,
    );

    // Emerald precision arc
    final accentPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final accentSweep = (progress.clamp(0.15, 0.85) - 0.15) / 0.7 * (math.pi * 0.65);
    if (accentSweep > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerRadius),
        -math.pi * 0.82,
        accentSweep,
        false,
        accentPaint,
      );
    }

    // Inner thin ring
    final innerProgress = ((progress - 0.2) / 0.65).clamp(0.0, 1.0);
    if (innerProgress > 0) {
      final innerPaint = Paint()
        ..color = primaryColor.withValues(alpha: 0.14 * innerProgress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(center, innerRadius, innerPaint);
    }

    // 4 subtle cardinal ticks
    final tickProgress = ((progress - 0.35) / 0.5).clamp(0.0, 1.0);
    if (tickProgress > 0) {
      final tickPaint = Paint()
        ..color = primaryColor.withValues(alpha: 0.55 * tickProgress)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;

      for (int i = 0; i < 4; i++) {
        final angle = i * math.pi / 2;
        final p1 = Offset(
          center.dx + math.cos(angle) * (outerRadius - 8),
          center.dy + math.sin(angle) * (outerRadius - 8),
        );
        final p2 = Offset(
          center.dx + math.cos(angle) * (outerRadius - 2),
          center.dy + math.sin(angle) * (outerRadius - 2),
        );
        canvas.drawLine(p1, p2, tickPaint);
      }
    }

    // Minimalist rotating needle pointing toward Qibla angle (~295 deg)
    final needleProgress = ((progress - 0.42) / 0.58).clamp(0.0, 1.0);
    if (needleProgress > 0) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      final targetAngle = -math.pi * 0.35;
      canvas.rotate(targetAngle * needleProgress);

      final needleLen = innerRadius * 0.82 * needleProgress;
      final northPath = Path()
        ..moveTo(0, -needleLen)
        ..lineTo(5.5, 0)
        ..lineTo(-5.5, 0)
        ..close();

      canvas.drawPath(
        northPath,
        Paint()..color = accentColor.withValues(alpha: needleProgress),
      );

      final southPath = Path()
        ..moveTo(0, needleLen * 0.72)
        ..lineTo(4.5, 0)
        ..lineTo(-4.5, 0)
        ..close();

      canvas.drawPath(
        southPath,
        Paint()..color = primaryColor.withValues(alpha: 0.22 * needleProgress),
      );

      canvas.drawCircle(
        Offset.zero,
        3.5,
        Paint()..color = primaryColor.withValues(alpha: needleProgress),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _IntroCompassPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.ringColor != ringColor;
}
