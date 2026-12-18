import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/buttons/radio_select_button/custom_radio_select_button.dart';

import '../data/onboarding_data.dart';
import '../providers/onboarding_provider.dart';
import 'add_item_field.dart';

class OtherEntriesInput extends StatelessWidget {
  const OtherEntriesInput({
    super.key,
    required this.questionId,
    required this.child,
    this.asRows = false,
  });

  final String questionId;
  final Widget child;
  final bool asRows;

  @override
  Widget build(BuildContext context) {
    if (!OnboardingData.takesOtherEntries(questionId)) return child;
    final open = context.select<OnboardingProvider, bool>(
      (provider) => OnboardingData.picksOther(provider.answers, questionId),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        child,
        AnimatedSize(
          duration: AppMotion.expand,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open
              ? Padding(
                  padding: EdgeInsets.only(top: asRows ? 0 : AppSpacing.xl3),
                  child: _OtherEntriesPanel(
                    questionId: questionId,
                    asRows: asRows,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _OtherEntriesPanel extends StatelessWidget {
  const _OtherEntriesPanel({required this.questionId, required this.asRows});

  final String questionId;
  final bool asRows;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OnboardingProvider>();
    final entries = provider.otherEntriesFor(questionId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (asRows)
          for (final entry in entries)
            Padding(
              key: ValueKey(entry),
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: CustomRadioSelectButton(
                title: entry,
                isSelected: true,
                trailingIcon: AppIcons.close,
                onTap: () => provider.removeOtherEntry(questionId, entry),
              ),
            ),
        AddItemField(
          hintText: entries.isEmpty
              ? OnboardingData.otherEntryHints[questionId] ?? ''
              : 'Add another',
          autofocus: entries.isEmpty,
          onAdd: (text) => provider.addOtherEntry(questionId, text),
        ),
        const SizedBox(height: AppSpacing.xl4),
      ],
    );
  }
}
