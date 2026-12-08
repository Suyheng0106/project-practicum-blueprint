import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Shared Status Pill component from Phase 4.1 (`01_figma_specifications.md`).
///
/// Converts backend enum codes (`SUBMITTED`, `UNDER_REVIEW`, `ACCEPTED`,
/// `REJECTED`) into soft-tinted pills with a 6px colored dot and sentence-case
/// labels—never showing raw uppercase database enums in the UI.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  /// Raw backend status enum, e.g. `'UNDER_REVIEW'`.
  final String status;

  ({String label, Color bg, Color text}) _resolveStyle(String rawStatus) {
    switch (rawStatus.toUpperCase()) {
      case 'SUBMITTED':
        return (
          label: 'Submitted',
          bg: AppColors.neutralBg,
          text: AppColors.neutralText,
        );
      case 'UNDER_REVIEW':
        return (
          label: 'Under review',
          bg: AppColors.reviewBg,
          text: AppColors.reviewText,
        );
      case 'ACCEPTED':
        return (
          label: 'Accepted',
          bg: AppColors.matchBg,
          text: AppColors.matchText,
        );
      case 'REJECTED':
        return (
          label: 'Rejected',
          bg: AppColors.gapBg,
          text: AppColors.gapText,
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: style.text,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            style.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: style.text,
            ),
          ),
        ],
      ),
    );
  }
}
