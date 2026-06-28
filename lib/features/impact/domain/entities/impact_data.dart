import 'package:equatable/equatable.dart';

class ImpactSummary extends Equatable {
  const ImpactSummary({
    required this.totalHours,
    required this.eventCount,
    required this.applicationCount,
    required this.categories,
  });

  final int totalHours;
  final int eventCount;
  final int applicationCount;
  final List<String> categories;

  @override
  List<Object?> get props => [totalHours];
}

class MonthlyHours extends Equatable {
  const MonthlyHours({required this.month, required this.hours});

  final String month;
  final int hours;

  @override
  List<Object?> get props => [month];
}

class Badge extends Equatable {
  const Badge({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String subtitle;
  final String icon;
  final String color;

  @override
  List<Object?> get props => [id];
}

class VolunteerLogEntry extends Equatable {
  const VolunteerLogEntry({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.hours,
    required this.icon,
  });

  final String id;
  final String title;
  final String dateLabel;
  final int hours;
  final String icon;

  @override
  List<Object?> get props => [id];
}

class ImpactData extends Equatable {
  const ImpactData({
    required this.summary,
    required this.monthlyHours,
    required this.badges,
    required this.volunteerLog,
  });

  final ImpactSummary summary;
  final List<MonthlyHours> monthlyHours;
  final List<Badge> badges;
  final List<VolunteerLogEntry> volunteerLog;

  @override
  List<Object?> get props => [summary];
}
