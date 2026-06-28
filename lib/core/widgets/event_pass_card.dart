import 'package:flutter/material.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_logo.dart';

class EventPassCard extends StatelessWidget {
  const EventPassCard({
    super.key,
    required this.eventTitle,
    required this.attendeeName,
    required this.dateLabel,
    required this.time,
    required this.location,
    required this.passId,
    this.roleLabel,
  });

  final String eventTitle;
  final String attendeeName;
  final String dateLabel;
  final String time;
  final String location;
  final String passId;
  final String? roleLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.impactCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              AppLogo(size: 32),
              SizedBox(width: 8),
              Text('VolunteerHub',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(eventTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18)),
          if (roleLabel != null) ...[
            const SizedBox(height: 4),
            Text(roleLabel!,
                style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ],
          const Divider(color: Colors.white24),
          Row(
            children: [
              Expanded(child: _field('Attendee', attendeeName)),
              Expanded(child: _field('Date', dateLabel)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: _field('Time', time)),
              Expanded(child: _field('Location', location)),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          Container(
            width: 80,
            height: 80,
            color: Colors.white,
            child: const Icon(Icons.qr_code_2, size: 48),
          ),
          const SizedBox(height: 8),
          const Text('Scan at entry',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: AppSpacing.lg),
          Text(passId,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _field(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13),
            maxLines: 2,
            overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
