import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';
import 'package:floww/core/workout/widgets/program_prompt_carousel.dart';

class ProgramPromptPanel extends StatefulWidget {
  const ProgramPromptPanel({
    super.key,
    required this.prompt,
    required this.onOpenCard,
  });

  final ProgramPromptItem prompt;
  final ValueChanged<WorkoutHeroCardItem> onOpenCard;

  @override
  State<ProgramPromptPanel> createState() => _ProgramPromptPanelState();
}

class _ProgramPromptPanelState extends State<ProgramPromptPanel> {
  static const double _buttonWidthFactor = 0.56;

  int _index = 0;

  void _onFocused(int index) {
    if (index == _index) return;
    HapticManager.selection();
    setState(() => _index = index);
  }

  void _open(WorkoutHeroCardItem card) {
    HapticManager.light();
    widget.onOpenCard(card);
  }

  @override
  Widget build(BuildContext context) {
    final choices = widget.prompt.choices;
    final focused = choices[_index.clamp(0, choices.length - 1)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: AppSpacing.lg),
        Text(
          widget.prompt.title,
          textAlign: TextAlign.center,
          style: AppTypography.heading3Bold.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.xl3),
        ProgramPromptCarousel(
          cards: [for (final choice in choices) choice.card],
          onFocused: _onFocused,
          onOpen: _open,
        ),
        SizedBox(height: AppSpacing.xl3),
        FractionallySizedBox(
          widthFactor: _buttonWidthFactor,
          child: PillButton(
            variant: PillButtonVariant.primary,
            height: AppSizes.s48,
            label: focused.actionLabel,
            onPressed: () => _open(focused.card),
          ),
        ),
        if (widget.prompt.errorMessage case final error?) ...[
          SizedBox(height: AppSpacing.lg),
          Text(
            error,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: context.colors.destructiveBorder,
            ),
          ),
        ],
      ],
    );
  }
}
