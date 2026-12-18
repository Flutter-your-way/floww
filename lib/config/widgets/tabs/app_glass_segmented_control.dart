import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/effects/inner_glow.dart';
import 'package:floww/config/widgets/effects/liquid_glass.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class AppGlassSegmentedControl<T> extends StatefulWidget {
  const AppGlassSegmentedControl({
    super.key,
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.height = AppSizes.s48,
    this.iconOf,
    this.bouncy = true,
  });

  final List<T> items;
  final T selected;
  final String Function(T item) labelOf;
  final ValueChanged<T> onSelected;
  final double height;
  final IconData Function(T item)? iconOf;
  final bool bouncy;

  @override
  State<AppGlassSegmentedControl<T>> createState() =>
      _AppGlassSegmentedControlState<T>();
}

class _AppGlassSegmentedControlState<T>
    extends State<AppGlassSegmentedControl<T>> {
  static const double _inset = AppSpacing.xs;

  double? _dragPosition;
  int? _hoverIndex;

  int get _selectedIndex => widget.items.indexOf(widget.selected);

  int get _lastIndex => widget.items.length - 1;

  double _segmentWidth(double trackWidth) =>
      (trackWidth - _inset * 2) / widget.items.length;

  int _indexAt(double dx, double trackWidth) =>
      ((dx - _inset) / _segmentWidth(trackWidth)).floor().clamp(0, _lastIndex);

  void _select(int index) {
    if (index != _selectedIndex) {
      HapticManager.selection();
      widget.onSelected(widget.items[index]);
    }
  }

  void _onDragStart(DragStartDetails details, double trackWidth) {
    setState(() => _dragPosition = _selectedIndex.toDouble());
  }

  void _onDragUpdate(DragUpdateDetails details, double trackWidth) {
    final current = _dragPosition ?? _selectedIndex.toDouble();
    final next = (current + details.delta.dx / _segmentWidth(trackWidth)).clamp(
      0.0,
      _lastIndex.toDouble(),
    );
    final hover = next.round();
    if (hover != _hoverIndex) {
      if (_hoverIndex != null) HapticManager.selection();
      _hoverIndex = hover;
    }
    setState(() => _dragPosition = next);
  }

  void _onDragEnd(DragEndDetails details) {
    final position = _dragPosition;
    setState(() {
      _dragPosition = null;
      _hoverIndex = null;
    });
    if (position == null) return;
    final index = position.round();
    if (index != _selectedIndex) widget.onSelected(widget.items[index]);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dragPosition = _dragPosition;
    final isDragging = dragPosition != null;
    final position = dragPosition ?? _selectedIndex.toDouble();
    final activeIndex = position.round();

    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final trackWidth = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) =>
                _select(_indexAt(details.localPosition.dx, trackWidth)),
            onHorizontalDragStart: (details) =>
                _onDragStart(details, trackWidth),
            onHorizontalDragUpdate: (details) =>
                _onDragUpdate(details, trackWidth),
            onHorizontalDragEnd: _onDragEnd,
            child: LiquidGlass(
              borderRadius: BorderRadius.circular(AppRadius.full),
              blurSigma: AppGlass.blurSigmaLight,
              thickness: AppGlass.edgeThicknessTight,
              shadows: [
                BoxShadow(
                  color: colors.backgroundPrimary.withValues(
                    alpha: AppGlass.shadowOpacity,
                  ),
                  blurRadius: AppGlass.shadowBlur,
                  offset: const Offset(0, AppGlass.shadowOffset),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: _inset,
                  vertical: _inset,
                ),
                child: Stack(
                  children: [
                    RepaintBoundary(
                      child: _GlassThumb(
                        position: position,
                        count: widget.items.length,
                        width: _segmentWidth(trackWidth),
                        isDragging: isDragging,
                        bouncy: widget.bouncy,
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < widget.items.length; i++)
                          Expanded(
                            child: _GlassSegmentLabel(
                              label: widget.labelOf(widget.items[i]),
                              icon: widget.iconOf?.call(widget.items[i]),
                              isSelected: i == activeIndex,
                              bouncy: widget.bouncy,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GlassThumb extends StatelessWidget {
  const _GlassThumb({
    required this.position,
    required this.count,
    required this.width,
    required this.isDragging,
    required this.bouncy,
  });

  static const double _dragSwell = 1.06;

  final double position;
  final int count;
  final double width;
  final bool isDragging;
  final bool bouncy;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: position),
      duration: isDragging ? Duration.zero : AppGlass.indicatorTravel,
      curve: AppMotion.sideThumbCurve,
      child: const _ThumbGlass(),
      builder: (context, value, child) {
        final travel = value - value.floorToDouble();
        final wobble =
            1 + AppGlass.indicatorStretch * 4 * travel * (1 - travel);
        final stretch = isDragging
            ? _dragSwell
            : bouncy
            ? wobble
            : 1.0;
        final alignment = count <= 1 ? 0.0 : value / (count - 1) * 2 - 1;
        return Align(
          alignment: Alignment(alignment, 0),
          child: SizedBox(
            width: width,
            height: double.infinity,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(stretch, 2 - stretch, 1),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _ThumbGlass extends StatelessWidget {
  const _ThumbGlass();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: AppShapes.decoration(
        gradient: context.gradients.glassIndicator,
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(
          color: colors.textPrimary.withValues(
            alpha: AppGlass.indicatorRimOpacity,
          ),
          width: AppSizes.s1,
        ),
        shadows: [
          BoxShadow(
            color: colors.primary.withValues(
              alpha: AppGlass.indicatorGlowOpacity,
            ),
            blurRadius: AppGlass.indicatorGlowBlur,
          ),
        ],
      ),
      child: InnerGlow(
        color: colors.textPrimary.withValues(alpha: AppGlass.innerGlowOpacity),
        radius: AppSizes.s20,
      ),
    );
  }
}

class _GlassSegmentLabel extends StatelessWidget {
  const _GlassSegmentLabel({
    required this.label,
    required this.isSelected,
    required this.bouncy,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final bool bouncy;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = this.icon;
    final text = AnimatedDefaultTextStyle(
      duration: AppGlass.indicatorTravel,
      curve: AppMotion.expandCurve,
      style: AppTypography.bodyMediumSemiBold.copyWith(
        color: isSelected ? colors.primary : colors.textSecondary,
      ),
      child: Text(label, maxLines: 1),
    );

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: AnimatedScale(
            scale: isSelected && bouncy ? AppGlass.iconPopScale : 1,
            duration: AppGlass.indicatorTravel,
            curve: AppGlass.indicatorPopCurve,
            child: icon == null
                ? text
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedOpacity(
                        opacity: isSelected ? 1 : AppOpacity.mutedIcon,
                        duration: AppGlass.indicatorTravel,
                        child: AppGlyph(icon, size: AppIconSizes.md),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      text,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
