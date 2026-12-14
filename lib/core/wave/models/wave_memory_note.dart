import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_icons.dart';

enum WaveMemoryCategory {
  health,
  training,
  nutrition,
  schedule,
  preference,
  life;

  String get label => switch (this) {
    WaveMemoryCategory.health => 'Health & Injuries',
    WaveMemoryCategory.training => 'Training',
    WaveMemoryCategory.nutrition => 'Food & Nutrition',
    WaveMemoryCategory.schedule => 'Schedule',
    WaveMemoryCategory.preference => 'Coaching Preferences',
    WaveMemoryCategory.life => 'Life & Context',
  };

  IconData get icon => switch (this) {
    WaveMemoryCategory.health => AppIcons.recovery,
    WaveMemoryCategory.training => AppIcons.workouts,
    WaveMemoryCategory.nutrition => AppIcons.meal,
    WaveMemoryCategory.schedule => AppIcons.calendar,
    WaveMemoryCategory.preference => AppIcons.filter,
    WaveMemoryCategory.life => AppIcons.profile,
  };
}

class WaveMemoryNote {
  const WaveMemoryNote({
    required this.id,
    required this.text,
    required this.category,
    required this.updatedAt,
  });

  factory WaveMemoryNote.fromJson(String id, Map<String, dynamic> json) =>
      WaveMemoryNote(
        id: id,
        text: (json['text'] as String? ?? '').trim(),
        category:
            WaveMemoryCategory.values.asNameMap()[json['category']] ??
            WaveMemoryCategory.life,
        updatedAt: DateTime.tryParse(
          json['updatedAt'] as String? ?? '',
        )?.toLocal(),
      );

  final String id;
  final String text;
  final WaveMemoryCategory category;
  final DateTime? updatedAt;
}
