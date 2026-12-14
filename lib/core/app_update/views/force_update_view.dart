import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_images.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/backgrounds/app_background.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_button.dart';
import 'package:floww/core/app_update/providers/app_update_provider.dart';

class ForceUpdateView extends StatelessWidget {
  const ForceUpdateView({super.key});

  static const String actionLabel = 'Update now';

  void _update(AppUpdateProvider provider) {
    HapticManager.light();
    provider.openStore();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppUpdateProvider>();
    final config = provider.config;
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      body: AppBackground(
        mode: AppBackgroundMode.active(context),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.sizes.screenHorizontalPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: ClipRSuperellipse(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: Image.asset(
                    AppImages.appIcon,
                    width: AppSizes.s80,
                    height: AppSizes.s80,
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.xl3),
              Text(
                config.title,
                textAlign: TextAlign.center,
                style: context.textTheme.displaySmall,
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                config.message,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMediumRegular.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const Spacer(),
              if (provider.hasStoreUrl)
                CustomButton(
                  text: actionLabel,
                  icon: AppIcons.download,
                  isLoading: provider.isOpening,
                  onPressed: () => _update(provider),
                ),
              SizedBox(height: AppSpacing.xl3),
            ],
          ),
        ),
      ),
    );
  }
}
