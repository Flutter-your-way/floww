import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/workout/models/add_exercise_view_data.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/widgets/value_stepper.dart';

class CalSetRatingCard extends StatelessWidget {
  const CalSetRatingCard({
    super.key,
    required this.form,
    required this.pain,
    required this.maxPain,
    required this.onForm,
    required this.onPain,
  });

  static const int _warnPain = 3;
  static const int _labelFlex = 3;
  static const int _stepperFlex = 2;

  final SetForm? form;
  final int pain;
  final int maxPain;
  final ValueChanged<SetForm> onForm;
  final ValueChanged<int> onPain;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'How was that set?',
            style: AppTypography.bodyMediumSemiBold.copyWith(
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            'Form and pain drive your next stage: clean sets move you up, '
            'pain of 3/10 or more steps you back.',
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              for (final option in SetForm.values) ...[
                Expanded(
                  child: PillButton(
                    variant: form == option
                        ? PillButtonVariant.primary
                        : PillButtonVariant.neutral,
                    large: false,
                    label: option.label,
                    onPressed: () => onForm(option),
                  ),
                ),
                if (option != SetForm.values.last)
                  SizedBox(width: AppSpacing.md),
              ],
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                flex: _labelFlex,
                child: Text(
                  pain >= _warnPain
                      ? 'Pain $pain/10: WAVE regresses this move next time.'
                      : 'Pain (0–10)',
                  style: AppTypography.bodySmallMedium.copyWith(
                    color: pain >= _warnPain
                        ? colors.warning
                        : colors.textSecondary,
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                flex: _stepperFlex,
                child: ValueStepper(
                  target: AddExerciseTargetItem(
                    label: 'Pain',
                    value: '$pain',
                    unit: '',
                    canDecrease: pain > 0,
                    canIncrease: pain < maxPain,
                  ),
                  onAdjust: (delta) => onPain(pain + delta),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
