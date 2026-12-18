import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';

class ActiveChipFrame extends StatelessWidget {
  const ActiveChipFrame({super.key, required this.child, this.borderColor});

  final Widget child;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: AppSizes.s28,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: AppShapes.decoration(
        color: colors.scrim,
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(
          color: borderColor ?? colors.borderMedium,
          width: AppSizes.s1,
        ),
      ),
      child: child,
    );
  }
}
