import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/sheets/app_sheet_header.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/view_models/habit_look_view_model.dart';
import 'package:floww/core/habits/widgets/habit_emoji_option.dart';
import 'package:floww/core/habits/widgets/habit_icon.dart';
import 'package:floww/core/habits/widgets/habit_picker_strip.dart';
import 'package:floww/core/habits/widgets/habit_tone.dart';

class HabitLookFields extends StatefulWidget {
  const HabitLookFields({super.key});

  @override
  State<HabitLookFields> createState() => _HabitLookFieldsState();
}

class _HabitLookFieldsState extends State<HabitLookFields> {
  static const int _iconRows = 2;

  final FocusNode _emojiFocus = FocusNode();

  @override
  void dispose() {
    _emojiFocus.dispose();
    super.dispose();
  }

  bool _enterEmoji(HabitLookViewModel look, String input) {
    final isEntered = look.enterEmoji(input);
    if (isEntered) HapticManager.selection();
    return isEntered;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitLookViewModel>(
      builder: (context, look, child) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListenableBuilder(
            listenable: _emojiFocus,
            builder: (context, child) => AppSheetFieldLabel(
              label: _emojiFocus.hasFocus ? look.emojiHint : look.iconLabel,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          HabitPickerStrip(
            rows: _iconRows,
            itemCount: look.iconOptionCount,
            initialIndex: look.iconOptionIndex,
            itemBuilder: (context, index) {
              if (index == 0) {
                return HabitEmojiOption(
                  emoji: look.emoji,
                  accent: look.icon.accentOf(context, color: look.color),
                  caption: look.emojiCaption,
                  label: look.emojiLabel,
                  focusNode: _emojiFocus,
                  onEntered: (input) => _enterEmoji(look, input),
                );
              }
              final icon = look.icons[index - 1];
              return _HabitIconOption(
                icon: icon,
                color: look.color,
                label: look.labelOfIcon(icon),
                isSelected: look.isSelected(icon),
                onTap: () {
                  HapticManager.selection();
                  _emojiFocus.unfocus();
                  look.selectIcon(icon);
                },
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          AppSheetFieldLabel(label: look.colorLabel),
          const SizedBox(height: AppSpacing.md),
          HabitPickerStrip(
            cellSize: AppSizes.s44,
            itemCount: look.colors.length,
            initialIndex: look.colorIndex,
            itemBuilder: (context, index) {
              final color = look.colors[index];
              return _HabitColorOption(
                fill: look.icon.fillOf(context, color: color),
                caption: color == null ? look.autoColorLabel : null,
                label: look.labelOfColor(color),
                isSelected: color == look.color,
                onTap: () {
                  HapticManager.selection();
                  look.selectColor(color);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HabitIconOption extends StatelessWidget {
  const _HabitIconOption({
    required this.icon,
    required this.color,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final HabitIconKind icon;
  final HabitColorKind? color;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = icon.accentOf(context, color: color);

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: PressScale(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxs),
          child: AnimatedContainer(
            duration: AppMotion.expand,
            curve: AppMotion.expandCurve,
            alignment: Alignment.center,
            decoration: AppShapes.decoration(
              color: accent.withValues(
                alpha: isSelected ? AppOpacity.accentCardFill : 0,
              ),
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: BorderSide(
                color: accent.withValues(alpha: isSelected ? 1 : 0),
                width: AppSizes.s1,
              ),
            ),
            child: HabitIcon(
              kind: icon,
              size: AppIconSizes.lg,
              color: accent,
              tone: color?.accentOf(context),
              glow: isSelected,
            ),
          ),
        ),
      ),
    );
  }
}

class _HabitColorOption extends StatelessWidget {
  const _HabitColorOption({
    required this.fill,
    required this.caption,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final LinearGradient fill;
  final String? caption;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = fill.colors[fill.colors.length ~/ 2];
    final caption = this.caption;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: AppMotion.expand,
            curve: AppMotion.expandCurve,
            width: AppSizes.s36,
            height: AppSizes.s36,
            padding: const EdgeInsets.all(AppSpacing.xxs),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: accent.withValues(alpha: isSelected ? 1 : 0),
                width: AppSizes.s2,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: caption == null ? accent : colors.backgroundElevated,
              ),
              child: caption == null
                  ? null
                  : Center(
                      child: Text(
                        caption,
                        maxLines: 1,
                        textScaler: TextScaler.noScaling,
                        style: AppTypography.captionSemiBoldMicro.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
