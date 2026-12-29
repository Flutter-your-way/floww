import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/habits/widgets/habit_emoji_glyph.dart';

class HabitEmojiOption extends StatefulWidget {
  const HabitEmojiOption({
    super.key,
    required this.emoji,
    required this.accent,
    required this.caption,
    required this.label,
    required this.focusNode,
    required this.onEntered,
  });

  final String? emoji;
  final Color accent;
  final String caption;
  final String label;
  final FocusNode focusNode;
  final bool Function(String input) onEntered;

  @override
  State<HabitEmojiOption> createState() => _HabitEmojiOptionState();
}

class _HabitEmojiOptionState extends State<HabitEmojiOption> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String input) {
    if (input.isEmpty) return;
    _controller.clear();
    if (widget.onEntered(input)) widget.focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final emoji = widget.emoji;

    return MergeSemantics(
      child: Semantics(
        selected: emoji != null,
        label: widget.label,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: ListenableBuilder(
                listenable: widget.focusNode,
                builder: (context, child) => _HabitEmojiCell(
                  accent: widget.accent,
                  isHighlighted: emoji != null || widget.focusNode.hasFocus,
                  child: child!,
                ),
                child: emoji == null
                    ? _HabitEmojiPrompt(caption: widget.caption)
                    : HabitEmojiGlyph(emoji: emoji, size: AppIconSizes.lg),
              ),
            ),
            TextField(
              controller: _controller,
              focusNode: widget.focusNode,
              onChanged: _onChanged,
              expands: true,
              maxLines: null,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              showCursor: false,
              enableInteractiveSelection: false,
              decoration: null,
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitEmojiCell extends StatelessWidget {
  const _HabitEmojiCell({
    required this.accent,
    required this.isHighlighted,
    required this.child,
  });

  final Color accent;
  final bool isHighlighted;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      child: AnimatedContainer(
        duration: AppMotion.expand,
        curve: AppMotion.expandCurve,
        alignment: Alignment.center,
        decoration: AppShapes.decoration(
          color: accent.withValues(
            alpha: isHighlighted ? AppOpacity.accentCardFill : 0,
          ),
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(
            color: accent.withValues(alpha: isHighlighted ? 1 : 0),
            width: AppSizes.s1,
          ),
        ),
        child: child,
      ),
    );
  }
}

class _HabitEmojiPrompt extends StatelessWidget {
  const _HabitEmojiPrompt({required this.caption});

  final String caption;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppGlyph(
          AppIcons.plus,
          size: AppIconSizes.sm,
          color: colors.textPrimary,
          glow: false,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          caption,
          maxLines: 1,
          textScaler: TextScaler.noScaling,
          style: AppTypography.captionSemiBoldMicro.copyWith(
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
