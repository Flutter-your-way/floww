import 'package:flutter/widgets.dart';

class LibraryGuideItem<T> {
  const LibraryGuideItem({
    required this.value,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.badge,
    this.isAlert = false,
  });

  final T value;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final bool isAlert;
}

class MoveFilterOption {
  const MoveFilterOption({
    required this.id,
    required this.label,
    required this.isSelected,
  });

  final String id;
  final String label;
  final bool isSelected;
}

class MoveFilterGroup {
  const MoveFilterGroup({
    required this.id,
    required this.title,
    required this.options,
  });

  final String id;
  final String title;
  final List<MoveFilterOption> options;
}

class MoveActiveFilter {
  const MoveActiveFilter({required this.groupId, required this.label});

  final String groupId;
  final String label;
}
