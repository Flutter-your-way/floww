import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/utils/frames/frame_settle.dart';
import 'package:flutter/material.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/auth/widgets/splash_logo.dart';
import 'package:provider/provider.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: AppMotion.splashLogoIn,
  );
  late final Future<void> _intro = _playIntro();

  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _playIntro() async {
    await FrameSettle.wait(AppMotion.splashStartLimit);
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
    } else {
      _entrance.forward();
    }
    await Future<void>.delayed(AppMotion.splashHold);
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  void _navigateToNext() async {
    final viewModel = context.read<AuthViewModel>();
    final intro = _intro;
    final userFuture = viewModel.restoreSession();
    final introFuture = viewModel.hasSeenIntro();
    final user = await userFuture;
    final hasSeenIntro = await introFuture;
    await intro;
    if (!mounted) return;

    if (user == null) {
      NavigationService.instance.zoomToRoot(
        hasSeenIntro ? AppRouter.accountSetup : AppRouter.meetWaves,
      );
    } else {
      NavigationService.instance.zoomToRoot(AppRouter.routeAfterAuth(user));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.backgroundSurface,
      body: Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: _entrance.drive(
              CurveTween(curve: AppMotion.splashBackdropIn),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: context.gradients.mainBackground,
              ),
            ),
          ),
          Center(child: SplashLogo(entrance: _entrance)),
        ],
      ),
    );
  }
}
