import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Signature Match Ring from Phase 4.1 (`01_figma_specifications.md`).
///
/// Color thresholds:
/// - `>= 80%`: Green (`#10B981`)
/// - `40%–79%`: Electric Sky (`#0EA5E9`)
/// - `< 40%`: Muted Grey (`#9CA3AF`)
///
/// Sizes: `36` (compact job card), `48` (row), `96` (SCR-04 Skill Fit hero).
class MatchRing extends StatelessWidget {
  const MatchRing({
    super.key,
    required this.percentage,
    this.size = 36,
  });

  /// Fit percentage from `0` to `100`.
  final int percentage;

  /// Diameter in logical pixels (`36`, `48`, or `96`).
  final double size;

  Color _ringColor(int clamped) {
    if (clamped >= 80) return AppColors.matchRingHigh;
    if (clamped >= 40) return AppColors.accentSky;
    return AppColors.textDisabled;
  }

  @override
  Widget build(BuildContext context) {
    final clamped = percentage.clamp(0, 100);
    final strokeWidth = size >= 80 ? 7.0 : (size >= 44 ? 4.0 : 3.2);
    final fontSize = size >= 80 ? 22.0 : (size >= 44 ? 12.0 : 10.0);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MatchRingPainter(
          progress: clamped / 100,
          activeColor: _ringColor(clamped),
          trackColor: AppColors.hairline,
          strokeWidth: strokeWidth,
        ),
        child: Center(
          child: Text(
            '$clamped%',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchRingPainter extends CustomPainter {
  const _MatchRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final activePaint = Paint()
      ..color = activeColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MatchRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
