import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Visual surface variant for [DevPathLogo].
enum DevPathLogoVariant {
  /// Primary Ink Black tile (`#152036` -> `#0B1220`) with white `D` and
  /// Electric Sky `>` prompt. Default for light surfaces (Canvas / White).
  dark,

  /// Inverted soft Sky Tint tile (`#F0F9FF` -> `#E0F2FE`) with Ink Black `D`
  /// and Electric Sky `>` prompt. Designed for dark surfaces (`#0B1220`).
  light,
}

/// Resolution-independent vector emblem for DevPath ("Code Prompt D").
///
/// Mirrors the canonical `100x100` brand SVG in `context/assets/brand/` using
/// Flutter's native [CustomPainter] so it stays razor-sharp at any DPI without
/// extra image or SVG decoding dependencies.
class DevPathLogo extends StatelessWidget {
  const DevPathLogo({
    super.key,
    this.size = 64,
    this.variant = DevPathLogoVariant.dark,
    this.showShadow = false,
    this.chevronScale = 1.0,
  });

  /// Square width & height in logical pixels.
  final double size;

  /// Tile surface variant (`dark` for light backgrounds, `light` for dark).
  final DevPathLogoVariant variant;

  /// Adds a soft ambient drop shadow below the squircle tile.
  final bool showShadow;

  /// Optional animation scale (`0.0`..`1.0+`) for the inner Electric Sky `>`
  /// chevron, used by the choreographed splash entrance.
  final double chevronScale;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.24;

    return Semantics(
      label: 'DevPath logo',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: showShadow
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.22),
                    blurRadius: size * 0.31,
                    offset: Offset(0, size * 0.14),
                  ),
                ],
              )
            : null,
        child: CustomPaint(
          size: Size.square(size),
          painter: _DevPathLogoPainter(
            variant: variant,
            chevronScale: chevronScale,
          ),
        ),
      ),
    );
  }
}

class _DevPathLogoPainter extends CustomPainter {
  const _DevPathLogoPainter({
    required this.variant,
    required this.chevronScale,
  });

  final DevPathLogoVariant variant;
  final double chevronScale;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100.0;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(24 * s));

    final isDark = variant == DevPathLogoVariant.dark;

    // 1. Squircle tile background gradient
    final tilePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF152036), AppColors.ink]
            : const [AppColors.accentTint, Color(0xFFE0F2FE)],
      ).createShader(rect);
    canvas.drawRRect(rrect, tilePaint);

    // 2. Subtle 1.5px architectural inner hairline edge
    final inset = 0.75 * s;
    final borderRRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        inset,
        inset,
        size.width - inset,
        size.height - inset,
      ),
      Radius.circular(23.25 * s),
    );
    final borderPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.10)
          : AppColors.ink.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 * s;
    canvas.drawRRect(borderRRect, borderPaint);

    // 3. Outer geometric `D` contour (M 36 27 H 49 A 23 23 0 0 1 49 73 H 36)
    final dPath = Path()
      ..moveTo(36 * s, 27 * s)
      ..lineTo(49 * s, 27 * s)
      ..arcToPoint(
        Offset(49 * s, 73 * s),
        radius: Radius.circular(23 * s),
        clockwise: true,
      )
      ..lineTo(36 * s, 73 * s);

    final dPaint = Paint()
      ..color = isDark ? AppColors.surface : AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.5 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(dPath, dPaint);

    // 4. Electric Sky forward code-prompt chevron `>` (M 28 38.5 L 41.5 50 L 28 61.5)
    if (chevronScale > 0) {
      canvas.save();
      if (chevronScale != 1.0) {
        final pivot = Offset(34.75 * s, 50 * s);
        canvas.translate(pivot.dx, pivot.dy);
        canvas.scale(chevronScale, chevronScale);
        canvas.translate(-pivot.dx, -pivot.dy);
      }

      final chevronPath = Path()
        ..moveTo(28 * s, 38.5 * s)
        ..lineTo(41.5 * s, 50 * s)
        ..lineTo(28 * s, 61.5 * s);

      final chevronPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF38BDF8), AppColors.accentSky],
        ).createShader(Rect.fromLTWH(24 * s, 36 * s, 22 * s, 28 * s))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9.5 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(chevronPath, chevronPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _DevPathLogoPainter oldDelegate) {
    return oldDelegate.variant != variant ||
        oldDelegate.chevronScale != chevronScale;
  }
}
