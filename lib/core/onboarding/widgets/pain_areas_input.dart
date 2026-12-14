import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';

import '../data/onboarding_data.dart';
import '../models/onboarding_models.dart';
import '../providers/onboarding_provider.dart';
import 'add_item_field.dart';
import 'onboarding_slider_row.dart';

class PainAreasInput extends StatelessWidget {
  const PainAreasInput({super.key, required this.question});

  final OnboardingQuestion question;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OnboardingProvider>();
    final areas = OnboardingData.injuryOtherAreasOf(provider.answers);
    final q = question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in areas.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl3),
            child: OnboardingSliderRow(
              key: ValueKey(entry.key),
              title: entry.key,
              valueText: entry.value.toInt().toString(),
              value: entry.value,
              min: q.min ?? 0,
              max: q.max ?? 10,
              suffixText: q.suffixText,
              onChanged: (value) =>
                  provider.setPainAreaLevel(entry.key, value.roundToDouble()),
              onRemove: () => provider.removePainArea(entry.key),
            ),
          ),
        AddItemField(
          hintText: areas.isEmpty ? q.title : 'Add another area',
          onAdd: provider.addPainArea,
        ),
      ],
    );
  }
}
