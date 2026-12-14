import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/formatters/measurement_converter.dart';
import 'package:floww/config/widgets/tabs/app_glass_segmented_control.dart';
import 'package:floww/config/widgets/text_field/compact_text_field.dart';

import '../models/onboarding_models.dart';
import '../providers/onboarding_provider.dart';
import 'custom_progress_widget.dart';

class HeightInput extends StatelessWidget {
  const HeightInput({
    super.key,
    required this.question,
    required this.value,
    required this.mainTextStyle,
    required this.suffixTextStyle,
  });

  static const String _cmLabel = 'cm';
  static const String _feetLabel = 'ft / in';
  static const String _typeHint = "Or type it, e.g. 5'6";

  final OnboardingQuestion question;
  final double value;
  final TextStyle mainTextStyle;
  final TextStyle suffixTextStyle;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OnboardingProvider>();
    final inFeet = provider.heightInFeet;
    final min = question.min ?? 0.0;
    final max = question.max ?? 100.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppGlassSegmentedControl<bool>(
          items: const [false, true],
          selected: inFeet,
          labelOf: (feet) => feet ? _feetLabel : _cmLabel,
          onSelected: provider.setHeightInFeet,
        ),
        const SizedBox(height: AppSpacing.xl4),
        if (inFeet)
          _FeetSlider(
            question: question,
            value: value,
            min: min,
            max: max,
            mainTextStyle: mainTextStyle,
          )
        else
          CustomProgressWidget(
            value: value,
            min: min,
            max: max,
            mainText: value.round().toString(),
            suffixText: question.suffixText,
            mainTextStyle: mainTextStyle,
            suffixTextStyle: suffixTextStyle,
            onChanged: (cm) => provider.setAnswer(question.id, cm),
            onDecrease: () =>
                provider.setAnswer(question.id, (value - 1).clamp(min, max)),
            onIncrease: () =>
                provider.setAnswer(question.id, (value + 1).clamp(min, max)),
          ),
        if (inFeet) ...[
          const SizedBox(height: AppSpacing.xl3),
          CompactTextField(
            hintText: _typeHint,
            keyboardType: TextInputType.text,
            onChanged: (text) => provider.setHeightText(question, text),
          ),
        ],
      ],
    );
  }
}

class _FeetSlider extends StatelessWidget {
  const _FeetSlider({
    required this.question,
    required this.value,
    required this.min,
    required this.max,
    required this.mainTextStyle,
  });

  final OnboardingQuestion question;
  final double value;
  final double min;
  final double max;
  final TextStyle mainTextStyle;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<OnboardingProvider>();
    final minInches = MeasurementConverter.cmToInches(min).ceilToDouble();
    final maxInches = MeasurementConverter.cmToInches(max).floorToDouble();
    final inches = MeasurementConverter.cmToInches(
      value,
    ).roundToDouble().clamp(minInches, maxInches);

    return CustomProgressWidget(
      value: inches,
      min: minInches,
      max: maxInches,
      mainText: MeasurementConverter.feetInchesLabel(value),
      mainTextStyle: mainTextStyle,
      onChanged: (next) => provider.setHeightInches(question, next),
      onDecrease: () => provider.setHeightInches(
        question,
        (inches - 1).clamp(minInches, maxInches),
      ),
      onIncrease: () => provider.setHeightInches(
        question,
        (inches + 1).clamp(minInches, maxInches),
      ),
    );
  }
}
