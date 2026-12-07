import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Shared Status Pill component from Phase 4.1 (`01_figma_specifications.md`).
///
/// Converts backend enum codes (`SUBMITTED`, `UNDER_REVIEW`, `ACCEPTED`,
/// `REJECTED`) into soft-tinted pills with a 6px colored dot and sentence-case
/// labels—never showing raw uppercase database enums in the UI.
///
/// ============================================================================
/// YOUR CODING EXERCISE (Step B1)
/// ============================================================================
/// Complete `_resolveStyle(String status)` below so each backend enum maps to
/// its exact Phase 4 visual specification:
///   - `SUBMITTED`    -> label: `'Submitted'`,    bg: `AppColors.neutralBg`, text: `AppColors.neutralText`
///   - `UNDER_REVIEW` -> label: `'Under review'`, bg: `AppColors.reviewBg`,  text: `AppColors.reviewText`
///   - `ACCEPTED`     -> label: `'Accepted'`,     bg: `AppColors.matchBg`,   text: `AppColors.matchText`
///   - `REJECTED`     -> label: `'Rejected'`,     bg: `AppColors.gapBg`,     text: `AppColors.gapText`
///   - anything else  -> fallback to neutral styling with the raw status text
///
/// Then in `build()`, render a `Container` with:
///   - `padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5)`
///   - `BoxDecoration` using the resolved `bg` and `BorderRadius.circular(AppRadii.pill)`
///   - a `Row(mainAxisSize: MainAxisSize.min)` containing:
///       1. a 6x6 circular dot (`BoxShape.circle`, color = resolved `text`)
///       2. `SizedBox(width: 6)`
///       3. `Text(style.label, style: ... fontSize: 12, fontWeight: FontWeight.w600, color: style.text)`
/// ============================================================================
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  /// Raw backend status enum, e.g. `'UNDER_REVIEW'`.
  final String status;

  ({String label, Color bg, Color text}) _resolveStyle(String rawStatus) {
    // TODO(exercise-B1): Replace this switch with all 4 application statuses
    // (`SUBMITTED`, `UNDER_REVIEW`, `ACCEPTED`, `REJECTED`).
    switch (rawStatus.toUpperCase()) {
      case 'SUBMITTED':
        return (
          label: 'Submitted',
          bg: AppColors.neutralBg,
          text: AppColors.neutralText,
        );
      default:
        return (
          label: rawStatus,
          bg: AppColors.neutralBg,
          text: AppColors.neutralText,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle(status);

    // TODO(exercise-B1): Update this widget to include the 6px colored dot
    // beside `style.label` using `AppRadii.pill`.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        style.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: style.text,
        ),
      ),
    );
  }
}
