import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:flutter/material.dart';

class AuthFieldGlyph extends StatelessWidget {
  const AuthFieldGlyph(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: SizedBox.square(
          dimension: AppIconSizes.md,
          child: AppGlyph(icon, size: AppIconSizes.md, glow: false),
        ),
      ),
    );
  }
}
