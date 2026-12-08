import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Ultra-clean Swiss/Scandinavian geometric Qibla compass CustomPainter.
/// Rotates the dial smoothly by `-heading` so North and the Kaaba pointer
/// align accurately with real-world bearing, while the top device indicator
/// stays fixed at 12 o'clock.
class QiblaCompassPainter extends CustomPainter {
  const QiblaCompassPainter({
    required this.headingDegrees,
    required this.qiblaDegrees,
    required this.isAligned,
    required this.ringColor,
    required this.surfaceColor,
    required this.textPrimary,
    required this.textTertiary,
    required this.accentColor,
    required this.northColor,
    required this.cardinalLabels,
  });

  final double headingDegrees;
  final double qiblaDegrees;
  final bool isAligned;
  final Color ringColor;
  final Color surfaceColor;
  final Color textPrimary;
  final Color textTertiary;
  final Color accentColor;
  final Color northColor;
  final List<String> cardinalLabels; // [N, E, S, W]

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.45;
    final innerRadius = size.width * 0.31;

    // 1. Subtle Emerald aura when aligned within ±2°
    if (isAligned) {
      final glowPaint = Paint()
        ..color = accentColor.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26);
      canvas.drawCircle(center, outerRadius + 4, glowPaint);
    }

    // 2. Dial base fill
    canvas.drawCircle(
      center,
      outerRadius,
      Paint()..color = surfaceColor,
    );

    // 3. Outer border ring (illuminates Emerald when locked)
    canvas.drawCircle(
      center,
      outerRadius,
      Paint()
        ..color = isAligned ? accentColor : ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = isAligned ? 2.8 : 1.4,
    );

    // 4. Fixed top alignment notch (device facing direction = 12 o'clock)
    final topY = center.dy - outerRadius;
    final notchPath = Path()
      ..moveTo(center.dx, topY - 11)
      ..lineTo(center.dx - 5.5, topY - 2)
      ..lineTo(center.dx + 5.5, topY - 2)
      ..close();
    canvas.drawPath(
      notchPath,
      Paint()..color = isAligned ? accentColor : textPrimary,
    );

    // 5. Rotating compass dial (-headingDegrees)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-headingDegrees * math.pi / 180.0);

    // Degree tick marks (72 ticks = every 5°)
    for (int i = 0; i < 72; i++) {
      final deg = i * 5;
      final isCardinal = deg % 90 == 0;
      final isMajor = deg % 30 == 0;
      final rad = (deg - 90) * math.pi / 180.0;

      final tickLen = isCardinal ? 12.0 : (isMajor ? 8.0 : 4.5);
      final r1 = outerRadius - 6;
      final r2 = r1 - tickLen;

      final tickPaint = Paint()
        ..color = isCardinal
            ? (deg == 0 ? northColor : textPrimary.withValues(alpha: 0.7))
            : textTertiary.withValues(alpha: isMajor ? 0.55 : 0.28)
        ..strokeWidth = isCardinal ? 2.0 : (isMajor ? 1.4 : 1.0)
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(math.cos(rad) * r1, math.sin(rad) * r1),
        Offset(math.cos(rad) * r2, math.sin(rad) * r2),
        tickPaint,
      );
    }

    // Inner subtle guide ring
    canvas.drawCircle(
      Offset.zero,
      innerRadius,
      Paint()
        ..color = ringColor.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Cardinal labels (N, E, S, W) kept upright
    final labelRadius = outerRadius - 30;
    for (int i = 0; i < 4; i++) {
      final deg = i * 90;
      final rad = (deg - 90) * math.pi / 180.0;
      final pos = Offset(
        math.cos(rad) * labelRadius,
        math.sin(rad) * labelRadius,
      );

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      // Counter-rotate text so letters remain upright
      canvas.rotate(headingDegrees * math.pi / 180.0);

      final tp = TextPainter(
        text: TextSpan(
          text: cardinalLabels[i],
          style: TextStyle(
            color: i == 0 ? northColor : textTertiary,
            fontSize: i == 0 ? 14 : 12,
            fontWeight: i == 0 ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    // 6. Qibla Needle & Minimalist Kaaba Badge rotated to `qiblaDegrees`
    canvas.save();
    canvas.rotate(qiblaDegrees * math.pi / 180.0);

    // Sleek Qibla pointer line
    final pointerPaint = Paint()
      ..color = isAligned ? accentColor : accentColor.withValues(alpha: 0.85)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, -14),
      Offset(0, -(innerRadius + 12)),
      pointerPaint,
    );

    // Tail counterweight
    canvas.drawLine(
      const Offset(0, 12),
      Offset(0, innerRadius * 0.42),
      Paint()
        ..color = textTertiary.withValues(alpha: 0.35)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    // Minimalist Kaaba geometric marker at the tip of the Qibla needle
    final kaabaCenter = Offset(0, -(innerRadius + 24));
    final kaabaRect = Rect.fromCenter(
      center: kaabaCenter,
      width: 20,
      height: 20,
    );
    final kaabaRRect = RRect.fromRectAndRadius(
      kaabaRect,
      const Radius.circular(5),
    );
    canvas.drawRRect(
      kaabaRRect,
      Paint()..color = isAligned ? accentColor : textPrimary,
    );
    // Subtle gold/amber Kiswah band line on the Kaaba icon
    canvas.drawLine(
      Offset(kaabaRect.left + 3, kaabaRect.top + 6),
      Offset(kaabaRect.right - 3, kaabaRect.top + 6),
      Paint()
        ..color = isAligned ? Colors.white : accentColor
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore(); // end Qibla rotation
    canvas.restore(); // end dial rotation

    // 7. Center pivot ring
    canvas.drawCircle(
      center,
      8,
      Paint()..color = surfaceColor,
    );
    canvas.drawCircle(
      center,
      8,
      Paint()
        ..color = isAligned ? accentColor : ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    canvas.drawCircle(
      center,
      3.5,
      Paint()..color = isAligned ? accentColor : textPrimary,
    );
  }

  @override
  bool shouldRepaint(covariant QiblaCompassPainter oldDelegate) =>
      oldDelegate.headingDegrees != headingDegrees ||
      oldDelegate.qiblaDegrees != qiblaDegrees ||
      oldDelegate.isAligned != isAligned ||
      oldDelegate.ringColor != ringColor ||
      oldDelegate.surfaceColor != surfaceColor;
}
