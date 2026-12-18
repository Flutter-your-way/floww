import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/images/remote_image.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';

class WorkoutTypeCard extends StatefulWidget {
  const WorkoutTypeCard({
    super.key,
    required this.discipline,
    required this.isSelected,
    required this.progress,
    required this.onTap,
    this.deckOffset = AppMotion.typeMenuRowRise,
  });

  final WorkoutDiscipline discipline;
  final bool isSelected;
  final Animation<double> progress;
  final VoidCallback onTap;
  final double deckOffset;

  @override
  State<WorkoutTypeCard> createState() => _WorkoutTypeCardState();
}

class _WorkoutTypeCardState extends State<WorkoutTypeCard>
    with TickerProviderStateMixin {
  late final AnimationController _selection = AnimationController(
    vsync: this,
    duration: AppMotion.typeMenuSelect,
    value: widget.isSelected ? 1 : 0,
  );
  late final AnimationController _sheen = AnimationController(
    vsync: this,
    duration: AppMotion.typeMenuSheen,
  );
  late CurvedAnimation _rise;
  late CurvedAnimation _fade;

  @override
  void initState() {
    super.initState();
    _bind();
  }

  void _bind() {
    final progress = widget.progress;
    _rise = CurvedAnimation(
      parent: progress,
      curve: AppMotion.typeMenuSpring,
      reverseCurve: AppMotion.collapseCurve,
    );
    _fade = CurvedAnimation(
      parent: progress,
      curve: AppMotion.typeMenuFadeIn,
      reverseCurve: AppMotion.typeMenuFadeOut,
    );
  }

  void _unbind() {
    _rise.dispose();
    _fade.dispose();
  }

  @override
  void didUpdateWidget(WorkoutTypeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _unbind();
      _bind();
    }
    if (oldWidget.isSelected == widget.isSelected) return;
    _selection.animateTo(
      widget.isSelected ? 1 : 0,
      curve: AppMotion.typeMenuSelectCurve,
    );
    if (widget.isSelected) _sheen.forward(from: 0);
  }

  @override
  void dispose() {
    _unbind();
    _selection.dispose();
    _sheen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final discipline = widget.discipline;

    return Semantics(
      button: true,
      selected: widget.isSelected,
      label: discipline.label,
      excludeSemantics: true,
      child: FadeTransition(
        opacity: _fade,
        child: AnimatedBuilder(
          animation: _rise,
          builder: (context, child) {
            final rise = _rise.value;
            final lift = 1 - rise;
            final scale =
                AppMotion.typeMenuCardStartScale +
                (1 - AppMotion.typeMenuCardStartScale) * rise;
            return Transform(
              alignment: Alignment.topCenter,
              transform: Matrix4.identity()
                ..setEntry(3, 2, AppMotion.typeMenuPerspective)
                ..translateByDouble(0, -lift * widget.deckOffset, 0, 1)
                ..rotateX(lift * AppMotion.typeMenuCardTilt)
                ..scaleByDouble(scale, scale, 1, 1),
              child: child,
            );
          },
          child: PressScale(
            onTap: widget.onTap,
            child: WorkoutTypeCardBody(
              discipline: discipline,
              entrance: widget.progress,
              selection: _selection,
              sheen: _sheen,
            ),
          ),
        ),
      ),
    );
  }
}

class WorkoutTypeCardBody extends StatelessWidget {
  const WorkoutTypeCardBody({
    super.key,
    required this.discipline,
    required this.entrance,
    required this.selection,
    required this.sheen,
  });

  final WorkoutDiscipline discipline;
  final Animation<double> entrance;
  final Animation<double> selection;
  final Animation<double> sheen;

  static const double _idlePhotoOpacity = 0.55;
  static const double _idleTitleOpacity = 0.72;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = colors.primary;
    final idleTitle = colors.textPrimary.withValues(alpha: _idleTitleOpacity);
    final radius = BorderRadius.circular(AppRadius.lg);
    final photo = RemoteImage(
      url: discipline.photo,
      fallbackIcon: discipline.icon,
      fallbackIconSize: AppIconSizes.md,
      alignment: Alignment.centerRight,
      showSpinner: false,
    );

