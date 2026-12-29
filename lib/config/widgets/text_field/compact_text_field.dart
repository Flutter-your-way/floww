import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/text_field/smooth_input_border.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class CompactTextField extends StatefulWidget {
  const CompactTextField({
    super.key,
    required this.hintText,
    this.initialText,
    this.icon,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.inputFormatters,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
  });

  final String hintText;
  final String? initialText;
  final IconData? icon;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;
  final TextCapitalization textCapitalization;

  @override
  State<CompactTextField> createState() => _CompactTextFieldState();
}

class _CompactTextFieldState extends State<CompactTextField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = widget.icon;
    final suffix = widget.suffix;

    SmoothInputBorder border(Color color) => SmoothInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: color),
    );

    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      textCapitalization: widget.textCapitalization,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      cursorColor: colors.primary,
      style: context.textTheme.bodyMedium,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: colors.backgroundPrimary,
        hintText: widget.hintText,
        hintStyle: context.textTheme.bodyMedium?.copyWith(
          color: colors.textTertiary,
        ),
        prefixIcon: icon == null
            ? null
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: AppGlyph(
                    icon,
                    color: colors.textSecondary,
                    size: AppIconSizes.sm,
                    glow: false,
                  ),
                ),
              ),
        prefixIconConstraints: const BoxConstraints(),
        suffixIcon: suffix == null
            ? null
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: suffix,
              ),
        suffixIconConstraints: const BoxConstraints(),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
        border: border(colors.borderSubtle),
        enabledBorder: border(colors.borderSubtle),
        focusedBorder: border(colors.borderAccent),
      ),
    );
  }
}
