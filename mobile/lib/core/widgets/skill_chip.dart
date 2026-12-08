import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';

/// Four visual variants defined in Phase 4.1 (`01_figma_specifications.md`):
/// - [matched]: Green soft tint + check icon (candidate has this required skill)
/// - [missing]: Rose soft tint + dashed `#FECDD3` border + minus icon (Skill Gap)
/// - [neutral]: Slate soft tint (general tech tag)
/// - [selected]: Sky soft tint + `#0EA5E9` border + check icon (active filter / picker)
enum SkillChipVariant { matched, missing, neutral, selected }

class SkillChip extends StatelessWidget {
  const SkillChip({
    super.key,
    required this.label,
    this.variant = SkillChipVariant.neutral,
    this.onTap,
  });

  final String label;
  final SkillChipVariant variant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ({Color bg, Color text, Color? border, IconData? icon, bool dashed})
    style = switch (variant) {
      SkillChipVariant.matched => (
        bg: AppColors.matchBg,
        text: AppColors.matchText,
        border: null,
        icon: LucideIcons.check,
        dashed: false,
      ),
      SkillChipVariant.missing => (
        bg: AppColors.gapBg,
        text: AppColors.gapText,
        border: AppColors.gapBorder,
        icon: LucideIcons.minus,
        dashed: true,
      ),
      SkillChipVariant.neutral => (
        bg: AppColors.neutralBg,
        text: AppColors.neutralText,
        border: null,
        icon: null,
        dashed: false,
      ),
      SkillChipVariant.selected => (
        bg: AppColors.accentTint,
        text: AppColors.accentLink,
        border: AppColors.accentSky,
        icon: LucideIcons.check,
        dashed: false,
      ),
    };

    Widget chip = Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: (!style.dashed && style.border != null)
            ? Border.all(color: style.border!, width: 1)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (style.icon != null) ...[
            Icon(style.icon, size: 13, color: style.text),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: style.text,
            ),
          ),
        ],
      ),
    );

    if (style.dashed && style.border != null) {
      chip = CustomPaint(
        foregroundPainter: _DashedPillBorderPainter(color: style.border!),
        child: chip,
      );
    }

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: chip,
      );
    }

    return chip;
  }
}

class _DashedPillBorderPainter extends CustomPainter {
  const _DashedPillBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    final path = Path()..addRRect(rrect);

    const dashLength = 4.0;
    const gapLength = 3.0;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = math.min(distance + dashLength, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedPillBorderPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
