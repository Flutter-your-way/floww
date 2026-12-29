import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';

class ProgramNameField extends StatefulWidget {
  const ProgramNameField({
    super.key,
    required this.name,
    required this.hint,
    required this.onChanged,
  });

  final String name;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<ProgramNameField> createState() => _ProgramNameFieldState();
}

class _ProgramNameFieldState extends State<ProgramNameField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.name,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    UnderlineInputBorder line(Color color) =>
        UnderlineInputBorder(borderSide: BorderSide(color: color));

    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      textCapitalization: TextCapitalization.words,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      cursorColor: colors.primary,
      style: AppTypography.heading3Bold.copyWith(color: colors.textPrimary),
      decoration: InputDecoration(
        isDense: true,
        filled: false,
        hintText: widget.hint,
        hintStyle: AppTypography.heading3Bold.copyWith(
          color: colors.textSecondary,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
        border: line(colors.borderMedium),
        enabledBorder: line(colors.borderMedium),
        focusedBorder: line(colors.primary),
      ),
    );
  }
}
