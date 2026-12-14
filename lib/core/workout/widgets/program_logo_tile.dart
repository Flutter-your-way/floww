import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/images/app_photo_tile.dart';
import 'package:floww/core/workout/widgets/wave_logo_tile.dart';
import 'package:floww/config/constants/app_icons.dart';

class ProgramLogoTile extends StatelessWidget {
  const ProgramLogoTile({
    super.key,
    required this.imageUrl,
    this.isHighlighted = false,
    this.isWave = false,
    this.size = AppSizes.s48,
  });

  final double? size;

  final String imageUrl;
  final bool isHighlighted;
  final bool isWave;

  @override
  Widget build(BuildContext context) {
    if (isWave) return WaveLogoTile(size: size ?? AppSizes.s48);
    return AppPhotoTile(
      url: imageUrl,
      fallbackIcon: AppIcons.workouts,
      size: size,
      borderColor: isHighlighted
          ? context.colors.borderAccent
          : context.colors.borderGlow,
    );
  }
}