    return AnimatedBuilder(
      animation: Listenable.merge([entrance, selection]),
      builder: (context, child) {
        final picked = selection.value.clamp(0.0, 1.0);
        final unsettled =
            1 - AppMotion.typeMenuPhotoCurve.transform(entrance.value);

        return Container(
          height: AppSizes.s96,
          clipBehavior: Clip.antiAlias,
          decoration: AppShapes.decoration(
            color: colors.backgroundPrimary,
            borderRadius: radius,
            shadows: picked > 0
                ? [
                    BoxShadow(
                      color: accent.withValues(
                        alpha: AppOpacity.buttonGlowStrong * picked,
                      ),
                      blurRadius: AppSizes.s24,
                    ),
                  ]
                : null,
          ),
          foregroundDecoration: AppShapes.decoration(
            borderRadius: radius,
            side: BorderSide(
              color: Color.lerp(colors.borderSubtle, accent, picked)!,
              width: lerpDouble(AppSizes.s1, AppSizes.s2, picked)!,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              WorkoutTypeCardPhoto(
                opacity: lerpDouble(_idlePhotoOpacity, 1, picked)!,
                zoom:
                    1 +
                    AppMotion.typeMenuKenBurns * unsettled +
                    AppMotion.typeMenuPickZoom * picked,
                child: child!,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  children: [
                    WorkoutTypeIconDisc(discipline: discipline),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: WorkoutTypeCardTitle(
                        label: discipline.label,
                        color: Color.lerp(idleTitle, accent, picked)!,
                        glow: picked,
                      ),
                    ),
                  ],
                ),
              ),
              WorkoutTypeCardSheen(sheen: sheen),
            ],
          ),
        );
      },
      child: photo,
    );
  }
}

class WorkoutTypeCardPhoto extends StatelessWidget {
  const WorkoutTypeCardPhoto({
    super.key,
    required this.opacity,
    required this.zoom,
    required this.child,
  });

  final double opacity;
  final double zoom;
  final Widget child;

  static const double _photoWidthFactor = 0.84;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: FractionallySizedBox(
        widthFactor: _photoWidthFactor,
        heightFactor: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(
              child: Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: zoom,
                  alignment: Alignment.centerRight,
                  child: child,
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: context.gradients.photoSideScrim,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WorkoutTypeCardTitle extends StatelessWidget {
  const WorkoutTypeCardTitle({
    super.key,
    required this.label,
    required this.color,
    required this.glow,
  });

  final String label;
  final Color color;
  final double glow;

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.primary;

    return Text(
      label,
      maxLines: 1,
      style: AppTypography.heading3ExtraBoldItalic.copyWith(
        color: color,
        shadows: glow > 0
            ? [
                Shadow(
                  color: accent.withValues(
                    alpha: AppOpacity.buttonGlowStrong * glow,
                  ),
                  blurRadius: AppSizes.s16,
                ),
              ]
            : null,
      ),
    );
  }
}

class WorkoutTypeCardSheen extends StatelessWidget {
  const WorkoutTypeCardSheen({super.key, required this.sheen});

  final Animation<double> sheen;

  static const double _width = 0.34;
  static const double _height = 2.4;
  static const double _angle = 0.32;
  static const double _reach = 2.6;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: sheen,
          builder: (context, child) {
            final t = sheen.value;
            if (t <= 0 || t >= 1) return const SizedBox.shrink();
            final sweep = AppMotion.typeMenuSheenCurve.transform(t);
            return Align(
              alignment: Alignment(-_reach + 2 * _reach * sweep, 0),
              child: child,
            );
          },
          child: FractionallySizedBox(
            widthFactor: _width,
            heightFactor: _height,
            child: Transform.rotate(
              angle: _angle,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: context.gradients.premiumSheen,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WorkoutTypeIconDisc extends StatelessWidget {
  const WorkoutTypeIconDisc({super.key, required this.discipline});

  final WorkoutDiscipline discipline;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: AppSizes.s40,
      height: AppSizes.s40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.textPrimary.withValues(alpha: AppOpacity.frostedTile),
        border: Border.all(color: colors.borderMedium, width: AppSizes.s1),
      ),
      child: AppGlyph(discipline.icon, size: AppIconSizes.sm),
    );
  }
}
