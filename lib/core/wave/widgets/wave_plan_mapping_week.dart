import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/core/wave/models/wave_plan_preview.dart';
import 'package:floww/core/wave/widgets/wave_card.dart';

class WavePlanMappingWeek extends StatefulWidget {
  const WavePlanMappingWeek({super.key, required this.days});

  final List<WavePlanPreviewDay> days;

  @override
  State<WavePlanMappingWeek> createState() => _WavePlanMappingWeekState();
}

class _WavePlanMappingWeekState extends State<WavePlanMappingWeek>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.wavePlanBuildTile,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _entranceOf(int index) {
    const span = AppMotion.wavePlanBuildTileSpan;
    final start = (1 - span) * index / widget.days.length;
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(start, start + span, curve: AppMotion.enter),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, day) in widget.days.indexed)
          _MappedDay(day: day, entrance: _entranceOf(index)),
      ],
    );
  }
}

class _MappedDay extends StatelessWidget {
  const _MappedDay({required this.day, required this.entrance});

  final WavePlanPreviewDay day;
  final Animation<double> entrance;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FadeTransition(
      opacity: entrance,
      child: ScaleTransition(
        alignment: Alignment.centerLeft,
        scale: Tween<double>(
          begin: AppMotion.wavePlanBuildTileScale,
          end: 1,
        ).animate(entrance),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              SizedBox(
                width: AppSizes.s40,
                child: WaveSectionLabel(label: day.dateLabel),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  day.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMediumBold.copyWith(
                    color: day.isRest ? colors.textDim : colors.textPrimary,
                  ),
                ),
              ),
              if (!day.isRest)
                Text(
                  day.detail,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
