import 'dart:async';

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';

class PaywallCloseButton extends StatefulWidget {
  const PaywallCloseButton({
    super.key,
    required this.semanticLabel,
    required this.onPressed,
  });

  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  State<PaywallCloseButton> createState() => _PaywallCloseButtonState();
}

class _PaywallCloseButtonState extends State<PaywallCloseButton> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AppMotion.paywallCloseDelay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: AnimatedOpacity(
        duration: AppMotion.fast,
        opacity: _visible ? 1 : 0,
        child: IgnorePointer(
          ignoring: !_visible,
          child: CircularHeaderButton(
            icon: AppIcons.close,
            size: AppSizes.s40,
            iconSize: AppIconSizes.sm,
            backgroundColor: colors.backgroundSurface,
            borderColor: colors.borderSubtle,
            onPressed: widget.onPressed,
          ),
        ),
      ),
    );
  }
}
