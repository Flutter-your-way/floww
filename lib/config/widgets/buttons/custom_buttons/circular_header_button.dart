import 'package:flutter/material.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/utils/gestures/hold_repeater.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class CircularHeaderButton extends StatefulWidget {
  const CircularHeaderButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.iconColor,
    this.backgroundColor,
    this.borderColor,
    this.size = AppSizes.s40,
    this.iconSize = AppIconSizes.md,
    this.repeatOnHold = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final Color? iconColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final double size;
  final double iconSize;
  final bool repeatOnHold;

  @override
  State<CircularHeaderButton> createState() => _CircularHeaderButtonState();
}

class _CircularHeaderButtonState extends State<CircularHeaderButton> {
  bool _pressed = false;
  late final HoldRepeater _repeater = HoldRepeater(onTick: _repeatStep);

  void _setPressed(bool value) {
    if (widget.onPressed != null && value != _pressed) {
      setState(() => _pressed = value);
    }
  }

  bool _repeatStep() {
    final onPressed = widget.onPressed;
    if (onPressed == null) return false;
    HapticManager.selection();
    onPressed();
    return true;
  }

  void _startHold() {
    _setPressed(true);
    _repeater.start();
  }

  void _endHold() {
    _repeater.stop();
    if (_pressed) setState(() => _pressed = false);
  }

  @override
  void didUpdateWidget(covariant CircularHeaderButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onPressed == null) {
      _repeater.stop();
      _pressed = false;
    }
  }

  @override
  void dispose() {
    _repeater.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double targetOpacity = widget.onPressed == null
        ? 0.5
        : _pressed
        ? 0.85
        : 1.0;

    final double targetScale = _pressed ? 0.98 : 1.0;
    final bool canRepeat = widget.repeatOnHold && widget.onPressed != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onPressed,
      onLongPressStart: canRepeat ? (_) => _startHold() : null,
      onLongPressEnd: canRepeat ? (_) => _endHold() : null,
      onLongPressCancel: canRepeat ? _endHold : null,
      child: AnimatedOpacity(
        opacity: targetOpacity,
        duration: const Duration(milliseconds: 120),
        child: AnimatedScale(
          scale: targetScale,
          duration: const Duration(milliseconds: 120),
          child: Container(
            height: widget.size,
            width: widget.size,
            decoration: BoxDecoration(
              color: widget.backgroundColor ?? context.colors.backgroundSurface,
              shape: BoxShape.circle,
              border: widget.borderColor == null
                  ? null
                  : Border.all(color: widget.borderColor!, width: AppSizes.s1),
            ),
            child: Center(
              child: AppGlyph(
                widget.icon,
                color: widget.iconColor ?? context.colors.textPrimary,
                size: widget.iconSize,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
