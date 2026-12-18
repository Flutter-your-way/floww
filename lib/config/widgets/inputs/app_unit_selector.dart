import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class AppUnitSelector<T> extends StatefulWidget {
  const AppUnitSelector({
    super.key,
    required this.value,
    required this.values,
    required this.labelOf,
    required this.onSelected,
    this.height = AppSizes.s40,
  });

  final T value;
  final List<T> values;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;
  final double height;

  @override
  State<AppUnitSelector<T>> createState() => _AppUnitSelectorState<T>();
}

class _AppUnitSelectorState<T> extends State<AppUnitSelector<T>> {
  bool _isOpen = false;

  Future<void> _open() async {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticManager.selection();
    final anchor = box.localToGlobal(Offset.zero) & box.size;
    setState(() => _isOpen = true);
    final picked = await showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.transparent,
      transitionDuration: AppMotion.unitMenu,
      pageBuilder: (context, animation, secondaryAnimation) => _UnitMenu<T>(
        anchor: anchor,
        animation: animation,
        value: widget.value,
        values: widget.values,
        labelOf: widget.labelOf,
      ),
    );
    if (!mounted) return;
    setState(() => _isOpen = false);
    if (picked != null && picked != widget.value) {
      HapticManager.selection();
      widget.onSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      label: widget.labelOf(widget.value),
      child: PressScale(
        onTap: widget.values.length > 1 ? _open : null,
        child: AnimatedContainer(
          duration: AppMotion.unitMenu,
          height: widget.height,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: AppShapes.decoration(
            color: colors.backgroundElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            side: BorderSide(
              color: _isOpen ? colors.borderAccent : colors.borderSubtle,
              width: AppSizes.s1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.labelOf(widget.value),
                style: AppTypography.bodyMediumMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AnimatedRotation(
                turns: _isOpen ? 0.5 : 0,
                duration: AppMotion.unitMenu,
                curve: AppMotion.typeMenuCurve,
                child: AppGlyph(
                  AppIcons.chevronDown,
                  size: AppIconSizes.xs,
                  color: colors.textSecondary,
                  monochrome: true,
                  glow: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitMenu<T> extends StatelessWidget {
  const _UnitMenu({
    required this.anchor,
    required this.animation,
    required this.value,
    required this.values,
    required this.labelOf,
  });

  final Rect anchor;
  final Animation<double> animation;
  final T value;
  final List<T> values;
  final String Function(T value) labelOf;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final curve = CurvedAnimation(
      parent: animation,
      curve: AppMotion.typeMenuCurve,
      reverseCurve: AppMotion.typeMenuCurve.flipped,
    );
    final media = MediaQuery.of(context);

    return CustomSingleChildLayout(
      delegate: _UnitMenuLayout(
        anchor: anchor,
        padding: media.padding + media.viewInsets,
      ),
      child: FadeTransition(
        opacity: curve,
        child: ScaleTransition(
          scale: Tween<double>(
            begin: AppMotion.typeMenuStartScale,
            end: 1,
          ).animate(curve),
          alignment: Alignment.topRight,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: anchor.width < AppSizes.s120
                  ? AppSizes.s120
                  : anchor.width,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              decoration: AppShapes.decoration(
                color: colors.backgroundElevated,
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(
                  color: colors.borderSubtle,
                  width: AppSizes.s1,
                ),
              ),
              child: DefaultTextStyle(
                style: AppTypography.bodyMediumMedium.copyWith(
                  color: colors.textPrimary,
                ),
                child: IntrinsicWidth(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final option in values)
                        _UnitMenuRow(
                          label: labelOf(option),
                          isSelected: option == value,
                          onTap: () => Navigator.of(context).pop(option),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UnitMenuRow extends StatelessWidget {
  const _UnitMenuRow({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: AppSizes.s40,
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: AppShapes.decoration(
            color: isSelected ? colors.tint : null,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.bodyMediumMedium.copyWith(
                    color: isSelected ? colors.primaryAlt : colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              AnimatedOpacity(
                opacity: isSelected ? 1 : 0,
                duration: AppMotion.press,
                child: AppGlyph(
                  AppIcons.check,
                  size: AppIconSizes.xs,
                  glow: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitMenuLayout extends SingleChildLayoutDelegate {
  const _UnitMenuLayout({required this.anchor, required this.padding});

  final Rect anchor;
  final EdgeInsets padding;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(constraints.biggest).deflate(
        const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xl,
        ),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final below = anchor.bottom + AppSpacing.sm;
    final above = anchor.top - AppSpacing.sm - childSize.height;
    final fitsBelow =
        below + childSize.height <=
        size.height - padding.bottom - AppSpacing.xl;
    final top = fitsBelow || above < padding.top ? below : above;
    final left = (anchor.right - childSize.width).clamp(
      AppSpacing.xl,
      size.width - childSize.width - AppSpacing.xl,
    );
    return Offset(left.toDouble(), top);
  }

  @override
  bool shouldRelayout(_UnitMenuLayout oldDelegate) =>
      anchor != oldDelegate.anchor || padding != oldDelegate.padding;
}
