import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/animations/app_pop_reveal.dart';
import 'package:flutter/material.dart';

class AuthFormMessage extends StatelessWidget {
  const AuthFormMessage({super.key, this.errorMessage, this.infoMessage});

  final String? errorMessage;
  final String? infoMessage;

  @override
  Widget build(BuildContext context) {
    final message = errorMessage ?? infoMessage;
    final color = errorMessage != null
        ? context.colors.destructive
        : context.colors.primary;

    return AppPopReveal(
      trigger: message,
      child: message == null
          ? null
          : Padding(
              padding: EdgeInsets.only(top: AppSpacing.lg),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(color: color),
              ),
            ),
    );
  }
}
