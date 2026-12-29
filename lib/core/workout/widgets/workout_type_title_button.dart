import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/widgets/workout_type_menu.dart';
import 'package:floww/core/workout/widgets/workout_type_title_label.dart';

class WorkoutTypeTitleButton extends StatefulWidget {
  const WorkoutTypeTitleButton({
    super.key,
    required this.title,
    required this.semanticLabel,
    required this.disciplines,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final String semanticLabel;
  final List<WorkoutDiscipline> disciplines;
  final WorkoutDiscipline selected;
  final ValueChanged<WorkoutDiscipline> onSelected;

  @override
  State<WorkoutTypeTitleButton> createState() => _WorkoutTypeTitleButtonState();
}

class _WorkoutTypeTitleButtonState extends State<WorkoutTypeTitleButton> {
  bool _isOpen = false;

  Future<void> _open() async {
    final box = context.findRenderObject() as RenderBox?;
    if (_isOpen || box == null || !box.hasSize) return;
    HapticManager.selection();
    final slotWidth = box.constraints.maxWidth;
    final anchor =
        box.localToGlobal(Offset.zero) &
        Size(
          slotWidth.isFinite
              ? math.max(slotWidth, box.size.width)
              : box.size.width,
          box.size.height,
        );
    setState(() => _isOpen = true);
    final picked = await showWorkoutTypeMenu(
      context: context,
      anchor: anchor,
      disciplines: widget.disciplines,
      selected: widget.selected,
      title: widget.title,
      onClosed: _onMenuClosed,
    );
    if (!mounted) return;
    if (picked == null || picked == widget.selected) return;
    widget.onSelected(picked);
  }

  void _onMenuClosed() {
    if (!mounted) return;
    setState(() => _isOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _open,
        child: Visibility.maintain(
          visible: !_isOpen,
          child: WorkoutTypeTitleLabel(title: widget.title),
        ),
      ),
    );
  }
}
