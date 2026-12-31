import 'package:flutter/material.dart';

import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/placeholders/app_spinner.dart';

class OnboardingBusyOverlay extends StatelessWidget {
  const OnboardingBusyOverlay({super.key});

  static const String _label = 'Saving';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.scrim,
      child: Center(
        child: Semantics(
          label: _label,
          liveRegion: true,
          child: AppSpinner(color: colors.primary),
        ),
      ),
    );
  }
}
