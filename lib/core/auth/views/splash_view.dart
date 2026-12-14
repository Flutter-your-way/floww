import 'package:floww/config/constants/app_images.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:flutter/material.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:provider/provider.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _logo = AnimationController(
    vsync: this,
    duration: AppMotion.splashLogoIn,
  )..forward();

  late final Animation<double> _logoCurve = CurvedAnimation(
    parent: _logo,
    curve: AppMotion.splashLogoCurve,
  );

  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  @override
  void dispose() {
    _logo.dispose();
    super.dispose();
  }

  void _navigateToNext() async {
    final viewModel = context.read<AuthViewModel>();
    final hold = Future<void>.delayed(AppMotion.splashHold);
    final userFuture = viewModel.restoreSession();
    final introFuture = viewModel.hasSeenIntro();
    final user = await userFuture;
    final hasSeenIntro = await introFuture;
    await hold;
    if (!mounted) return;

    if (user == null) {
      NavigationService.instance.fadeToRoot(
        hasSeenIntro ? AppRouter.accountSetup : AppRouter.meetWaves,
      );
    } else {
      NavigationService.instance.fadeToRoot(AppRouter.routeAfterAuth(user));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.backgroundSurface,
      body: Center(
        child: FadeTransition(
          opacity: _logoCurve,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: AppMotion.splashLogoStartScale,
              end: 1,
            ).animate(_logoCurve),
            child: ClipRSuperellipse(
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: Image.asset(
                AppImages.appIcon,
                width: AppSizes.s120,
                height: AppSizes.s120,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
