import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class FlowPeriodHeader extends StatelessWidget {
  const FlowPeriodHeader({
    super.key,
    required this.title,
    required this.caption,
    required this.movedBack,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    this.hint,
  });

  static const Interval _fadeWindow = Interval(0.5, 1, curve: Curves.easeOut);

  final String title;
  final String caption;
  final bool movedBack;
  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enterFrom = movedBack ? -1.0 : 1.0;
    final hint = this.hint;
    final isHinting = hint != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _SwipeChevron(
              icon: AppIcons.chevronLeft,
              isAvailable: canGoPrevious,
              isHinting: isHinting,
              direction: -1,
              onTap: onPrevious,
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.expand,
                switchInCurve: AppMotion.expandCurve,
                switchOutCurve: AppMotion.collapseCurve,
                transitionBuilder: (child, animation) {
                  final isIncoming = child.key == ValueKey(title);
                  final dx = isIncoming ? enterFrom : -enterFrom;
                  return FadeTransition(
                    opacity: CurvedAnimation(
                      parent: animation,
                      curve: _fadeWindow,
                    ),
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: Offset(dx * AppMotion.stepperSlide, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Column(
                  key: ValueKey(title),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: AppTypography.heading4SemiBold.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.xxs),
                    Text(
                      caption,
                      textAlign: TextAlign.center,
                      style: AppTypography.captionMedium.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _SwipeChevron(
              icon: AppIcons.chevronRight,
              isAvailable: canGoNext,
              isHinting: isHinting,
              direction: 1,
              onTap: onNext,
            ),
          ],
        ),
        AnimatedSize(
          duration: AppMotion.expand,
          curve: AppMotion.expandCurve,
          child: AnimatedSwitcher(
            duration: AppMotion.expand,
            child: hint == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    key: ValueKey(hint),
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Center(child: _SwipeHintPill(label: hint)),
                  ),
          ),
        ),
      ],
    );
  }
}

class _SwipeChevron extends StatefulWidget {
  const _SwipeChevron({
    required this.icon,
    required this.isAvailable,
    required this.isHinting,
    required this.direction,
    required this.onTap,
  });

  static const Duration _driftDuration = Duration(milliseconds: 900);
  static const double _drift = AppSizes.s4;

  final IconData icon;
  final bool isAvailable;
  final bool isHinting;
  final double direction;
  final VoidCallback onTap;

  @override
  State<_SwipeChevron> createState() => _SwipeChevronState();
}

class _SwipeChevronState extends State<_SwipeChevron>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _SwipeChevron._driftDuration,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  bool get _shouldDrift => widget.isHinting && widget.isAvailable;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_SwipeChevron oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (_shouldDrift) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else if (_controller.isAnimating || _controller.value != 0) {
      _controller.animateTo(0, duration: AppMotion.expand);
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final opacity = !widget.isAvailable
        ? 0.0
        : _shouldDrift
        ? 1.0
        : AppOpacity.muscleSecondary;

    return IgnorePointer(
      ignoring: !widget.isAvailable,
      child: PressScale(
        haptic: true,
        onTap: widget.onTap,
        child: AnimatedOpacity(
          duration: AppMotion.expand,
          opacity: opacity,
          child: AnimatedBuilder(
            animation: _curve,
            builder: (context, child) => Transform.translate(
              offset: Offset(
                widget.direction * _SwipeChevron._drift * _curve.value,
                0,
              ),
              child: child,
            ),
            child: SizedBox(
              width: AppSizes.s44,
              height: AppSizes.s44,
              child: AppGlyph(
                widget.icon,
                size: AppIconSizes.xl,
                color: _shouldDrift ? colors.primaryAlt : colors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwipeHintPill extends StatelessWidget {
  const _SwipeHintPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      decoration: AppShapes.decoration(
        color: colors.tint,
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(color: colors.borderAccent, width: AppSizes.s1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppGlyph(
            AppIcons.compass,
            size: AppIconSizes.sm,
            color: colors.primary,
          ),
          SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: AppTypography.captionSemiBold.copyWith(
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
