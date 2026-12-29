import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/core/nutrition/models/food_log_method.dart';
import 'package:floww/core/nutrition/widgets/food_log_main_circle.dart';
import 'package:floww/core/nutrition/widgets/food_log_option_row.dart';

class FoodLogButton extends StatefulWidget {
  const FoodLogButton({super.key, required this.onSelected});

  static const double _maxWidth = AppSizes.s280;
  static const double _gap = AppSpacing.md;

  final ValueChanged<FoodLogMethod> onSelected;

  @override
  State<FoodLogButton> createState() => _FoodLogButtonState();
}

class _FoodLogButtonState extends State<FoodLogButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _menu = AnimationController(
    vsync: this,
    duration: AppMotion.foodMenuOpen,
    reverseDuration: AppMotion.foodMenuClose,
  )..addStatusListener(_onStatus);

  late final CurvedAnimation _turn = CurvedAnimation(
    parent: _menu,
    curve: const Interval(0, 0.6, curve: Curves.easeInOutCubic),
  );

  late final Map<FoodLogMethod, CurvedAnimation> _rises = {
    for (final method in FoodLogMethod.values)
      method: _partOf(
        AppMotion.foodMenuStep * method.index,
        AppMotion.foodMenuRiseSpan,
        AppMotion.foodMenuRiseCurve,
      ),
  };

  late final Map<FoodLogMethod, CurvedAnimation> _stretches = {
    for (final method in FoodLogMethod.values)
      method: _partOf(
        AppMotion.foodMenuStep * method.index + AppMotion.foodMenuStretchDelay,
        AppMotion.foodMenuStretchSpan,
        AppMotion.foodMenuStretchCurve,
      ),
  };

  bool _isOpen = false;

  CurvedAnimation _partOf(double start, double span, Curve curve) =>
      CurvedAnimation(
        parent: _menu,
        curve: Interval(start, start + span, curve: curve),
        reverseCurve: Interval(
          start,
          start + span,
          curve: AppMotion.foodMenuCloseCurve,
        ),
      );

  void _onStatus(AnimationStatus status) => setState(() {});

  void _setOpen(bool isOpen) {
    if (isOpen == _isOpen) return;
    HapticManager.light();
    setState(() => _isOpen = isOpen);
    if (MediaQuery.disableAnimationsOf(context)) {
      _menu.value = isOpen ? 1 : 0;
    } else if (isOpen) {
      _menu.forward();
    } else {
      _menu.reverse();
    }
  }

  void _select(FoodLogMethod method) {
    if (!_isOpen) return;
    _setOpen(false);
    widget.onSelected(method);
  }

  @override
  void dispose() {
    for (final part in [..._rises.values, ..._stretches.values]) {
      part.dispose();
    }
    _turn.dispose();
    _menu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasOptions = !_menu.isDismissed;

    return PopScope(
      canPop: !_isOpen,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _setOpen(false);
      },
      child: TapRegion(
        consumeOutsideTaps: _isOpen,
        onTapOutside: (_) => _setOpen(false),
        child: RepaintBoundary(
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomRight,
            children: [
              if (hasOptions) _FoodLogShade(openness: _menu),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: FoodLogButton._maxWidth,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (hasOptions)
                      IntrinsicWidth(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final method in FoodLogMethod.values)
                              Padding(
                                padding: const EdgeInsets.only(
                                  right: AppSpacing.sm,
                                  bottom: FoodLogButton._gap,
                                ),
                                child: _FoodLogRise(
                                  method: method,
                                  rise: _rises[method]!,
                                  child: FoodLogOptionRow(
                                    method: method,
                                    stretch: _stretches[method]!,
                                    onTap: () => _select(method),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    FoodLogMainCircle(
                      openness: _turn,
                      isOpen: _isOpen,
                      onPressed: () => _setOpen(!_isOpen),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FoodLogShade extends StatelessWidget {
  const _FoodLogShade({required this.openness});

  static const double _radius = AppSizes.s360;
  static const double _offset = FoodLogMainCircle.size / 2 - _radius;

  final Animation<double> openness;

  @override
  Widget build(BuildContext context) {
    final shade = context.colors.backgroundPrimary;

    return Positioned(
      right: _offset,
      bottom: _offset,
      width: _radius * 2,
      height: _radius * 2,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: openness,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  shade.withValues(alpha: AppOpacity.guideMoving),
                  shade.withValues(alpha: 0),
                ],
                stops: const [0.2, 1],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FoodLogRise extends StatelessWidget {
  const _FoodLogRise({
    required this.method,
    required this.rise,
    required this.child,
  });

  static const double _toButton =
      (FoodLogOptionRow.height + FoodLogMainCircle.size) / 2 +
      FoodLogButton._gap;
  static const double _toNext = FoodLogOptionRow.height + FoodLogButton._gap;

  final FoodLogMethod method;
  final Animation<double> rise;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rowsBelow = FoodLogMethod.values.length - 1 - method.index;
    final distance = _toButton + _toNext * rowsBelow;

    return AnimatedBuilder(
      animation: rise,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, distance * (1 - rise.value)),
        child: child,
      ),
      child: RepaintBoundary(child: child),
    );
  }
}
