import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/core/workout/models/add_exercise_view_data.dart';
import 'package:floww/core/workout/widgets/value_stepper.dart';

class CalGateInputRow extends StatelessWidget {
  const CalGateInputRow({
    super.key,
    required this.gate,
    required this.onChanged,
  });

  static const int _timedStep = 5;
  static const int _labelFlex = 3;
  static const int _stepperFlex = 2;

  final CalGateInputItem gate;
  final ValueChanged<double> onChanged;

  int get _step => gate.unit == 's' ? _timedStep : 1;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final value = gate.value.round();

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            flex: _labelFlex,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gate.name,
                  style: AppTypography.bodyMediumSemiBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  'Target ${gate.gate.round()} ${gate.unit} · '
                  '${gate.passes ? 'Pass' : 'Not yet'}',
                  style: AppTypography.captionSemiBold.copyWith(
                    color: gate.passes ? colors.success : colors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            flex: _stepperFlex,
            child: ValueStepper(
              target: AddExerciseTargetItem(
                label: gate.unit,
                value: '$value',
                unit: '',
                canDecrease: value > 0,
                canIncrease: value < gate.max,
              ),
              onAdjust: (delta) => onChanged(
                (value + delta * _step).clamp(0, gate.max).toDouble(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
