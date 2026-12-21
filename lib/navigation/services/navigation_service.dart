import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/core/auth/widgets/splash_zoom_transition.dart';
import 'package:floww/navigation/router_config.dart';
import 'package:flutter/material.dart';

class NavigationService {
  NavigationService._privateConstructor();
  static final NavigationService _instance =
      NavigationService._privateConstructor();
  static NavigationService get instance => _instance;

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  Future<dynamic> push(String routeName, {Object? arguments}) =>
      navigatorKey.currentState!.pushNamed(routeName, arguments: arguments);

  Future<dynamic> pushReplacement(String routeName, {Object? arguments}) =>
      navigatorKey.currentState!.pushReplacementNamed(
        routeName,
        arguments: arguments,
      );

  void pop([Object? result]) => navigatorKey.currentState!.pop(result);

  void popToRoot() =>
      navigatorKey.currentState!.popUntil((route) => route.isFirst);

  Future<dynamic> zoomToRoot(String routeName, {Object? arguments}) {
    final settings = RouteSettings(name: routeName, arguments: arguments);
    final reduced = MediaQuery.disableAnimationsOf(
      navigatorKey.currentContext!,
    );
    final route = AppRouterConfig.generateRoute(settings);
    if (route is! MaterialPageRoute) {
      return navigatorKey.currentState!.pushAndRemoveUntil(
        route,
        (route) => false,
      );
    }
    return navigatorKey.currentState!.pushAndRemoveUntil(
      PageRouteBuilder<dynamic>(
        settings: settings,
        transitionDuration: reduced
            ? AppMotion.splashReducedFade
            : Duration.zero,
        pageBuilder: (context, _, _) => reduced
            ? route.builder(context)
            : SplashZoomTransition(child: route.builder(context)),
        transitionsBuilder: (_, animation, _, child) => reduced
            ? FadeTransition(opacity: animation, child: child)
            : child,
      ),
      (route) => false,
    );
  }

  Future<dynamic> pushAndRemoveUntil(String routeName, {Object? arguments}) =>
      navigatorKey.currentState!.pushNamedAndRemoveUntil(
        routeName,
        (route) => false,
        arguments: arguments,
      );
}
