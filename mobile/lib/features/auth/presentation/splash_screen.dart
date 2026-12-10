import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/devpath_logo.dart';

/// Signature animated splash screen for DevPath.
///
/// Layered light aurora background (Electric Sky + Emerald soft mesh), faint
/// concentric orbit rings, architectural dot grid, animated Match Ring sweep,
/// softly drifting tech-skill pills, and staggered wordmark entrance.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _ambientController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _ringSweep;
  late final Animation<double> _chevronScale;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _chipsFade;
  late final Animation<double> _footerFade;

  @override
  void initState() {
    super.initState();

    // Choreographed entrance (2.4s)
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _logoFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.28, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.76, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.38, curve: Curves.easeOutBack),
      ),
    );
    _chevronScale = Tween<double>(begin: 0.25, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.16, 0.46, curve: Curves.easeOutBack),
      ),
    );
    // Signature Match Ring sweeps smoothly from 0% -> 100% around the emblem
    _ringSweep = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.14, 0.84, curve: Curves.easeInOutCubic),
    );
    _titleFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.32, 0.66, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.28),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.32, 0.68, curve: Curves.easeOutCubic),
      ),
    );
    _chipsFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.48, 0.86, curve: Curves.easeOut),
    );
    _footerFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.62, 1.0, curve: Curves.easeOut),
    );

    // Gentle looping ambient aurora drift & glow pulse
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        children: [
          // 1. Soft vertical base wash (pure canvas -> cool sky-slate whisper)
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF6FBFF),
                    AppColors.canvas,
                    Color(0xFFF2FBF7),
                  ],
                  stops: [0.0, 0.52, 1.0],
                ),
              ),
            ),
          ),

          // 2. Layered animated aurora blobs (Electric Sky + Emerald + Cool Indigo)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _ambientController,
              builder: (context, _) {
                final t = _ambientController.value;
                return CustomPaint(
                  painter: _AuroraBackgroundPainter(phase: t),
                );
              },
            ),
          ),

          // 3. Architectural dot grid + delicate concentric orbit rings
          const Positioned.fill(
            child: CustomPaint(painter: _DotGridAndOrbitsPainter()),
          ),

          // 4. Main Foreground Content (strictly centered)
          Positioned.fill(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Spacer(flex: 3),

                    // Emblem with sweeping Signature Match Ring
                    FadeTransition(
                      opacity: _logoFade,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([
                            _ringSweep,
                            _ambientController,
                          ]),
                          builder: (context, child) {
                            final glowAlpha =
                                0.16 + (_ambientController.value * 0.16);
                            return SizedBox(
                              width: 140,
                              height: 140,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Soft glowing aura
                                  Container(
                                    width: 112,
                                    height: 112,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.accentSky
                                              .withValues(alpha: glowAlpha),
                                          blurRadius: 48,
                                          spreadRadius: 10,
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Sweeping Match Ring around logo
                                  CustomPaint(
                                    size: const Size(126, 126),
                                    painter: _SplashRingPainter(
                                      progress: _ringSweep.value,
                                    ),
                                  ),
                                  child!,
                                ],
                              ),
                            );
                          },
                          child: AnimatedBuilder(
                            animation: _chevronScale,
                            builder: (context, _) {
                              return DevPathLogo(
                                size: 84,
                                showShadow: true,
                                chevronScale: _chevronScale.value,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),

                    // DevPath Wordmark + Sky Accent Dot
                    FadeTransition(
                      opacity: _titleFade,
                      child: SlideTransition(
                        position: _titleSlide,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              'DevPath',
                              style: textTheme.headlineLarge?.copyWith(
                                fontSize: 34,
                                letterSpacing: -1.0,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.accentSky,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Tagline
                    FadeTransition(
                      opacity: _titleFade,
                      child: Text(
                        'Match your skills with your first tech job.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Floating DevPath Skill Match Preview Pills
                    FadeTransition(
                      opacity: _chipsFade,
                      child: AnimatedBuilder(
                        animation: _ambientController,
                        builder: (context, child) {
                          final drift =
                              math.sin(_ambientController.value * math.pi) *
                              4.0;
                          return Transform.translate(
                            offset: Offset(0, -drift),
                            child: child,
                          );
                        },
                        child: const Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _PreviewTag(
                              label: 'Flutter',
                              bg: AppColors.matchBg,
                              text: AppColors.matchText,
                            ),
                            _PreviewTag(
                              label: 'TypeScript',
                              bg: AppColors.accentTint,
                              text: AppColors.accentLink,
                            ),
                            _PreviewTag(
                              label: 'Node.js',
                              bg: AppColors.matchBg,
                              text: AppColors.matchText,
                            ),
                            _PreviewTag(
                              label: 'PostgreSQL',
                              bg: AppColors.surface,
                              text: AppColors.neutralText,
                              hasBorder: true,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(flex: 3),

                    // Bottom Quiet Status Pill
                    FadeTransition(
                      opacity: _footerFade,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          border: Border.all(color: AppColors.hairline),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.ink.withValues(alpha: 0.05),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedBuilder(
                              animation: _ambientController,
                              builder: (context, _) {
                                return Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: AppColors.accentSky.withValues(
                                      alpha:
                                          0.45 +
                                          (_ambientController.value * 0.55),
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Preparing your skill workspace',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewTag extends StatelessWidget {
  const _PreviewTag({
    required this.label,
    required this.bg,
    required this.text,
    this.hasBorder = false,
  });

  final String label;
  final Color bg;
  final Color text;
  final bool hasBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: hasBorder ? Border.all(color: AppColors.border) : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }
}

class _AuroraBackgroundPainter extends CustomPainter {
  const _AuroraBackgroundPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    // Top-right Electric Sky aurora glow (gently drifts)
    final skyCenter = Offset(
      size.width * (0.82 - phase * 0.08),
      size.height * (0.14 + phase * 0.04),
    );
    _drawOrb(
      canvas,
      center: skyCenter,
      radius: size.width * 0.72,
      color: AppColors.accentSky.withValues(alpha: 0.16),
    );

    // Bottom-left Emerald Match aurora glow
    final greenCenter = Offset(
      size.width * (0.14 + phase * 0.08),
      size.height * (0.82 - phase * 0.04),
    );
    _drawOrb(
      canvas,
      center: greenCenter,
      radius: size.width * 0.68,
      color: AppColors.matchRingHigh.withValues(alpha: 0.13),
    );

    // Soft cool cyan highlight behind center emblem
    final midCenter = Offset(
      size.width * 0.5,
      size.height * (0.39 + (phase - 0.5) * 0.03),
    );
    _drawOrb(
      canvas,
      center: midCenter,
      radius: size.width * 0.55,
      color: const Color(0xFF38BDF8).withValues(alpha: 0.10),
    );
  }

  void _drawOrb(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _AuroraBackgroundPainter oldDelegate) {
    return oldDelegate.phase != phase;
  }
}

class _SplashRingPainter extends CustomPainter {
  const _SplashRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 4) / 2;

    final trackPaint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.7)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweepPaint = Paint()
      ..shader = const SweepGradient(
        transform: GradientRotation(-math.pi / 2),
        colors: [
          AppColors.accentSky,
          Color(0xFF38BDF8),
          AppColors.matchRingHigh,
        ],
      ).createShader(rect)
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      sweepPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SplashRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _DotGridAndOrbitsPainter extends CustomPainter {
  const _DotGridAndOrbitsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.39);

    // Subtle concentric orbit rings radiating from behind the logo
    final orbitPaint = Paint()
      ..color = AppColors.ink.withValues(alpha: 0.045)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (final radius in [105.0, 165.0, 235.0]) {
      canvas.drawCircle(center, radius, orbitPaint);
    }

    // Subtle dot grid fading smoothly outward
    const spacing = 26.0;
    final maxDist = size.width * 0.85;

    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        final dist = (Offset(x, y) - center).distance;
        final fade = (1.0 - (dist / maxDist)).clamp(0.0, 1.0);
        if (fade <= 0.02) continue;

        final paint = Paint()
          ..color = AppColors.ink.withValues(alpha: 0.065 * fade);
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridAndOrbitsPainter oldDelegate) => false;
}
