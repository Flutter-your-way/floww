import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/constants/app_time_picker.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/effects/liquid_glass.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/pickers/floww_time_picker_controller.dart';
import 'package:floww/config/widgets/pickers/glass_time_dial.dart';
import 'package:floww/config/widgets/pickers/glass_time_readout.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class FlowwTimePicker extends StatefulWidget {
  const FlowwTimePicker({
    super.key,
    required this.initialTime,
    this.title = defaultTitle,
    this.confirmLabel = 'Set time',
    this.cancelLabel = 'Cancel',
  });

  static const String defaultTitle = 'Select time';

  static Future<TimeOfDay?> show(
    BuildContext context, {
    required TimeOfDay initialTime,
    String? title,
  }) {
    return showAppFloatingSheet<TimeOfDay>(
      context: context,
      centered: true,
      builder: (_) => FlowwTimePicker(
        initialTime: initialTime,
        title: title ?? defaultTitle,
      ),
    );
  }

  final TimeOfDay initialTime;
  final String title;
  final String confirmLabel;
  final String cancelLabel;

  @override
  State<FlowwTimePicker> createState() => _FlowwTimePickerState();
}

class _FlowwTimePickerState extends State<FlowwTimePicker>
    with TickerProviderStateMixin {
  late final FlowwTimePickerController _controller = FlowwTimePickerController(
    widget.initialTime,
  )..addListener(_onControllerChanged);
  late final AnimationController _hand = AnimationController.unbounded(
    vsync: this,
    value: _controller.targetAngle - AppTimePicker.handIntroSweep,
  );
  late final AnimationController _mode = AnimationController(
    vsync: this,
    duration: AppTimePicker.modeSwitch,
  );
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: AppTimePicker.press,
  );
  late FlowwTimeSegment _segment = _controller.segment;
  Timer? _advance;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _springTo(_controller.targetAngle);
  }

  @override
  void dispose() {
    _advance?.cancel();
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    _hand.dispose();
    _mode.dispose();
    _press.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (_controller.segment == _segment) return;
    _segment = _controller.segment;
    _advance?.cancel();
    if (_controller.isMinute) {
      _mode.animateTo(1, curve: Curves.easeOutCubic);
    } else {
      _mode.animateBack(0, curve: Curves.easeOutCubic);
    }
    _springTo(_controller.targetAngle);
  }

  double _nearest(double angle) {
    final turn = math.pi * 2;
    final delta = ((angle - _hand.value) % turn + turn) % turn;
    return _hand.value + (delta > math.pi ? delta - turn : delta);
  }

  void _springTo(double angle) {
    _hand.animateWith(
      SpringSimulation(
        AppTimePicker.handSpring,
        _hand.value,
        _nearest(angle),
        _hand.velocity,
      ),
    );
  }

  void _track(double angle) {
    _hand.value = _nearest(angle);
    if (_controller.setFromAngle(angle)) HapticFeedback.selectionClick();
  }

  void _onDragStart(double angle) {
    _advance?.cancel();
    _dragging = true;
    _hand.stop();
    _press.forward();
    _track(angle);
  }

  void _onDragUpdate(double angle) {
    if (_dragging) _track(angle);
  }

  void _onDragEnd() {
    if (!_dragging) return;
    _dragging = false;
    _press.reverse();
    _springTo(_controller.targetAngle);
    if (_controller.isMinute) return;
    _advance = Timer(AppTimePicker.autoAdvanceDelay, () {
      HapticFeedback.lightImpact();
      _controller.selectSegment(FlowwTimeSegment.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final viewPadding = MediaQuery.viewPaddingOf(context);
    return Padding(
      padding: EdgeInsets.only(
        left: context.sizes.screenHorizontalPadding,
        right: context.sizes.screenHorizontalPadding,
        top: viewPadding.top + AppSpacing.xl,
        bottom: viewPadding.bottom + AppSpacing.xl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppTimePicker.cardMaxWidth,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                LiquidGlass(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  fillOpacity: AppGlass.buttonFillOpacity,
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
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.xl2,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _PickerHeader(
                          title: widget.title,
                          controller: _controller,
                        ),
                        SizedBox(height: AppSpacing.xl2),
                        GlassTimeReadout(controller: _controller),
                        SizedBox(height: AppSpacing.xl3),
                        GlassTimeDial(
                          controller: _controller,
                          hand: _hand,
                          mode: _mode,
                          press: _press,
                          onDragStart: _onDragStart,
                          onDragUpdate: _onDragUpdate,
                          onDragEnd: _onDragEnd,
                        ),
                        SizedBox(height: AppSpacing.xl3),
                        Row(
                          children: [
                            Expanded(
                              child: PillButton(
                                variant: PillButtonVariant.outline,
                                label: widget.cancelLabel,
                                height: AppTimePicker.buttonHeight,
                                labelStyle: AppTypography.labelLargeSemiBold,
                                onPressed: () =>
                                    NavigationService.instance.pop(),
                              ),
                            ),
                            SizedBox(width: AppSpacing.lg),
                            Expanded(
                              child: PillButton(
                                variant: PillButtonVariant.primary,
                                label: widget.confirmLabel,
                                height: AppTimePicker.buttonHeight,
                                labelStyle: AppTypography.labelLargeSemiBold,
                                onPressed: () => NavigationService.instance.pop(
                                  _controller.value,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerHeader extends StatelessWidget {
  const _PickerHeader({required this.title, required this.controller});

  final String title;
  final FlowwTimePickerController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        const AppGlyph(AppIcons.timer, size: AppIconSizes.xl),
        SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.heading4SemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(height: AppSpacing.xxs),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => AnimatedSwitcher(
                  duration: AppTimePicker.digitRoll,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [...previous, ?current],
                  ),
                  child: Text(
                    controller.partOfDay,
                    key: ValueKey(controller.partOfDay),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.md),
        CircularHeaderButton(
          icon: AppIcons.close,
          size: AppSizes.s28,
          iconSize: AppIconSizes.sm,
          backgroundColor: colors.backgroundPrimary,
          onPressed: () => NavigationService.instance.pop(),
        ),
      ],
    );
  }
}
