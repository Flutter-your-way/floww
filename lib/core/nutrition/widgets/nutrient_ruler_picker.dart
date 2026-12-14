import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/animations/rolling_text.dart';
import 'package:floww/config/widgets/effects/liquid_glass.dart';
import 'package:floww/core/nutrition/models/quick_log_scale.dart';

class NutrientRulerPicker extends StatefulWidget {
  const NutrientRulerPicker({
    super.key,
    required this.value,
    required this.scale,
    required this.unit,
    required this.fill,
    required this.onChanged,
  });

  final double value;
  final QuickLogScale scale;
  final String unit;
  final LinearGradient fill;
  final ValueChanged<double> onChanged;

  @override
  State<NutrientRulerPicker> createState() => _NutrientRulerPickerState();
}

class _NutrientRulerPickerState extends State<NutrientRulerPicker> {
  static const double _rulerHeight = AppSizes.s96;
  static const double _tickExtent = AppSizes.s12;
  static const double _diameterRatio = 2.6;
  static const double _perspective = 0.004;
  static const double _lensWidth = AppSizes.s44;
  static const double _lensHeight = AppSizes.s64;

  late final FixedExtentScrollController _controller;
  late int _index;
  bool _isJumping = false;

  @override
  void initState() {
    super.initState();
    _index = widget.scale.indexOf(widget.value);
    _controller = FixedExtentScrollController(initialItem: _index);
  }

  @override
  void didUpdateWidget(NutrientRulerPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = widget.scale.indexOf(widget.value);
    if (target == _index || _isJumping) return;
    _jumpTo(target);
  }

  Future<void> _jumpTo(int target) async {
    _isJumping = true;
    await _controller.animateToItem(
      target,
      duration: AppGlass.scrubSlide * 2,
      curve: AppGlass.scrubEmphasized,
    );
    _isJumping = false;
    if (!mounted) return;
    final wanted = widget.scale.indexOf(widget.value);
    if (wanted != target) {
      _jumpTo(wanted);
      return;
    }
    HapticManager.light();
    final settled = _controller.selectedItem;
    if (settled != wanted) {
      widget.onChanged(widget.scale.valueAt(settled));
    }
  }

  void _onSelected(int index) {
    setState(() => _index = index);
    if (_isJumping) return;
    if (widget.scale.isMajor(index)) {
      HapticManager.light();
    } else {
      HapticManager.selection();
    }
    widget.onChanged(widget.scale.valueAt(index));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = widget.scale;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RulerReadout(
          valueLabel: QuickLogScale.format(
            scale.indexOf(widget.value) == _index
                ? widget.value
                : scale.valueAt(_index),
          ),
          unit: widget.unit,
          fill: widget.fill,
        ),
        SizedBox(height: AppSpacing.xl),
        SizedBox(
          height: _rulerHeight,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => AppGradientTokens.closeUpFadeMask(
                  AppGradientTokens.closeUpSideFadeExtent * 2,
                  horizontal: true,
                ).createShader(bounds),
                child: RotatedBox(
                  quarterTurns: 3,
                  child: ListWheelScrollView.useDelegate(
                    controller: _controller,
                    itemExtent: _tickExtent,
                    diameterRatio: _diameterRatio,
                    perspective: _perspective,
                    physics: const FixedExtentScrollPhysics(),
                    onSelectedItemChanged: _onSelected,
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: scale.tickCount,
                      builder: (context, index) => RotatedBox(
                        quarterTurns: 1,
                        child: _RulerTick(
                          label: scale.isMajor(index)
                              ? QuickLogScale.format(scale.valueAt(index))
                              : null,
                          isMid: scale.isMid(index),
                          isFilled: index <= _index,
                          distance: (index - _index).abs(),
                          color: widget.fill.colors.first,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              IgnorePointer(
                child: SizedBox(
                  width: _lensWidth,
                  height: _lensHeight,
                  child: LiquidGlass(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    blurSigma: AppSizes.s1,
                    refraction: AppGlass.refraction,
                    thickness: AppGlass.edgeThicknessTight,
                    shadows: [
                      BoxShadow(
                        color: widget.fill.colors.first.withValues(
                          alpha: AppGlass.indicatorGlowOpacity,
                        ),
                        blurRadius: AppGlass.indicatorGlowBlur,
                      ),
                    ],
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: widget.fill,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: const SizedBox(
                          width: AppSizes.s3,
                          height: AppSizes.s40,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RulerReadout extends StatelessWidget {
  const _RulerReadout({
    required this.valueLabel,
    required this.unit,
    required this.fill,
  });

  final String valueLabel;
  final String unit;
  final LinearGradient fill;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: fill.createShader,
          child: RollingText(
            text: valueLabel,
            style: AppTypography.displayNumeric.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Text(
          unit,
          style: context.textTheme.titleLarge?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _RulerTick extends StatelessWidget {
  const _RulerTick({
    required this.label,
    required this.isMid,
    required this.isFilled,
    required this.distance,
    required this.color,
  });

  static const double _swellReach = 4;
  static const double _swellBoost = 0.45;

  final String? label;
  final bool isMid;
  final bool isFilled;
  final int distance;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = this.label;
    final isMajor = label != null;
    final base = isMajor
        ? AppSizes.s32
        : isMid
        ? AppSizes.s24
        : AppSizes.s14;
    final swell = 1 + _swellBoost * math.max(0, 1 - distance / _swellReach);
    final tickColor = isFilled ? color : colors.textFaint;

    return Column(
      children: [
        SizedBox(height: AppSpacing.md),
        SizedBox(
          height: AppSizes.s48,
          child: Align(
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: AppGlass.iconFade,
              curve: AppGlass.scrubEmphasized,
              width: isMajor ? AppSizes.s3 : AppSizes.s2,
              height: base * swell,
              decoration: BoxDecoration(
                color: tickColor,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),
        ),
        if (isMajor)
          SizedBox(
            height: AppSizes.s32,
            child: OverflowBox(
              maxWidth: AppSizes.s48,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: context.textTheme.labelSmall?.copyWith(
                  color: isFilled ? colors.textSecondary : colors.textFaint,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
