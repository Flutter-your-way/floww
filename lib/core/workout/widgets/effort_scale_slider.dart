import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';

class EffortScaleSlider extends StatelessWidget {
  const EffortScaleSlider({
    super.key,
    required this.title,
    required this.hint,
    required this.min,
    required this.max,
    required this.value,
    required this.labelOf,
    required this.onChanged,
  });

  static const double _trackHeight = AppSizes.s12;
  static const double _thumbSize = AppSizes.s28;
  static const double _thumbRing = AppSizes.s4;
  static const double _thumbGlow = AppSizes.s12;

  final String title;
  final String hint;
  final int min;
  final int max;
  final int? value;
  final String Function(int value) labelOf;
  final ValueChanged<int> onChanged;

  double _progressOf(int value) => (value - min) / (max - min);

  static Color colorAt(LinearGradient scale, double t) {
    final colors = scale.colors;
    final span = colors.length - 1;
    final position = t.clamp(0.0, 1.0) * span;
    final index = position.floor().clamp(0, span - 1);
    return Color.lerp(colors[index], colors[index + 1], position - index)!;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scale = context.gradients.effortScale;
    final value = this.value;
    final picked = value != null;
    final current = value ?? ((min + max) / 2).round();
    final tint = colorAt(scale, _progressOf(current));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.bodyMediumMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            AnimatedSwitcher(
              duration: AppMotion.press,
              child: picked
                  ? _EffortReadout(
                      key: ValueKey(current),
                      value: '$current',
                      label: labelOf(current),
                      color: tint,
                    )
                  : Text(
                      hint,
                      key: const ValueKey('hint'),
                      style: AppTypography.bodySmallMedium.copyWith(
                        color: colors.textSubtle,
                      ),
                    ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: _trackHeight,
            padding: EdgeInsets.zero,
            overlayColor: Colors.transparent,
            trackShape: _EffortTrackShape(
              scale: scale,
              dimOpacity: AppOpacity.disabled,
              lit: picked,
            ),
            thumbShape: _EffortThumbShape(
              diameter: _thumbSize,
              ring: _thumbRing,
              glow: _thumbGlow,
              fill: colors.textPrimary,
              color: picked ? tint : colors.borderMedium,
            ),
            overlayShape: SliderComponentShape.noOverlay,
            tickMarkShape: SliderTickMarkShape.noTickMark,
            showValueIndicator: ShowValueIndicator.never,
          ),
          child: Slider(
            value: current.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            onChanged: (raw) => onChanged(raw.round()),
          ),
        ),
        SizedBox(height: AppSpacing.md),
        _EffortTicks(
          min: min,
          max: max,
          value: value,
          inset: _thumbSize / 2,
          colorOf: (tick) => colorAt(scale, _progressOf(tick)),
          onTap: onChanged,
        ),
      ],
    );
  }
}

class _EffortReadout extends StatelessWidget {
  const _EffortReadout({
    super.key,
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(value, style: AppTypography.heading3Bold.copyWith(color: color)),
        SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: AppTypography.bodySmallSemiBold.copyWith(color: color),
        ),
      ],
    );
  }
}

class _EffortTicks extends StatelessWidget {
  const _EffortTicks({
    required this.min,
    required this.max,
    required this.value,
    required this.inset,
    required this.colorOf,
    required this.onTap,
  });

  final int min;
  final int max;
  final int? value;
  final double inset;
  final Color Function(int tick) colorOf;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset - AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var tick = min; tick <= max; tick++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(tick),
              child: SizedBox(
                width: AppSizes.s16,
                child: Text(
                  '$tick',
                  textAlign: TextAlign.center,
                  style: tick == value
                      ? AppTypography.bodySmallSemiBold.copyWith(
                          color: colorOf(tick),
                        )
                      : AppTypography.bodySmallMedium.copyWith(
                          color: colors.textSubtle,
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EffortTrackShape extends RoundedRectSliderTrackShape {
  const _EffortTrackShape({
    required this.scale,
    required this.dimOpacity,
    required this.lit,
  });

  final LinearGradient scale;
  final double dimOpacity;
  final bool lit;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 2,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final radius = Radius.circular(rect.height / 2);
    final track = RRect.fromRectAndRadius(rect, radius);
    final shader = scale.createShader(rect);
    final canvas = context.canvas;

    canvas.saveLayer(rect.inflate(rect.height), Paint());
    canvas.drawRRect(
      track,
      Paint()
        ..shader = shader
        ..color = Colors.white.withValues(alpha: dimOpacity),
    );
    if (lit) {
      canvas.save();
      canvas.clipRect(
        Rect.fromLTRB(rect.left, rect.top, thumbCenter.dx, rect.bottom),
      );
      canvas.drawRRect(track, Paint()..shader = shader);
      canvas.restore();
    }
    canvas.restore();
  }
}

class _EffortThumbShape extends SliderComponentShape {
  const _EffortThumbShape({
    required this.diameter,
    required this.ring,
    required this.glow,
    required this.fill,
    required this.color,
  });

  final double diameter;
  final double ring;
  final double glow;
  final Color fill;
  final Color color;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      Size.square(diameter);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    final radius = diameter / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: AppOpacity.iconGlow)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, glow),
    );
    canvas.drawCircle(center, radius, Paint()..color = color);
    canvas.drawCircle(center, radius - ring, Paint()..color = fill);
  }
}
