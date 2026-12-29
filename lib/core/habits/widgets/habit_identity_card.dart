import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/view_models/habit_look_view_model.dart';
import 'package:floww/core/habits/widgets/habit_icon.dart';
import 'package:floww/core/habits/widgets/habit_tone.dart';

class HabitIdentityCard extends StatelessWidget {
  const HabitIdentityCard({
    super.key,
    required this.nameHint,
    required this.descriptionHint,
    required this.onNameChanged,
    required this.onDescriptionChanged,
    this.nameController,
    this.descriptionController,
  });

  final String nameHint;
  final String descriptionHint;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onDescriptionChanged;
  final TextEditingController? nameController;
  final TextEditingController? descriptionController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final look = context.watch<HabitLookViewModel>();
    final accent = look.icon.accentOf(context, color: look.color);

    return AnimatedContainer(
      duration: AppMotion.expand,
      curve: AppMotion.expandCurve,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppShapes.decoration(
        color: Color.alphaBlend(
          accent.withValues(alpha: AppOpacity.accentCardFillQuiet),
          colors.backgroundPrimary,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(
          color: accent.withValues(alpha: AppOpacity.accentCardBorder),
          width: AppSizes.s1,
        ),
      ),
      child: Row(
        children: [
          _HabitPreviewIcon(
            icon: look.icon,
            color: look.color,
            emoji: look.emoji,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HabitIdentityField(
                  hint: nameHint,
                  style: AppTypography.bodyLargeSemiBold,
                  accent: accent,
                  controller: nameController,
                  onChanged: onNameChanged,
                ),
                Divider(
                  height: AppSizes.s1,
                  thickness: AppSizes.s1,
                  color: colors.borderSubtle,
                ),
                _HabitIdentityField(
                  hint: descriptionHint,
                  style: AppTypography.bodySmallMedium,
                  accent: accent,
                  controller: descriptionController,
                  onChanged: onDescriptionChanged,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitPreviewIcon extends StatelessWidget {
  const _HabitPreviewIcon({
    required this.icon,
    required this.color,
    required this.emoji,
  });

  final HabitIconKind icon;
  final HabitColorKind? color;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    final accent = icon.accentOf(context, color: color);

    return AnimatedContainer(
      duration: AppMotion.expand,
      curve: AppMotion.expandCurve,
      width: AppSizes.s72,
      height: AppSizes.s72,
      alignment: Alignment.center,
      decoration: AppShapes.decoration(
        color: accent.withValues(alpha: AppOpacity.accentCardFill),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: AnimatedSwitcher(
        duration: AppMotion.expand,
        switchInCurve: AppMotion.pop,
        switchOutCurve: AppMotion.collapseCurve,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: HabitIcon(
          key: ValueKey((icon, color, emoji)),
          kind: icon,
          emoji: emoji,
          size: AppSizes.s56,
          color: accent,
          tone: color?.accentOf(context),
        ),
      ),
    );
  }
}

class _HabitIdentityField extends StatelessWidget {
  const _HabitIdentityField({
    required this.hint,
    required this.style,
    required this.accent,
    required this.onChanged,
    this.controller,
  });

  final String hint;
  final TextStyle style;
  final Color accent;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: style.copyWith(color: colors.textPrimary),
      cursorColor: accent,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        isDense: true,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        hintText: hint,
        hintStyle: style.copyWith(color: colors.textFaint),
      ),
    );
  }
}
