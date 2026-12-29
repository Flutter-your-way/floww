import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';

class HabitPickerStrip extends StatefulWidget {
  const HabitPickerStrip({
    super.key,
    required this.itemCount,
    required this.initialIndex,
    required this.itemBuilder,
    this.rows = 1,
    this.cellSize = AppSizes.s48,
  });

  final int itemCount;
  final int initialIndex;
  final IndexedWidgetBuilder itemBuilder;
  final int rows;
  final double cellSize;

  @override
  State<HabitPickerStrip> createState() => _HabitPickerStripState();
}

class _HabitPickerStripState extends State<HabitPickerStrip> {
  static const double _padding = AppSpacing.sm;

  ScrollController? _controller;

  ScrollController _controllerFor(double width) {
    final columns = (widget.itemCount / widget.rows).ceil();
    final extent = columns * widget.cellSize + _padding * 2;
    final column = math.max(0, widget.initialIndex) ~/ widget.rows;
    final centered = _padding + (column + 0.5) * widget.cellSize - width / 2;
    return ScrollController(
      initialScrollOffset: centered.clamp(0, math.max(0, extent - width)),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: widget.rows * widget.cellSize + _padding * 2,
      clipBehavior: Clip.antiAlias,
      decoration: AppShapes.decoration(
        color: colors.backgroundPrimary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      foregroundDecoration: AppShapes.decoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => GridView.builder(
          controller: _controller ??= _controllerFor(constraints.maxWidth),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(_padding),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: widget.rows,
            mainAxisExtent: widget.cellSize,
          ),
          itemCount: widget.itemCount,
          itemBuilder: widget.itemBuilder,
        ),
      ),
    );
  }
}
