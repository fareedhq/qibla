import 'dart:math' as math;
import 'package:flutter/material.dart';

class TasbihRingPainter extends CustomPainter {
  const TasbihRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.isUnlimited,
    required this.isComplete,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final bool isUnlimited;
  final bool isComplete;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.44;
    const strokeWidth = 10.0;

    // Subtle glow on target completion
    if (isComplete) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = progressColor.withValues(alpha: 0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth + 10
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
    }

    // Track ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );

    // Subtle inner decorative ring
    canvas.drawCircle(
      center,
      radius - 18,
      Paint()
        ..color = trackColor.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Animated progress arc
    final clamped = progress.clamp(0.0, 1.0);
    if (clamped > 0) {
      final sweepAngle = clamped * math.pi * 2;
      final rect = Rect.fromCircle(center: center, radius: radius);

      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweepAngle,
        false,
        Paint()
          ..color = progressColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );

      // Subtle glowing endpoint dot
      final tipAngle = -math.pi / 2 + sweepAngle;
      final tipOffset = Offset(
        center.dx + math.cos(tipAngle) * radius,
        center.dy + math.sin(tipAngle) * radius,
      );
      canvas.drawCircle(
        tipOffset,
        3.2,
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    }
  }

  @override
  bool shouldRepaint(covariant TasbihRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor ||
      oldDelegate.isComplete != isComplete;
}
