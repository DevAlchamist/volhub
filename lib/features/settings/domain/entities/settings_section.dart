import 'package:equatable/equatable.dart';

class SettingsItem extends Equatable {
  const SettingsItem({
    required this.id,
    required this.title,
    required this.type,
    this.subtitle,
    this.trailing,
    this.icon,
    this.value,
  });

  final String id;
  final String title;
  final String type;
  final String? subtitle;
  final String? trailing;
  final String? icon;
  final bool? value;

  @override
  List<Object?> get props => [id];
}

class SettingsSection extends Equatable {
  const SettingsSection({
    required this.id,
    required this.title,
    required this.items,
  });

  final String id;
  final String title;
  final List<SettingsItem> items;

  @override
  List<Object?> get props => [id];
}
