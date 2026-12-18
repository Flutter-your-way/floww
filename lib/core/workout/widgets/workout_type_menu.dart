import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/widgets/workout_type_card.dart';
import 'package:floww/core/workout/widgets/workout_type_title_label.dart';

Future<WorkoutDiscipline?> showWorkoutTypeMenu({
  required BuildContext context,
  required Rect anchor,
  required List<WorkoutDiscipline> disciplines,
  required WorkoutDiscipline selected,
  required String title,
  required VoidCallback onClosed,
}) {
  final route = PageRouteBuilder<WorkoutDiscipline>(
    opaque: false,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: AppMotion.typeMenuOpen,
    reverseTransitionDuration: AppMotion.typeMenuClose,
    pageBuilder: (context, animation, secondaryAnimation) => WorkoutTypeMenu(
      anchor: anchor,
      animation: animation,
      title: title,
      disciplines: disciplines,
      selected: selected,
    ),
  );
  final result = Navigator.of(context).push(route);
  final animation = route.animation;
  if (animation == null) {
    onClosed();
    return result;
  }
  void listener(AnimationStatus status) {
    if (!status.isDismissed) return;
    animation.removeStatusListener(listener);
    onClosed();
  }

  animation.addStatusListener(listener);
  return result;
}

class WorkoutTypeMenu extends StatefulWidget {
  const WorkoutTypeMenu({
    super.key,
    required this.anchor,
    required this.animation,
    required this.title,
    required this.disciplines,
    required this.selected,
  });

  final Rect anchor;
  final Animation<double> animation;
  final String title;
  final List<WorkoutDiscipline> disciplines;
  final WorkoutDiscipline selected;

  @override
  State<WorkoutTypeMenu> createState() => _WorkoutTypeMenuState();
}

class _WorkoutTypeMenuState extends State<WorkoutTypeMenu> {
  static const double _cardPitch = AppSizes.s96 + AppSpacing.md;

  WorkoutDiscipline? _picked;
  Timer? _closeTimer;
  late List<CurvedAnimation> _cards = _buildCards();

  List<CurvedAnimation> _buildCards() {
    final count = widget.disciplines.length;
    final room = 1 - AppMotion.typeMenuRowLead - AppMotion.typeMenuRowSpan;
    final step = count > 1
        ? math.min(AppMotion.typeMenuRowStart, room / (count - 1))
        : 0.0;
    return [
      for (var i = 0; i < count; i++)
        CurvedAnimation(
          parent: widget.animation,
          curve: Interval(
            AppMotion.typeMenuRowLead + step * i,
            AppMotion.typeMenuRowLead + step * i + AppMotion.typeMenuRowSpan,
          ),
        ),
    ];
  }

  void _disposeCards() {
    for (final card in _cards) {
      card.dispose();
    }
  }

  @override
  void didUpdateWidget(WorkoutTypeMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation == widget.animation &&
        oldWidget.disciplines.length == widget.disciplines.length) {
      return;
    }
    _disposeCards();
    _cards = _buildCards();
  }

  @override
  void dispose() {
    _closeTimer?.cancel();
    _disposeCards();
    super.dispose();
  }

  void _close([WorkoutDiscipline? result]) {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    Navigator.of(context).pop(result);
  }

  void _pick(WorkoutDiscipline discipline) {
    if (_picked != null) return;
    setState(() => _picked = discipline);
    if (discipline == widget.selected) {
      _close(discipline);
      return;
    }
    HapticManager.selection();
    _closeTimer = Timer(AppMotion.typeMenuPickHold, () => _close(discipline));
  }

  void _dismiss() {
    if (_picked != null) return;
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final inset = context.sizes.screenHorizontalPadding;
    final anchor = widget.anchor;
    final disciplines = widget.disciplines;
    final selected = _picked ?? widget.selected;
    final count = disciplines.length;
    final deckTop = anchor.bottom + AppSpacing.md;
    final deckHeight = count * _cardPitch - AppSpacing.md;

    return Stack(
      children: [
        Positioned.fill(
          child: WorkoutTypeMenuVeil(
            animation: widget.animation,
            glowHeight:
                anchor.top +
                (deckTop + deckHeight - anchor.top) *
                    AppMotion.typeMenuGlowHeightFactor,
          ),
        ),
        Positioned.fromRect(
          rect: anchor,
          child: Semantics(
            button: true,
            label: widget.title,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _dismiss,
              child: Material(
                type: MaterialType.transparency,
                child: WorkoutTypeTitleLabel(
                  title: _picked?.label ?? widget.title,
                  openProgress: widget.animation,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: deckTop,
          left: inset,
          right: inset,
          height: math.max(0, deckHeight),
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = count - 1; i >= 0; i--)
                  Positioned(
                    top: i * _cardPitch,
                    left: 0,
                    right: 0,
                    height: AppSizes.s96,
                    child: WorkoutTypeCard(
                      key: ValueKey(disciplines[i]),
                      discipline: disciplines[i],
                      isSelected: disciplines[i] == selected,
                      progress: _cards[i],
                      deckOffset:
                          i * _cardPitch * AppMotion.typeMenuDeckTravel +
                          AppMotion.typeMenuRowRise,
                      onTap: () => _pick(disciplines[i]),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_picked != null) const Positioned.fill(child: AbsorbPointer()),
      ],
    );
  }
}

class WorkoutTypeMenuVeil extends StatelessWidget {
  const WorkoutTypeMenuVeil({
    super.key,
    required this.animation,
    required this.glowHeight,
  });

  final Animation<double> animation;
  final double glowHeight;

  @override
  Widget build(BuildContext context) {
    final scrim = context.colors.scrim;
    final glow = DecoratedBox(
      decoration: BoxDecoration(gradient: context.gradients.orbLight),
    );

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final depth = AppMotion.typeMenuBlurCurve.transform(animation.value);
          if (depth <= 0) return const SizedBox.shrink();
          final sigma = AppMotion.typeMenuBlurSigma * depth;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (sigma > AppMotion.typeMenuBlurFloor)
                ClipRect(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(
                      sigmaX: sigma,
                      sigmaY: sigma,
                      tileMode: TileMode.clamp,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ColoredBox(
                color: scrim.withValues(alpha: AppOpacity.menuScrim * depth),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: glowHeight,
                child: Opacity(
                  opacity: depth,
                  child: Transform.scale(
                    scaleY:
                        AppMotion.typeMenuGlowStartScale +
                        (1 - AppMotion.typeMenuGlowStartScale) * depth,
                    alignment: Alignment.topCenter,
                    child: child,
                  ),
                ),
              ),
            ],
          );
        },
        child: glow,
      ),
    );
  }
}
