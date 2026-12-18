import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/constants/app_time_picker.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/effects/liquid_glass.dart';
import 'package:floww/config/widgets/pickers/floww_time_picker_controller.dart';

class GlassTimeReadout extends StatelessWidget {
  const GlassTimeReadout({super.key, required this.controller});

  final FlowwTimePickerController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => SizedBox(
        height: AppTimePicker.segmentHeight,
        child: Row(
          children: [
            Expanded(
              child: _GlassSegmentTile(
                text: controller.hourText,
                value: controller.hour12,
                active: !controller.isMinute,
                onTap: () => controller.selectSegment(FlowwTimeSegment.hour),
              ),
            ),
            const _ColonPulse(),
            Expanded(
              child: _GlassSegmentTile(
                text: controller.minuteText,
                value: controller.minute,
                active: controller.isMinute,
                onTap: () => controller.selectSegment(FlowwTimeSegment.minute),
              ),
            ),
            SizedBox(width: AppTimePicker.segmentGap),
            _GlassPeriodToggle(
              isPm: controller.isPm,
              onChanged: (pm) {
                HapticFeedback.lightImpact();
                controller.setPm(pm);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassSegmentTile extends StatelessWidget {
  const _GlassSegmentTile({
    required this.text,
    required this.value,
    required this.active,
    required this.onTap,
  });

  final String text;
  final int value;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.lg);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedScale(
        scale: active ? 1 : AppMotion.pressScale,
        duration: AppTimePicker.modeSwitch,
        curve: AppTimePicker.modeCurve,
        child: Stack(
          fit: StackFit.expand,
          children: [
            LiquidGlass(
              borderRadius: radius,
              refraction: AppGlass.refractionSoft,
              thickness: AppGlass.edgeThicknessTight,
              child: const SizedBox.expand(),
            ),
            IgnorePointer(
              child: AnimatedContainer(
                duration: AppTimePicker.modeSwitch,
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  color: active
                      ? colors.tint
                      : colors.tint.withValues(alpha: 0),
                  border: Border.all(
                    color: active
                        ? colors.primary
                        : colors.primary.withValues(alpha: 0),
                    width: AppTimePicker.activeBorderWidth,
                  ),
                ),
              ),
            ),
            ClipRRect(
              borderRadius: radius,
              child: Center(
                child: _RollingNumber(
                  text: text,
                  value: value,
                  color: active ? colors.primary : colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RollingNumber extends StatefulWidget {
  const _RollingNumber({
    required this.text,
    required this.value,
    required this.color,
  });

  final String text;
  final int value;
  final Color color;

  @override
  State<_RollingNumber> createState() => _RollingNumberState();
}

class _RollingNumberState extends State<_RollingNumber> {
  double _direction = 1;

  @override
  void didUpdateWidget(_RollingNumber old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _direction = widget.value > old.value ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.displayNumericSmall.copyWith(
      fontSize: AppTimePicker.digitFontSize,
      height: 1,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return AnimatedDefaultTextStyle(
      duration: AppTimePicker.modeSwitch,
      style: style.copyWith(color: widget.color),
      child: AnimatedSwitcher(
        duration: AppTimePicker.digitRoll,
        switchInCurve: AppTimePicker.digitCurve,
        switchOutCurve: AppTimePicker.digitCurve,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.center,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, animation) {
          final incoming = child.key == ValueKey(widget.text);
          final from = Offset(0, incoming ? _direction : -_direction);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(begin: from, end: Offset.zero).animate(animation),
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: AppMotion.pressScale,
                  end: 1,
                ).animate(animation),
                child: child,
              ),
            ),
          );
        },
        child: Text(widget.text, key: ValueKey(widget.text)),
      ),
    );
  }
}

class _ColonPulse extends StatefulWidget {
  const _ColonPulse();

  @override
  State<_ColonPulse> createState() => _ColonPulseState();
}

class _ColonPulseState extends State<_ColonPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.timerTick,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: FadeTransition(
        opacity: Tween<double>(
          begin: AppOpacity.fadedIcon,
          end: 1,
        ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ColonDot(color: colors.textSecondary),
            SizedBox(height: AppSpacing.lg),
            _ColonDot(color: colors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _ColonDot extends StatelessWidget {
  const _ColonDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppTimePicker.colonDot,
      height: AppTimePicker.colonDot,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _GlassPeriodToggle extends StatelessWidget {
  const _GlassPeriodToggle({required this.isPm, required this.onChanged});

  final bool isPm;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.md);
    return SizedBox(
      width: AppTimePicker.periodWidth,
      child: LiquidGlass(
        borderRadius: radius,
        refraction: AppGlass.refractionSoft,
        thickness: AppGlass.edgeThicknessTight,
        child: Stack(
          children: [
            AnimatedAlign(
              alignment: isPm ? Alignment.bottomCenter : Alignment.topCenter,
              duration: AppTimePicker.periodSlide,
              curve: AppTimePicker.periodCurve,
              child: FractionallySizedBox(
                heightFactor: 0.5,
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.xs),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.tintStrong,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: colors.borderAccent),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
            Column(
              children: [
                _PeriodLabel(
                  label: 'AM',
                  selected: !isPm,
                  onTap: () => onChanged(false),
                ),
                _PeriodLabel(
                  label: 'PM',
                  selected: isPm,
                  onTap: () => onChanged(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodLabel extends StatelessWidget {
  const _PeriodLabel({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: AppTimePicker.periodSlide,
            style: AppTypography.labelLargeSemiBold.copyWith(
              color: selected ? colors.primary : colors.textSecondary,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
