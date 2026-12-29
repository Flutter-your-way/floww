import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';

class ProgramEditorSection extends StatelessWidget {
  const ProgramEditorSection({
    super.key,
    required this.title,
    this.trailing,
    this.child,
  });

  final String title;
  final Widget? trailing;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.xl4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.bodyLargeSemiBold.copyWith(
                    color: context.colors.textPrimary,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          if (child case final body?) ...[
            SizedBox(height: AppSpacing.lg),
            body,
          ],
        ],
      ),
    );
  }
}
