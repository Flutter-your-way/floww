import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/widgets/workout_type_card.dart';
import 'package:floww/core/workout/widgets/workout_type_title_label.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';

Future<WorkoutDiscipline?> showWorkoutTypeMenu({
  required BuildContext context,
  required Rect anchor,
  required List<WorkoutDiscipline> disciplines,
  required WorkoutDiscipline selected,
  required String title,
}) {
  final scrim = context.colors.scrim.withValues(alpha: AppOpacity.menuScrim);
  return showGeneralDialog<WorkoutDiscipline>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: scrim,
    transitionDuration: AppMotion.typeMenuOpen,
    pageBuilder: (context, animation, secondaryAnimation) => WorkoutTypeMenu(
      anchor: anchor,
      animation: animation,
      title: title,
      disciplines: disciplines,
      selected: selected,
    ),
  );
}

class WorkoutTypeMenu extends StatelessWidget {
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

  static const double _backdropBlur = AppSizes.s16;

  Animation<double> _cardProgress(int index) => CurvedAnimation(
    parent: animation,
    curve: Interval(
      AppMotion.typeMenuRowStart * index,
      AppMotion.typeMenuRowStart * index + AppMotion.typeMenuRowSpan,
      curve: AppMotion.typeMenuCurve,
    ),
    reverseCurve: AppMotion.collapseCurve,
  );

  @override
  Widget build(BuildContext context) {
    final inset = context.sizes.screenHorizontalPadding;

    return Stack(
      children: [
        Positioned(
          top: anchor.bottom,
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            child: ClipRect(
              child: AnimatedBuilder(
                animation: animation,
                builder: (context, child) => Opacity(
                  opacity: AppMotion.typeMenuBlurCurve.transform(
                    animation.value,
                  ),
                  child: child,
                ),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(
                    sigmaX: _backdropBlur,
                    sigmaY: _backdropBlur,
                    tileMode: TileMode.clamp,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
        Positioned.fromRect(
          rect: anchor,
          child: Semantics(
            button: true,
            label: title,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
              child: Material(
                type: MaterialType.transparency,
                child: WorkoutTypeTitleLabel(
                  title: title,
                  openProgress: animation,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: anchor.bottom + AppSpacing.md,
          left: inset,
          right: inset,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < disciplines.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == disciplines.length - 1 ? 0 : AppSpacing.md,
                    ),
                    child: WorkoutTypeCard(
                      discipline: disciplines[i],
                      isSelected: disciplines[i] == selected,
                      progress: _cardProgress(i),
                      onTap: () => Navigator.of(context).pop(disciplines[i]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
