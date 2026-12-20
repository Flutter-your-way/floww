import 'package:flutter/material.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/widgets/animations/animated_value_text.dart';
import 'package:floww/config/widgets/placeholders/app_spinner.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class CustomButton extends StatefulWidget {
  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.trailingIcon,
    this.leading,
    this.width,
    this.backgroundColor,
    this.foregroundColor,
    this.animateLabel = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final IconData? icon;
  final IconData? trailingIcon;
  final Widget? leading;
  final double? width;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool animateLabel;

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _pressed = false;

  bool get _isEnabled =>
      widget.onPressed != null && !widget.isLoading && !widget.isDisabled;

  void _setPressed(bool value) {
    if (_isEnabled && value != _pressed) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final foregroundColor = widget.foregroundColor ?? context.scheme.onPrimary;
    final double targetOpacity = !_isEnabled
        ? 0.5
        : _pressed
        ? 0.85
        : 1.0;

    final double targetScale = _pressed ? 0.98 : 1.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: _isEnabled ? widget.onPressed : null,
      child: AnimatedOpacity(
        opacity: targetOpacity,
        duration: const Duration(milliseconds: 120),
        child: AnimatedScale(
          scale: targetScale,
          duration: const Duration(milliseconds: 120),
          child: Container(
            height: 55,
            width: widget.width ?? double.infinity,
            decoration: AppShapes.decoration(
              color: widget.backgroundColor,
              gradient: widget.backgroundColor == null
                  ? LinearGradient(
                      colors: [
                        context.gradients.primary.colors[0],
                        context.gradients.primary.colors[0],
                        context.gradients.primary.colors[1],
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.5, 0.9],
                    )
                  : null,
              borderRadius: BorderRadius.circular(27.5),
              side: BorderSide(
                color: context.scheme.onPrimary.withValues(alpha: 0.2),
                width: 1.5,
              ),
            ),
            child: Center(
              child: widget.isLoading
                  ? AppSpinner(
                      size: AppSizes.s24,
                      strokeWidth: 2.5,
                      color: foregroundColor,
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.leading != null) ...[
                          widget.leading!,
                          const SizedBox(width: 8),
                        ] else if (widget.icon != null) ...[
                          AppGlyph(
                            widget.icon,
                            color: foregroundColor,
                            size: AppIconSizes.md,
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (widget.animateLabel)
                          AnimatedValueText(
                            value: widget.text,
                            duration: AppMotion.tabSwitch,
                            alignment: Alignment.center,
                            style: context.textTheme.titleLarge?.copyWith(
                              color: foregroundColor,
                            ),
                          )
                        else
                          Text(
                            widget.text,
                            style: context.textTheme.titleLarge?.copyWith(
                              color: foregroundColor,
                            ),
                          ),
                        if (widget.trailingIcon != null) ...[
                          const SizedBox(width: AppSizes.s12),
                          AppGlyph(
                            widget.trailingIcon,
                            color: foregroundColor,
                            size: AppIconSizes.sm,
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
