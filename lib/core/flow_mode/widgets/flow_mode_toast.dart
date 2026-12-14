import 'dart:async';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';
import 'package:floww/config/widgets/wave/wave_streaming_text.dart';
import 'package:floww/core/flow_mode/models/flow_mode_change.dart';
import 'package:flutter/material.dart';

class FlowModeToast extends StatefulWidget {
  const FlowModeToast({
    super.key,
    required this.mode,
    required this.message,
    this.onThemeApply,
    this.onCompleted,
  });

  final AppThemeMode mode;
  final String message;
  final VoidCallback? onThemeApply;
  final VoidCallback? onCompleted;

  @override
  State<FlowModeToast> createState() => _FlowModeToastState();
}

class _FlowModeToastState extends State<FlowModeToast>
    with SingleTickerProviderStateMixin {
  static const Offset _hiddenOffset = Offset(0, -0.6);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.modeToastIn,
    reverseDuration: AppMotion.modeToastOut,
  )..addStatusListener(_onStatus);

  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.modeToastInCurve,
    reverseCurve: AppMotion.modeToastOutCurve,
  );

  Timer? _holdTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onThemeApply?.call();
    });
    HapticManager.selection();
    _controller.forward();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _holdTimer = Timer(AppMotion.modeToastHold, () {
        if (mounted) _controller.reverse();
      });
    }
    if (status == AnimationStatus.dismissed) widget.onCompleted?.call();
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md,
            ),
            child: FadeTransition(
              opacity: _curve,
              child: SlideTransition(
                position: Tween(
                  begin: _hiddenOffset,
                  end: Offset.zero,
                ).animate(_curve),
                child: _ToastCard(mode: widget.mode, message: widget.message),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastCard extends StatelessWidget {
  const _ToastCard({required this.mode, required this.message});

  final AppThemeMode mode;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colorsOf(mode);
    final textTheme = context.textTheme;

    return Material(
      type: MaterialType.transparency,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        decoration: AppShapes.decoration(
          color: colors.backgroundElevated,
          borderRadius: BorderRadius.circular(AppRadius.xl2),
          side: BorderSide(color: colors.borderAccent, width: AppSizes.s1),
        ),
        child: Row(
          children: [
            const WaveAvatarBadge(size: AppSizes.s36, contained: true),
            SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    FlowModeCopy.titleOf(mode),
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxs),
                  WaveStreamingText(
                    text: message,
                    animate: true,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
