import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/backgrounds/app_background.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/headers/custom_header.dart';
import 'package:floww/core/safety/widgets/safety_lock_card.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class TrainingLockedView extends StatelessWidget {
  const TrainingLockedView({super.key});

  void _exit() {
    HapticManager.light();
    NavigationService.instance.pop();
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = context.sizes.screenHorizontalPadding;

    return Scaffold(
      backgroundColor: context.colors.backgroundPrimary,
      body: AppBackground(
        mode: AppBackgroundMode.active(context),
        isInner: true,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          children: [
            CustomHeader(onBackPressed: _exit),
            SizedBox(height: AppSpacing.lg),
            const SafetyLockCard(),
          ],
        ),
      ),
    );
  }
}
