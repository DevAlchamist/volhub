import 'package:flutter/material.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  (Color, Color) get _colors {
    switch (status.toLowerCase()) {
      case 'pending':
        return (AppColors.pendingText, AppColors.pendingBg);
      case 'approved':
      case 'active':
      case 'attended':
        return (AppColors.approvedText, AppColors.approvedBg);
      case 'rejected':
        return (AppColors.rejectedText, AppColors.rejectedBg);
      case 'draft':
        return (AppColors.draftText, AppColors.draftBg);
      default:
        return (AppColors.primary, AppColors.surfaceVariant);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (text, bg) = _colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Text(
        status[0].toUpperCase() + status.substring(1),
        style: TextStyle(
          color: text,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
