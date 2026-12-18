import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/text_field/max_length_notice.dart';

class ProfileEditField extends StatelessWidget {
  const ProfileEditField({
    super.key,
    this.label,
    required this.hint,
    required this.controller,
    this.onChanged,
    this.isNumeric = false,
    this.trailing,
    this.maxLength,
    this.readOnly = false,
  });

  final String? label;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final bool isNumeric;
  final Widget? trailing;
  final int? maxLength;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final trailing = this.trailing;
    final maxLength = this.maxLength;
    final label = this.label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) ...[
          Text(
            label,
            style: AppTypography.bodySmallMediumTight.copyWith(
              color: colors.textSubtle,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Container(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.xl,
            end: trailing == null ? AppSpacing.xl : AppSpacing.sm,
            top: AppSpacing.md,
            bottom: AppSpacing.md,
          ),
          decoration: AppShapes.decoration(
            color: colors.backgroundSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  readOnly: readOnly,
                  style: readOnly
                      ? context.textTheme.bodyLarge?.copyWith(
                          color: colors.textSubtle,
                        )
                      : context.textTheme.bodyLarge,
                  cursorColor: colors.primary,
                  maxLength: maxLength,
                  keyboardType: isNumeric
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : TextInputType.text,
                  inputFormatters: isNumeric
                      ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
                      : null,
                  textCapitalization: isNumeric
                      ? TextCapitalization.none
                      : TextCapitalization.words,
                  decoration: InputDecoration(
                    isDense: true,
                    counterText: '',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                    ),
                    hintText: hint,
                    hintStyle: context.textTheme.bodyLarge?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.lg),
                trailing,
              ],
            ],
          ),
        ),
        if (maxLength != null)
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, child) => MaxLengthNotice(
              length: value.text.length,
              maxLength: maxLength,
            ),
          ),
      ],
    );
  }
}
