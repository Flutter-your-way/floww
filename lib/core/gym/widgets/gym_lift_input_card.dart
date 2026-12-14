import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/app_toggle.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/gym/models/gym_placement_view_data.dart';
import 'package:floww/core/gym/view_models/gym_placement_view_model.dart';
import 'package:floww/core/workout/models/add_exercise_view_data.dart';
import 'package:floww/core/workout/widgets/value_stepper.dart';

class GymLiftInputCard extends StatelessWidget {
  const GymLiftInputCard({
    super.key,
    required this.lift,
    required this.recentLabel,
    required this.onLoad,
    required this.onReps,
    required this.onRecent,
  });

  final GymLiftInputItem lift;
  final String recentLabel;
  final ValueChanged<int> onLoad;
  final ValueChanged<int> onReps;
  final ValueChanged<bool> onRecent;

  String get _load => lift.loadKg == lift.loadKg.roundToDouble()
      ? '${lift.loadKg.round()}'
      : lift.loadKg.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final recent = lift.trainedRecently;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  lift.name,
                  style: AppTypography.bodyMediumSemiBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Text(
                recentLabel,
                style: AppTypography.captionSemiBold.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              AppToggle(value: recent, onChanged: onRecent),
            ],
          ),
          SizedBox(height: AppSpacing.xxs),
          Text(
            lift.targetLabel,
            style: AppTypography.captionSemiBold.copyWith(
              color: colors.textTertiary,
            ),
          ),
          if (recent) ...[
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: ValueStepper(
                    target: AddExerciseTargetItem(
                      label: 'Load',
                      value: _load,
                      unit: 'kg',
                      canDecrease: lift.loadKg > 0,
                      canIncrease: lift.loadKg < lift.maxLoadKg,
                    ),
                    onAdjust: onLoad,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ValueStepper(
                    target: AddExerciseTargetItem(
                      label: 'Reps',
                      value: '${lift.reps}',
                      unit: 'RPE 8+',
                      canDecrease: lift.reps > GymLiftLimits.minReps,
                      canIncrease: lift.reps < GymLiftLimits.maxReps,
                    ),
                    onAdjust: onReps,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: AppSpacing.md),
          Text(
            lift.resultLabel,
            style: AppTypography.captionSemiBold.copyWith(
              color: lift.passes ? colors.success : colors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
