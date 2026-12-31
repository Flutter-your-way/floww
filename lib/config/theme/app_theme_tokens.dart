import 'dart:math' as math;

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_mode_intensity.dart';
import 'package:flutter/material.dart';

extension FlowwThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);

  ColorScheme get scheme => theme.colorScheme;

  TextTheme get textTheme => theme.textTheme;

  AppColorTokens get colors => theme.extension<AppColorTokens>()!;

  AppGradientTokens get gradients => theme.extension<AppGradientTokens>()!;

  AppModeIntensity get intensity => theme.extension<AppModeIntensity>()!;

  AppLayoutSizes get sizes => const AppLayoutSizes();
}

class _AppPalette {
  const _AppPalette._();

  static const backgroundPrimary = Color(0xFF0A0A0A);
  static const backgroundSecondary = Color(0xFF181818);
  static const backgroundSurface = Color(0xFF1F1F1F);
  static const backgroundElevated = Color(0xFF2D2D2D);

  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0x80FFFFFF);
  static const glassStroke = Color(0xC5FFFFFF);
  static const textTertiary = Color(0x33FFFFFF);
  static const textFaint = Color(0x59FFFFFF);
  static const textMuted = Color(0xFF999999);
  static const textQuiet = Color(0xFF919191);
  static const textDim = Color(0xFF767676);
  static const textSubtle = Color(0x99FFFFFF);
  static const surfaceTranslucent = Color(0x331D1E1D);

  static const borderSubtle = Color(0x1AFFFFFF);
  static const borderMedium = Color(0x33FFFFFF);

  static const destructive = Color(0xFFDC2626);
  static const destructiveBorder = Color(0xFFEF4444);
  static const destructiveOutline = Color(0x66EF4444);
  static const destructiveTint = Color(0x1FDC2626);
  static const success = Color(0xFF4ADE80);
  static const warning = Color(0xFFFACC15);
  static const brandLight = Color(0xFFFFFFFF);
  static const onBrandLight = Color(0xFF0A0A0A);

  static const scrim = Color(0x990A0A0A);
  static const onboardingBackdrop = Color(0xFF000000);
  static const proteinAccent = Color(0xFFF43F5E);
  static const carbsAccent = Color(0xFF2E90FA);
  static const fatAccent = Color(0xFFEF6820);
  static const fiberAccent = Color(0xFF4ADE80);
  static const accentOrangeMuted = Color(0x80F97316);
  static const accentOrangeDeep = Color(0xFFEA580C);
  static const accentOrangeLight = Color(0xFFFB923C);
  static const amberBorder = Color(0x3DF59E0B);
  static const amberSurface = Color(0x10F59E0B);
  static const accentViolet = Color(0xFF8B5CF6);
  static const hydrationAccent = Color(0xFF38BDF8);
  static const anatomyGlass = Color(0xFFB7C4D8);
  static const anatomyRim = Color(0xFFF2F6FF);
  static const recoveryReady = Color(0xFFBAFF1F);
  static const recoveryReadyHighlight = Color(0xFFC3FF3D);
}

class _MacroGradients {
  const _MacroGradients._();

  static const _trackEnd = Color(0xFF0F0E0B);

  static const protein = LinearGradient(
    colors: [Color(0xFFF43F5E), Color(0xFFEC4899), _trackEnd],
    stops: [0.0, 0.3371, 0.6742],
  );

  static const carbs = LinearGradient(
    colors: [Color(0xFF2E90FA), Color(0xFF0EA5E9), _trackEnd],
    stops: [0.0, 0.2735, 0.547],
  );

  static const fats = LinearGradient(
    colors: [Color(0xFFEF6820), Color(0xFFFAC515), _trackEnd],
    stops: [0.0, 0.3746, 0.7491],
  );
}

class _FillGradients {
  const _FillGradients._();

  static const protein = LinearGradient(
    colors: [Color(0xFFF43F5E), Color(0xFFEC4899), Color(0xFFFBCFE8)],
  );

  static const carbs = LinearGradient(
    colors: [Color(0xFF2E90FA), Color(0xFF0EA5E9), Color(0xFFBAE6FD)],
  );

  static const fats = LinearGradient(
    colors: [Color(0xFFEF6820), Color(0xFFFAC515), Color(0xFFFEF08A)],
  );

  static const calories = LinearGradient(
    colors: [Color(0xFFEA580C), Color(0xFFF97316), Color(0xFFFED7AA)],
  );

  static const fiber = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF4ADE80), Color(0xFFDCFCE7)],
  );

  static const hydration = LinearGradient(
    colors: [Color(0xFF0284C7), Color(0xFF38BDF8), Color(0xFFE0F2FE)],
  );

  static const violet = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF8B5CF6), Color(0xFFEDE9FE)],
  );

  static const sugar = LinearGradient(
    colors: [Color(0xFFD97706), Color(0xFFF59E0B), Color(0xFFFDE68A)],
  );

  static const teal = LinearGradient(
    colors: [Color(0xFF0D9488), Color(0xFF2DD4BF), Color(0xFFCCFBF1)],
  );

  static const blue = LinearGradient(
    colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6), Color(0xFFDBEAFE)],
  );

  static const magenta = LinearGradient(
    colors: [Color(0xFFA21CAF), Color(0xFFD946EF), Color(0xFFFAE8FF)],
  );

  static const destructive = LinearGradient(
    colors: [Color(0xFFB91C1C), Color(0xFFEF4444), Color(0xFFFECACA)],
  );
}

class _BadgeGradients {
  const _BadgeGradients._();

  static const _begin = Alignment.topLeft;
  static const _end = Alignment.bottomRight;
  static const _stops = [0.0, 0.5, 1.0];

  static const bronze = LinearGradient(
    colors: [Color(0xFFF2B98A), Color(0xFFC07842), Color(0xFF7A3F1D)],
    stops: _stops,
    begin: _begin,
    end: _end,
  );

  static const silver = LinearGradient(
    colors: [Color(0xFFF8FAFC), Color(0xFFB9C2CC), Color(0xFF5E6873)],
    stops: _stops,
    begin: _begin,
    end: _end,
  );

  static const gold = LinearGradient(
    colors: [Color(0xFFFFF0A8), Color(0xFFF5B82E), Color(0xFFA16207)],
    stops: _stops,
    begin: _begin,
    end: _end,
  );

  static const softGold = LinearGradient(
    colors: [Color(0xFFFFE8A3), Color(0xFFF2C14E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const dayFire = LinearGradient(
    colors: [Color(0xFFFF9C82), Color(0xFFFF5A2E), Color(0xFFB23F20)],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const dayFireMiddle = LinearGradient(
    colors: [Color(0x4DFFFFFF), Color(0x00FFFFFF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const dayFireCore = LinearGradient(
    colors: [Color(0xF0FFFFFF), Color(0xF0FFFFFF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const ember = LinearGradient(
    colors: [Color(0xFFFFD27A), Color(0xFFF97316), Color(0xFFB91C1C)],
    stops: _stops,
    begin: _begin,
    end: _end,
  );

  static const prism = LinearGradient(
    colors: [Color(0xFFF0E4FF), Color(0xFFA78BFA), Color(0xFF5B21B6)],
    stops: _stops,
    begin: _begin,
    end: _end,
  );

  static const locked = LinearGradient(
    colors: [
      _AppPalette.backgroundElevated,
      _AppPalette.backgroundSurface,
      _AppPalette.backgroundSecondary,
    ],
    stops: _stops,
    begin: _begin,
    end: _end,
  );
}

class _BackgroundGradients {
  const _BackgroundGradients._();

  static const _center = Alignment(-0.7, -0.5);
  static const _radius = 1.2;
  static const _stops = [0.0, 0.4, 1.0];

  static const flow = RadialGradient(
    center: _center,
    radius: _radius,
    colors: [
      Color(0xFF3F5E14),
      Color(0xFF1D280D),
      _AppPalette.backgroundPrimary,
    ],
    stops: _stops,
  );

  static const steady = RadialGradient(
    center: _center,
    radius: _radius,
    colors: [
      Color(0xFF6A3A14),
      Color(0xFF2E1B0C),
      _AppPalette.backgroundPrimary,
    ],
    stops: _stops,
  );

  static const restore = RadialGradient(
    center: _center,
    radius: _radius,
    colors: [
      Color(0xFF1F5A70),
      Color(0xFF112A33),
      _AppPalette.backgroundPrimary,
    ],
    stops: _stops,
  );
}

class _OverlayGradients {
  const _OverlayGradients._();

  static const cameraScrim = LinearGradient(
    colors: [Color(0x800A0A0A), _AppPalette.backgroundPrimary],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const mediaScrim = LinearGradient(
    colors: [
      Color(0x000A0A0A),
      Color(0x000A0A0A),
      Color(0xB30A0A0A),
      _AppPalette.backgroundPrimary,
    ],
    stops: [0.0, 0.55, 0.85, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const photoScrim = LinearGradient(
    colors: [
      Color(0x4D0A0A0A),
      Color(0x330A0A0A),
      Color(0xD90A0A0A),
      Color(0xF50A0A0A),
    ],
    stops: [0.0, 0.35, 0.75, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const cardPhotoScrim = LinearGradient(
    colors: [
      Color(0x260A0A0A),
      Color(0x000A0A0A),
      Color(0x590A0A0A),
      Color(0xCC0A0A0A),
      Color(0xEB0A0A0A),
    ],
    stops: [0.0, 0.22, 0.48, 0.76, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const photoSideScrim = LinearGradient(
    colors: [
      Color(0xFF0A0A0A),
      Color(0x8C0A0A0A),
      Color(0x1F0A0A0A),
      Color(0x000A0A0A),
    ],
    stops: [0.0, 0.2, 0.48, 1.0],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const timerScrim = LinearGradient(
    colors: [
      Color(0x000A0A0A),
      Color(0x000A0A0A),
      Color(0xCC0A0A0A),
      Color(0xF20A0A0A),
    ],
    stops: [0.0, 0.4, 0.7, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const cardSheen = RadialGradient(
    colors: [Color(0xFF1D1D1D), Color(0x001D1D1D)],
    center: Alignment.topRight,
    radius: 1.6,
  );

  static const glassFill = LinearGradient(
    colors: [Color(0x26FFFFFF), Color(0x0DFFFFFF), Color(0x1AFFFFFF)],
    stops: [0.0, 0.55, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const glassRim = LinearGradient(
    colors: [Color(0x8CFFFFFF), Color(0x14FFFFFF), Color(0x59FFFFFF)],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const glassIndicator = LinearGradient(
    colors: [Color(0x3DFFFFFF), Color(0x14FFFFFF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const glassLens = LinearGradient(
    colors: [Color(0x4DFFFFFF), Color(0x0FFFFFFF), Color(0x33FFFFFF)],
    stops: [0.0, 0.55, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const waveShimmer = LinearGradient(
    colors: [_AppPalette.textDim, _AppPalette.textPrimary, _AppPalette.textDim],
    stops: [0.3, 0.5, 0.7],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const premiumSheen = LinearGradient(
    colors: [Color(0x00FFFFFF), Color(0x40FFFFFF), Color(0x00FFFFFF)],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const actionScrim = LinearGradient(
    colors: [
      Color(0x000A0A0A),
      Color(0xCC0A0A0A),
      _AppPalette.backgroundPrimary,
    ],
    stops: [0.0, 0.55, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const topFade = LinearGradient(
    colors: [_AppPalette.backgroundPrimary, Color(0x000A0A0A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const bottomFade = LinearGradient(
    colors: [
      Color(0x000A0A0A),
      _AppPalette.backgroundPrimary,
      _AppPalette.backgroundPrimary,
    ],
    stops: [0.0, 0.45, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const photoFade = LinearGradient(
    colors: [
      Color(0x000A0A0A),
      Color(0x800A0A0A),
      _AppPalette.backgroundPrimary,
    ],
    stops: [0.0, 0.5, 0.88],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const footerScrim = LinearGradient(
    colors: [Color(0x000A0A0A), Color(0x470A0A0A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  const AppColorTokens({
    required this.primary,
    required this.primaryDeep,
    required this.primaryAlt,
    required this.tint,
    required this.tintStrong,
    required this.borderGlow,
    required this.borderAccent,
    required this.bgTinted,
    required this.bgWarm,
    required this.accentOrange,
    required this.surfaceBright,
    required this.onSurfaceBright,
    this.backgroundPrimary = _AppPalette.backgroundPrimary,
    this.backgroundSecondary = _AppPalette.backgroundSecondary,
    this.backgroundSurface = _AppPalette.backgroundSurface,
    this.backgroundElevated = _AppPalette.backgroundElevated,
    this.textPrimary = _AppPalette.textPrimary,
    this.textSecondary = _AppPalette.textSecondary,
    this.textTertiary = _AppPalette.textTertiary,
    this.textFaint = _AppPalette.textFaint,
    this.textMuted = _AppPalette.textMuted,
    this.textQuiet = _AppPalette.textQuiet,
    this.textDim = _AppPalette.textDim,
    this.textSubtle = _AppPalette.textSubtle,
    this.surfaceTranslucent = _AppPalette.surfaceTranslucent,
    this.borderSubtle = _AppPalette.borderSubtle,
    this.borderMedium = _AppPalette.borderMedium,
    this.destructive = _AppPalette.destructive,
    this.destructiveBorder = _AppPalette.destructiveBorder,
    this.destructiveOutline = _AppPalette.destructiveOutline,
    this.destructiveTint = _AppPalette.destructiveTint,
    this.success = _AppPalette.success,
    this.warning = _AppPalette.warning,
    this.brandLight = _AppPalette.brandLight,
    this.onBrandLight = _AppPalette.onBrandLight,
    this.glassSurface = _AppPalette.textSecondary,
    this.glassStroke = _AppPalette.glassStroke,
    this.scrim = _AppPalette.scrim,
    this.onboardingBackdrop = _AppPalette.onboardingBackdrop,
    this.proteinAccent = _AppPalette.proteinAccent,
    this.carbsAccent = _AppPalette.carbsAccent,
    this.fatAccent = _AppPalette.fatAccent,
    this.fiberAccent = _AppPalette.fiberAccent,
    this.accentOrangeMuted = _AppPalette.accentOrangeMuted,
    this.accentOrangeDeep = _AppPalette.accentOrangeDeep,
    this.accentOrangeLight = _AppPalette.accentOrangeLight,
    this.amberBorder = _AppPalette.amberBorder,
    this.amberSurface = _AppPalette.amberSurface,
    this.accentViolet = _AppPalette.accentViolet,
    this.hydrationAccent = _AppPalette.hydrationAccent,
    this.anatomyGlass = _AppPalette.anatomyGlass,
    this.anatomyRim = _AppPalette.anatomyRim,
    this.recoveryReady = _AppPalette.recoveryReady,
    this.recoveryReadyHighlight = _AppPalette.recoveryReadyHighlight,
  });

  final Color primary;
  final Color primaryDeep;
  final Color primaryAlt;
  final Color tint;
  final Color tintStrong;
  final Color borderGlow;
  final Color borderAccent;
  final Color bgTinted;
  final Color bgWarm;
  final Color accentOrange;
  final Color surfaceBright;
  final Color onSurfaceBright;

  final Color backgroundPrimary;
  final Color backgroundSecondary;
  final Color backgroundSurface;
  final Color backgroundElevated;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textFaint;
  final Color textMuted;
  final Color textQuiet;
  final Color textDim;
  final Color textSubtle;
  final Color surfaceTranslucent;
  final Color borderSubtle;
  final Color borderMedium;
  final Color destructive;
  final Color destructiveBorder;
  final Color destructiveOutline;
  final Color destructiveTint;
  final Color success;
  final Color warning;
  final Color brandLight;
  final Color onBrandLight;
  final Color glassSurface;
  final Color glassStroke;
  final Color scrim;
  final Color onboardingBackdrop;
  final Color proteinAccent;
  final Color carbsAccent;
  final Color fatAccent;
  final Color fiberAccent;
  final Color accentOrangeMuted;
  final Color accentOrangeDeep;
  final Color accentOrangeLight;
  final Color amberBorder;
  final Color amberSurface;
  final Color accentViolet;
  final Color hydrationAccent;
  final Color anatomyGlass;
  final Color anatomyRim;
  final Color recoveryReady;
  final Color recoveryReadyHighlight;

  static const double _bodyMarkerLift = 0.55;

  Color get bodyMarker => Color.lerp(primary, textPrimary, _bodyMarkerLift)!;

  static const flow = AppColorTokens(
    primary: Color(0xFFC3FF3D),
    primaryDeep: Color(0xFF84CC16),
    primaryAlt: Color(0xFFBAFF1F),
    tint: Color(0x14C3FF3D),
    tintStrong: Color(0x14C3FF3D),
    borderGlow: Color(0x3DC3FF3D),
    borderAccent: Color(0x80C3FF3D),
    bgTinted: Color(0xFF1F2218),
    bgWarm: Color(0xFF23221A),
    accentOrange: Color(0xFFF97316),
    surfaceBright: Color(0xFFE0EBE2),
    onSurfaceBright: Color(0xFF659100),
  );

  static const steady = AppColorTokens(
    primary: Color(0xFFF97316),
    primaryDeep: Color(0xFFD55900),
    primaryAlt: Color(0xFFF59E0B),
    tint: Color(0x14F97316),
    tintStrong: Color(0x14F97316),
    borderGlow: Color(0x3DF59E0B),
    borderAccent: Color(0x80F97316),
    bgTinted: Color(0xFF221C18),
    bgWarm: Color(0xFF23221A),
    accentOrange: Color(0xFFF97316),
    surfaceBright: Color(0xFFEBE4E0),
    onSurfaceBright: Color(0xFF8C3F00),
  );

  static const restore = AppColorTokens(
    primary: Color(0xFF22D3EE),
    primaryDeep: Color(0xFF00C4D5),
    primaryAlt: Color(0xFF22D3EE),
    tint: Color(0x1422D3EE),
    tintStrong: Color(0x2622D3EE),
    borderGlow: Color(0x5C22D3EE),
    borderAccent: Color(0x8022D3EE),
    bgTinted: Color(0xFF182122),
    bgWarm: Color(0xFF182122),
    accentOrange: Color(0xFFF97316),
    surfaceBright: Color(0xFFE0EAEB),
    onSurfaceBright: Color(0xFF00697A),
  );

  @override
  AppColorTokens copyWith({
    Color? primary,
    Color? primaryDeep,
    Color? primaryAlt,
    Color? tint,
    Color? tintStrong,
    Color? borderGlow,
    Color? borderAccent,
    Color? bgTinted,
    Color? bgWarm,
    Color? accentOrange,
    Color? surfaceBright,
    Color? onSurfaceBright,
    Color? backgroundPrimary,
    Color? backgroundSecondary,
    Color? backgroundSurface,
    Color? backgroundElevated,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textFaint,
    Color? textMuted,
    Color? textQuiet,
    Color? textDim,
    Color? textSubtle,
    Color? surfaceTranslucent,
    Color? borderSubtle,
    Color? borderMedium,
    Color? destructive,
    Color? destructiveBorder,
    Color? destructiveOutline,
    Color? destructiveTint,
    Color? success,
    Color? warning,
    Color? brandLight,
    Color? onBrandLight,
    Color? glassSurface,
    Color? glassStroke,
    Color? scrim,
    Color? onboardingBackdrop,
    Color? proteinAccent,
    Color? carbsAccent,
    Color? fatAccent,
    Color? fiberAccent,
    Color? accentOrangeMuted,
    Color? accentOrangeDeep,
    Color? accentOrangeLight,
    Color? amberBorder,
    Color? amberSurface,
    Color? accentViolet,
    Color? hydrationAccent,
    Color? anatomyGlass,
    Color? anatomyRim,
    Color? recoveryReady,
    Color? recoveryReadyHighlight,
  }) {
    return AppColorTokens(
      primary: primary ?? this.primary,
      primaryDeep: primaryDeep ?? this.primaryDeep,
      primaryAlt: primaryAlt ?? this.primaryAlt,
      tint: tint ?? this.tint,
      tintStrong: tintStrong ?? this.tintStrong,
      borderGlow: borderGlow ?? this.borderGlow,
      borderAccent: borderAccent ?? this.borderAccent,
      bgTinted: bgTinted ?? this.bgTinted,
      bgWarm: bgWarm ?? this.bgWarm,
      accentOrange: accentOrange ?? this.accentOrange,
      surfaceBright: surfaceBright ?? this.surfaceBright,
      onSurfaceBright: onSurfaceBright ?? this.onSurfaceBright,
      backgroundPrimary: backgroundPrimary ?? this.backgroundPrimary,
      backgroundSecondary: backgroundSecondary ?? this.backgroundSecondary,
      backgroundSurface: backgroundSurface ?? this.backgroundSurface,
      backgroundElevated: backgroundElevated ?? this.backgroundElevated,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textFaint: textFaint ?? this.textFaint,
      textMuted: textMuted ?? this.textMuted,
      textQuiet: textQuiet ?? this.textQuiet,
      textDim: textDim ?? this.textDim,
      textSubtle: textSubtle ?? this.textSubtle,
      surfaceTranslucent: surfaceTranslucent ?? this.surfaceTranslucent,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderMedium: borderMedium ?? this.borderMedium,
      destructive: destructive ?? this.destructive,
      destructiveBorder: destructiveBorder ?? this.destructiveBorder,
      destructiveOutline: destructiveOutline ?? this.destructiveOutline,
      destructiveTint: destructiveTint ?? this.destructiveTint,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      brandLight: brandLight ?? this.brandLight,
      onBrandLight: onBrandLight ?? this.onBrandLight,
      glassSurface: glassSurface ?? this.glassSurface,
      glassStroke: glassStroke ?? this.glassStroke,
      scrim: scrim ?? this.scrim,
      onboardingBackdrop: onboardingBackdrop ?? this.onboardingBackdrop,
      proteinAccent: proteinAccent ?? this.proteinAccent,
      carbsAccent: carbsAccent ?? this.carbsAccent,
      fatAccent: fatAccent ?? this.fatAccent,
      fiberAccent: fiberAccent ?? this.fiberAccent,
      accentOrangeMuted: accentOrangeMuted ?? this.accentOrangeMuted,
      accentOrangeDeep: accentOrangeDeep ?? this.accentOrangeDeep,
      accentOrangeLight: accentOrangeLight ?? this.accentOrangeLight,
      amberBorder: amberBorder ?? this.amberBorder,
      amberSurface: amberSurface ?? this.amberSurface,
      accentViolet: accentViolet ?? this.accentViolet,
      hydrationAccent: hydrationAccent ?? this.hydrationAccent,
      anatomyGlass: anatomyGlass ?? this.anatomyGlass,
      anatomyRim: anatomyRim ?? this.anatomyRim,
      recoveryReady: recoveryReady ?? this.recoveryReady,
      recoveryReadyHighlight:
          recoveryReadyHighlight ?? this.recoveryReadyHighlight,
    );
  }

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    return AppColorTokens(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDeep: Color.lerp(primaryDeep, other.primaryDeep, t)!,
      primaryAlt: Color.lerp(primaryAlt, other.primaryAlt, t)!,
      tint: Color.lerp(tint, other.tint, t)!,
      tintStrong: Color.lerp(tintStrong, other.tintStrong, t)!,
      borderGlow: Color.lerp(borderGlow, other.borderGlow, t)!,
      borderAccent: Color.lerp(borderAccent, other.borderAccent, t)!,
      bgTinted: Color.lerp(bgTinted, other.bgTinted, t)!,
      bgWarm: Color.lerp(bgWarm, other.bgWarm, t)!,
      accentOrange: Color.lerp(accentOrange, other.accentOrange, t)!,
      surfaceBright: Color.lerp(surfaceBright, other.surfaceBright, t)!,
      onSurfaceBright: Color.lerp(onSurfaceBright, other.onSurfaceBright, t)!,
      backgroundPrimary: Color.lerp(
        backgroundPrimary,
        other.backgroundPrimary,
        t,
      )!,
      backgroundSecondary: Color.lerp(
        backgroundSecondary,
        other.backgroundSecondary,
        t,
      )!,
      backgroundSurface: Color.lerp(
        backgroundSurface,
        other.backgroundSurface,
        t,
      )!,
      backgroundElevated: Color.lerp(
        backgroundElevated,
        other.backgroundElevated,
        t,
      )!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      textFaint: Color.lerp(textFaint, other.textFaint, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textQuiet: Color.lerp(textQuiet, other.textQuiet, t)!,
      textDim: Color.lerp(textDim, other.textDim, t)!,
      textSubtle: Color.lerp(textSubtle, other.textSubtle, t)!,
      surfaceTranslucent: Color.lerp(
        surfaceTranslucent,
        other.surfaceTranslucent,
        t,
      )!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderMedium: Color.lerp(borderMedium, other.borderMedium, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      destructiveBorder: Color.lerp(
        destructiveBorder,
        other.destructiveBorder,
        t,
      )!,
      destructiveOutline: Color.lerp(
        destructiveOutline,
        other.destructiveOutline,
        t,
      )!,
      destructiveTint: Color.lerp(destructiveTint, other.destructiveTint, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      brandLight: Color.lerp(brandLight, other.brandLight, t)!,
      onBrandLight: Color.lerp(onBrandLight, other.onBrandLight, t)!,
      glassSurface: Color.lerp(glassSurface, other.glassSurface, t)!,
      glassStroke: Color.lerp(glassStroke, other.glassStroke, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      onboardingBackdrop: Color.lerp(
        onboardingBackdrop,
        other.onboardingBackdrop,
        t,
      )!,
      proteinAccent: Color.lerp(proteinAccent, other.proteinAccent, t)!,
      carbsAccent: Color.lerp(carbsAccent, other.carbsAccent, t)!,
      fatAccent: Color.lerp(fatAccent, other.fatAccent, t)!,
      fiberAccent: Color.lerp(fiberAccent, other.fiberAccent, t)!,
      accentOrangeMuted: Color.lerp(
        accentOrangeMuted,
        other.accentOrangeMuted,
        t,
      )!,
      accentOrangeDeep: Color.lerp(
        accentOrangeDeep,
        other.accentOrangeDeep,
        t,
      )!,
      accentOrangeLight: Color.lerp(
        accentOrangeLight,
        other.accentOrangeLight,
        t,
      )!,
      amberBorder: Color.lerp(amberBorder, other.amberBorder, t)!,
      amberSurface: Color.lerp(amberSurface, other.amberSurface, t)!,
      accentViolet: Color.lerp(accentViolet, other.accentViolet, t)!,
      hydrationAccent: Color.lerp(hydrationAccent, other.hydrationAccent, t)!,
      anatomyGlass: Color.lerp(anatomyGlass, other.anatomyGlass, t)!,
      anatomyRim: Color.lerp(anatomyRim, other.anatomyRim, t)!,
      recoveryReady: Color.lerp(recoveryReady, other.recoveryReady, t)!,
      recoveryReadyHighlight: Color.lerp(
        recoveryReadyHighlight,
        other.recoveryReadyHighlight,
        t,
      )!,
    );
  }
}

@immutable
class EllipseFit extends GradientTransform {
  const EllipseFit();

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final center = bounds.center;
    return Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..scaleByDouble(
        bounds.width / bounds.shortestSide,
        bounds.height / bounds.shortestSide,
        1,
        1,
      )
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
  }
}

class AppGradientTokens extends ThemeExtension<AppGradientTokens> {
  const AppGradientTokens({
    required this.primaryButton,
    required this.primary,
    required this.bright,
    required this.ramp,
    required this.full,
    required this.barFill,
    required this.darkGlow,
    required this.reversed,
    required this.amber,
    required this.effortScale,
    required this.subtle,
    required this.orange,
    required this.glowRadial,
    required this.mainBackground,
    required this.innerBackground,
    required this.glowCard,
    required this.chartArea,
    required this.shareSheen,
    required this.orbLight,
    this.macroProtein = _MacroGradients.protein,
    this.macroCarbs = _MacroGradients.carbs,
    this.macroFats = _MacroGradients.fats,
    this.cameraScrim = _OverlayGradients.cameraScrim,
    this.mediaScrim = _OverlayGradients.mediaScrim,
    this.photoScrim = _OverlayGradients.photoScrim,
    this.cardPhotoScrim = _OverlayGradients.cardPhotoScrim,
    this.photoSideScrim = _OverlayGradients.photoSideScrim,
    this.timerScrim = _OverlayGradients.timerScrim,
    this.cardSheen = _OverlayGradients.cardSheen,
    this.actionScrim = _OverlayGradients.actionScrim,
    this.topFade = _OverlayGradients.topFade,
    this.bottomFade = _OverlayGradients.bottomFade,
    this.photoFade = _OverlayGradients.photoFade,
    this.footerScrim = _OverlayGradients.footerScrim,
    this.glassFill = _OverlayGradients.glassFill,
    this.glassRim = _OverlayGradients.glassRim,
    this.glassIndicator = _OverlayGradients.glassIndicator,
    this.glassLens = _OverlayGradients.glassLens,
    this.waveShimmer = _OverlayGradients.waveShimmer,
    this.premiumSheen = _OverlayGradients.premiumSheen,
    this.badgeBronze = _BadgeGradients.bronze,
    this.badgeSilver = _BadgeGradients.silver,
    this.badgeGold = _BadgeGradients.gold,
    this.badgeSoftGold = _BadgeGradients.softGold,
    this.badgeEmber = _BadgeGradients.ember,
    this.badgePrism = _BadgeGradients.prism,
    this.badgeLocked = _BadgeGradients.locked,
    this.dayFire = _BadgeGradients.dayFire,
    this.dayFireMiddle = _BadgeGradients.dayFireMiddle,
    this.dayFireCore = _BadgeGradients.dayFireCore,
  });

  final Gradient primaryButton;
  final Gradient primary;
  final Gradient bright;
  final Gradient ramp;
  final Gradient full;
  final Gradient barFill;
  final Gradient darkGlow;
  final Gradient reversed;
  final Gradient amber;
  final LinearGradient effortScale;
  final Gradient subtle;
  final Gradient orange;
  final Gradient glowRadial;
  final Gradient mainBackground;
  final Gradient innerBackground;
  final Gradient glowCard;
  final Gradient chartArea;
  final Gradient shareSheen;
  final Gradient orbLight;
  final Gradient macroProtein;
  final Gradient macroCarbs;
  final Gradient macroFats;
  final Gradient cameraScrim;
  final Gradient mediaScrim;
  final Gradient photoScrim;
  final Gradient cardPhotoScrim;
  final Gradient photoSideScrim;
  final Gradient timerScrim;
  final Gradient cardSheen;
  final Gradient actionScrim;
  final Gradient topFade;
  final Gradient bottomFade;
  final Gradient photoFade;
  final Gradient footerScrim;
  final Gradient glassFill;
  final Gradient glassRim;
  final Gradient glassIndicator;
  final Gradient glassLens;
  final Gradient waveShimmer;
  final Gradient premiumSheen;
  final Gradient badgeBronze;
  final Gradient badgeSilver;
  final Gradient badgeGold;
  final Gradient badgeSoftGold;
  final Gradient badgeEmber;
  final Gradient badgePrism;
  final Gradient badgeLocked;
  final Gradient dayFire;
  final Gradient dayFireMiddle;
  final Gradient dayFireCore;

  List<Color> get progressColors => barFill.colors.reversed.toList();

  LinearGradient get progressFill => LinearGradient(colors: progressColors);

  LinearGradient get progressSettledFill => LinearGradient(
    colors: progressColors.sublist(0, progressColors.length - 1),
  );

  LinearGradient get proteinFill => _FillGradients.protein;
  LinearGradient get carbsFill => _FillGradients.carbs;
  LinearGradient get fatsFill => _FillGradients.fats;
  LinearGradient get caloriesFill => _FillGradients.calories;
  LinearGradient get fiberFill => _FillGradients.fiber;
  LinearGradient get hydrationFill => _FillGradients.hydration;
  LinearGradient get violetFill => _FillGradients.violet;
  LinearGradient get sugarFill => _FillGradients.sugar;
  LinearGradient get destructiveFill => _FillGradients.destructive;
  LinearGradient get limeFill => flowScoreFill;
  LinearGradient get tealFill => _FillGradients.teal;
  LinearGradient get blueFill => _FillGradients.blue;
  LinearGradient get magentaFill => _FillGradients.magenta;

  Gradient progressSweep(double progress, {double tipHold = 0}) =>
      sweepOf(progressFill, progress, tipHold: tipHold);

  static const double _fullBlendStart = 0.9;

  Gradient sweepOf(LinearGradient fill, double progress, {double tipHold = 0}) {
    final colors = fill.colors;
    final end = progress.clamp(0.0, 1.0);
    final middle = colors[colors.length ~/ 2];
    final partial = SweepGradient(
      colors: [colors.first, middle, colors.last, colors.last, colors.first],
      stops: [0.0, end / 2, end, math.min(end + tipHold, 1.0), 1.0],
      transform: const GradientRotation(-math.pi / 2),
    );
    if (end <= _fullBlendStart) return partial;
    final full = SweepGradient(
      colors: [colors.first, middle, colors.last, middle, colors.first],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      transform: const GradientRotation(-math.pi / 2),
    );
    final blend = (end - _fullBlendStart) / (1 - _fullBlendStart);
    return SweepGradient.lerp(partial, full, blend)!;
  }

  static const defaultBackground = LinearGradient(
    colors: [Color(0xFF14110B), _AppPalette.backgroundPrimary],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const analysisBackground = LinearGradient(
    colors: [
      Color(0xFF14110B),
      Color(0xFF14110B),
      Color(0xFF2B3614),
      Color(0xFF55711F),
    ],
    stops: [0.0, 0.42, 0.72, 1.0],
    begin: Alignment.topCenter,
    end: Alignment(0.35, 1.0),
  );

  static const blueprintBackground = LinearGradient(
    colors: [
      Color(0xFF4A6418),
      Color(0xFF263015),
      Color(0xFF171915),
      Color(0xFF1C1D1A),
      Color(0xFF252B19),
      Color(0xFF3E4D1F),
      Color(0xFF1E2216),
    ],
    stops: [0.0, 0.12, 0.26, 0.4, 0.58, 0.8, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const flowScoreFill = LinearGradient(
    colors: [Color(0xFF84CC16), Color(0xFFC3FF3D), Color(0xFFF4FCE3)],
    stops: [0.0, 0.5, 1.0],
  );

  static const List<double> _softFadeCurve = [
    0.0,
    0.04,
    0.14,
    0.3,
    0.5,
    0.7,
    0.86,
    0.96,
    1.0,
  ];

  static LinearGradient softScrollFade({
    required double topLength,
    required double bottomLength,
    required double topStrength,
    required double bottomStrength,
  }) {
    final steps = _softFadeCurve.length - 1;
    final colors = <Color>[];
    final stops = <double>[];
    for (var i = 0; i <= steps; i++) {
      final alpha = 1 - topStrength * (1 - _softFadeCurve[i]);
      colors.add(Colors.white.withValues(alpha: alpha));
      stops.add(topLength * i / steps);
    }
    for (var i = steps; i >= 0; i--) {
      final alpha = 1 - bottomStrength * (1 - _softFadeCurve[i]);
      colors.add(Colors.white.withValues(alpha: alpha));
      stops.add(1 - bottomLength * i / steps);
    }
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colors,
      stops: stops,
    );
  }

  static const double topFadeExtent = 0.08;
  static const Color _maskSoft = Color(0x26FFFFFF);
  static const Color _maskMid = Color(0x8CFFFFFF);
  static const double bottomFadeExtent = 0.06;

  static LinearGradient edgeFadeMask({
    double topEdge = 0,
    double bottomEdge = 1,
    bool fadeBottom = false,
    double topExtent = topFadeExtent,
    double bottomExtent = bottomFadeExtent,
  }) {
    final topSolid = math.min(topEdge + topExtent, bottomEdge);
    final bottomSolid = fadeBottom
        ? math.max(bottomEdge - bottomExtent, topSolid)
        : bottomEdge;

    final topSpan = topSolid - topEdge;

    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.transparent,
        _maskSoft,
        _maskMid,
        Colors.white,
        Colors.white,
        fadeBottom ? Colors.transparent : Colors.white,
      ],
      stops: [
        topEdge,
        topEdge + topSpan * 0.35,
        topEdge + topSpan * 0.65,
        topSolid,
        bottomSolid,
        bottomEdge,
      ],
    );
  }

  static const double closeUpFadeExtent = 0.16;
  static const double closeUpSideFadeExtent = 0.14;

  static const bodyPin = LinearGradient(
    colors: [Color(0x33FFFFFF), Color(0x14FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0, 0.55],
  );

  static RadialGradient softHalo(
    Color color,
    double opacity, {
    GradientTransform? fit,
  }) => RadialGradient(
    transform: fit,
    colors: [
      color.withValues(alpha: opacity),
      color.withValues(alpha: opacity * 0.42),
      color.withValues(alpha: 0),
    ],
    stops: const [0, 0.5, 1],
  );

  static LinearGradient closeUpFadeMask(
    double extent, {
    bool horizontal = false,
  }) {
    final edge = extent.clamp(0.0, 0.5);
    return LinearGradient(
      begin: horizontal ? Alignment.centerLeft : Alignment.topCenter,
      end: horizontal ? Alignment.centerRight : Alignment.bottomCenter,
      colors: const [
        Colors.transparent,
        _maskSoft,
        _maskMid,
        Colors.white,
        Colors.white,
        _maskMid,
        _maskSoft,
        Colors.transparent,
      ],
      stops: [
        0,
        edge * 0.35,
        edge * 0.65,
        edge,
        1 - edge,
        1 - edge * 0.65,
        1 - edge * 0.35,
        1,
      ],
    );
  }

  static const flow = AppGradientTokens(
    primaryButton: LinearGradient(
      colors: [Color(0xFFC3FF3D), Color(0xFFC3FF3D), Color(0xFF87B26B)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.5, 1.0],
    ),
    primary: LinearGradient(colors: [Color(0xFFC3FF3D), Color(0xFF87B26B)]),
    bright: LinearGradient(colors: [Color(0xFFC3FF3D), Color(0xFFA9F500)]),
    ramp: LinearGradient(colors: [Color(0xFF84CC16), Color(0xFFC3FF3D)]),
    full: LinearGradient(
      colors: [Color(0xFF84B814), Color(0xFFC3FF3D), Color(0xFFFFFFFF)],
    ),
    barFill: LinearGradient(
      colors: [Color(0xFFFFFFFF), Color(0xFFC3FF3D), Color(0xFF84B814)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.5, 1.0],
    ),
    darkGlow: LinearGradient(
      colors: [Color(0xFF1C2218), Color(0xFF93D500)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    reversed: LinearGradient(colors: [Color(0xFF87B26B), Color(0xFFC3FF3D)]),
    amber: LinearGradient(colors: [Color(0xFFF97316), Color(0xFFF59E0B)]),
    effortScale: LinearGradient(
      colors: [
        _AppPalette.success,
        _AppPalette.warning,
        _AppPalette.destructiveBorder,
      ],
    ),
    subtle: LinearGradient(colors: [Color(0xFFC3FF3D), Color(0xFFC3FF3D)]),
    orange: LinearGradient(colors: [Color(0xFFD55900), Color(0xFFF97316)]),
    glowRadial: RadialGradient(
      colors: [Color(0x17C3FF3D), Color(0xFF000000)],
      stops: [0, 0.7],
    ),
    mainBackground: _BackgroundGradients.flow,
    innerBackground: _BackgroundGradients.flow,
    glowCard: LinearGradient(
      colors: [_AppPalette.backgroundSurface, Color(0xFF55722A)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.3, 1.0],
    ),
    orbLight: RadialGradient(
      colors: [Color(0x33C3FF3D), Color(0x00C3FF3D)],
      center: Alignment.topCenter,
      radius: 1.1,
    ),
    chartArea: LinearGradient(
      colors: [Color(0x59C3FF3D), Color(0x00C3FF3D)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    shareSheen: LinearGradient(
      colors: [
        Color(0xFF1C2609),
        Color(0xFF47690C),
        Color(0xFFA9D63F),
        Color(0xFF3E5A11),
        Color(0xFF16200D),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      stops: [0.0, 0.32, 0.5, 0.68, 1.0],
    ),
  );

  static const steady = AppGradientTokens(
    primaryButton: LinearGradient(
      colors: [Color(0xFFF97316), Color(0xFFF97316), Color(0xFFD55900)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.5, 1.0],
    ),
    primary: LinearGradient(colors: [Color(0xFFF97316), Color(0xFFD55900)]),
    bright: LinearGradient(colors: [Color(0xFFF97316), Color(0xFFF97316)]),
    ramp: LinearGradient(colors: [Color(0xFFF97316), Color(0xFFF97316)]),
    full: LinearGradient(colors: [Color(0xFFF97316), Color(0xFFF97316)]),
    barFill: LinearGradient(
      colors: [Color(0xFFFFFFFF), Color(0xFFF97316), Color(0xFFD55900)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.5, 1.0],
    ),
    darkGlow: LinearGradient(
      colors: [Color(0xFF221C18), Color(0xFFD55900)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    reversed: LinearGradient(colors: [Color(0xFFD55900), Color(0xFFF97316)]),
    amber: LinearGradient(colors: [Color(0xFFF97316), Color(0xFFF59E0B)]),
    effortScale: LinearGradient(
      colors: [
        _AppPalette.success,
        _AppPalette.warning,
        _AppPalette.destructiveBorder,
      ],
    ),
    subtle: LinearGradient(colors: [Color(0xFFF97316), Color(0xFFF97316)]),
    orange: LinearGradient(colors: [Color(0xFFD55900), Color(0xFFF97316)]),
    glowRadial: RadialGradient(
      colors: [Color(0x17F97316), Color(0xFF000000)],
      stops: [0, 0.7],
    ),
    mainBackground: _BackgroundGradients.steady,
    innerBackground: _BackgroundGradients.steady,
    glowCard: LinearGradient(
      colors: [_AppPalette.backgroundSurface, Color(0xFF7A4418)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.3, 1.0],
    ),
    orbLight: RadialGradient(
      colors: [Color(0x33F97316), Color(0x00F97316)],
      center: Alignment.topCenter,
      radius: 1.1,
    ),
    chartArea: LinearGradient(
      colors: [Color(0x59F97316), Color(0x00F97316)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    shareSheen: LinearGradient(
      colors: [
        Color(0xFF261807),
        Color(0xFF6B3A0A),
        Color(0xFFF0A24A),
        Color(0xFF5B330C),
        Color(0xFF201405),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      stops: [0.0, 0.32, 0.5, 0.68, 1.0],
    ),
  );

  static const restore = AppGradientTokens(
    primaryButton: LinearGradient(
      colors: [Color(0xFF22D3EE), Color(0xFF22D3EE), Color(0xFF00C4D5)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.5, 1.0],
    ),
    primary: LinearGradient(colors: [Color(0xFF22D3EE), Color(0xFF00C4D5)]),
    bright: LinearGradient(colors: [Color(0xFF22D3EE), Color(0xFF22D3EE)]),
    ramp: LinearGradient(colors: [Color(0xFF00C4D5), Color(0xFF22D3EE)]),
    full: LinearGradient(
      colors: [Color(0xFF00C4D5), Color(0xFF22D3EE), Color(0xFFFFFFFF)],
    ),
    barFill: LinearGradient(
      colors: [Color(0xFFFFFFFF), Color(0xFF22D3EE), Color(0xFF00C4D5)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.5, 1.0],
    ),
    darkGlow: LinearGradient(
      colors: [Color(0xFF101617), Color(0xFF105A5E)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    reversed: LinearGradient(colors: [Color(0xFF00C4D5), Color(0xFF22D3EE)]),
    amber: LinearGradient(colors: [Color(0xFFF97316), Color(0xFFF59E0B)]),
    effortScale: LinearGradient(
      colors: [
        _AppPalette.success,
        _AppPalette.warning,
        _AppPalette.destructiveBorder,
      ],
    ),
    subtle: LinearGradient(colors: [Color(0xFF22D3EE), Color(0xFF22D3EE)]),
    orange: LinearGradient(colors: [Color(0xFFD55900), Color(0xFFF97316)]),
    glowRadial: RadialGradient(
      colors: [Color(0x1722D3EE), Color(0xFF000000)],
      stops: [0, 0.7],
    ),
    mainBackground: _BackgroundGradients.restore,
    innerBackground: _BackgroundGradients.restore,
    glowCard: LinearGradient(
      colors: [Color(0xFF1B2426), Color(0xFF2E96A8)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.3, 1.0],
    ),
    orbLight: RadialGradient(
      colors: [Color(0x3322D3EE), Color(0x0022D3EE)],
      center: Alignment.topCenter,
      radius: 1.1,
    ),
    chartArea: LinearGradient(
      colors: [Color(0x5922D3EE), Color(0x0022D3EE)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
    shareSheen: LinearGradient(
      colors: [
        Color(0xFF071E24),
        Color(0xFF0A5C6B),
        Color(0xFF4FD3E6),
        Color(0xFF0B4D5A),
        Color(0xFF06181D),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      stops: [0.0, 0.32, 0.5, 0.68, 1.0],
    ),
  );

  @override
  AppGradientTokens copyWith({
    Gradient? primaryButton,
    Gradient? primary,
    Gradient? bright,
    Gradient? ramp,
    Gradient? full,
    Gradient? barFill,
    Gradient? darkGlow,
    Gradient? reversed,
    Gradient? amber,
    LinearGradient? effortScale,
    Gradient? subtle,
    Gradient? orange,
    Gradient? glowRadial,
    Gradient? mainBackground,
    Gradient? innerBackground,
    Gradient? glowCard,
    Gradient? chartArea,
    Gradient? orbLight,
    Gradient? shareSheen,
    Gradient? macroProtein,
    Gradient? macroCarbs,
    Gradient? macroFats,
    Gradient? cameraScrim,
    Gradient? mediaScrim,
    Gradient? photoScrim,
    Gradient? cardPhotoScrim,
    Gradient? photoSideScrim,
    Gradient? timerScrim,
    Gradient? cardSheen,
    Gradient? actionScrim,
    Gradient? topFade,
    Gradient? bottomFade,
    Gradient? photoFade,
    Gradient? footerScrim,
    Gradient? glassFill,
    Gradient? glassRim,
    Gradient? glassIndicator,
    Gradient? glassLens,
    Gradient? waveShimmer,
    Gradient? premiumSheen,
    Gradient? badgeBronze,
    Gradient? badgeSilver,
    Gradient? badgeGold,
    Gradient? badgeSoftGold,
    Gradient? badgeEmber,
    Gradient? badgePrism,
    Gradient? badgeLocked,
    Gradient? dayFire,
    Gradient? dayFireMiddle,
    Gradient? dayFireCore,
  }) {
    return AppGradientTokens(
      primaryButton: primaryButton ?? this.primaryButton,
      primary: primary ?? this.primary,
      bright: bright ?? this.bright,
      ramp: ramp ?? this.ramp,
      full: full ?? this.full,
      barFill: barFill ?? this.barFill,
      darkGlow: darkGlow ?? this.darkGlow,
      reversed: reversed ?? this.reversed,
      amber: amber ?? this.amber,
      effortScale: effortScale ?? this.effortScale,
      subtle: subtle ?? this.subtle,
      orange: orange ?? this.orange,
      glowRadial: glowRadial ?? this.glowRadial,
      mainBackground: mainBackground ?? this.mainBackground,
      innerBackground: innerBackground ?? this.innerBackground,
      glowCard: glowCard ?? this.glowCard,
      chartArea: chartArea ?? this.chartArea,
      orbLight: orbLight ?? this.orbLight,
      shareSheen: shareSheen ?? this.shareSheen,
      macroProtein: macroProtein ?? this.macroProtein,
      macroCarbs: macroCarbs ?? this.macroCarbs,
      macroFats: macroFats ?? this.macroFats,
      cameraScrim: cameraScrim ?? this.cameraScrim,
      mediaScrim: mediaScrim ?? this.mediaScrim,
      photoScrim: photoScrim ?? this.photoScrim,
      cardPhotoScrim: cardPhotoScrim ?? this.cardPhotoScrim,
      photoSideScrim: photoSideScrim ?? this.photoSideScrim,
      timerScrim: timerScrim ?? this.timerScrim,
      cardSheen: cardSheen ?? this.cardSheen,
      actionScrim: actionScrim ?? this.actionScrim,
      topFade: topFade ?? this.topFade,
      bottomFade: bottomFade ?? this.bottomFade,
      photoFade: photoFade ?? this.photoFade,
      footerScrim: footerScrim ?? this.footerScrim,
      glassFill: glassFill ?? this.glassFill,
      glassRim: glassRim ?? this.glassRim,
      glassIndicator: glassIndicator ?? this.glassIndicator,
      glassLens: glassLens ?? this.glassLens,
      waveShimmer: waveShimmer ?? this.waveShimmer,
      premiumSheen: premiumSheen ?? this.premiumSheen,
      badgeBronze: badgeBronze ?? this.badgeBronze,
      badgeSilver: badgeSilver ?? this.badgeSilver,
      badgeGold: badgeGold ?? this.badgeGold,
      badgeSoftGold: badgeSoftGold ?? this.badgeSoftGold,
      badgeEmber: badgeEmber ?? this.badgeEmber,
      badgePrism: badgePrism ?? this.badgePrism,
      badgeLocked: badgeLocked ?? this.badgeLocked,
      dayFire: dayFire ?? this.dayFire,
      dayFireMiddle: dayFireMiddle ?? this.dayFireMiddle,
      dayFireCore: dayFireCore ?? this.dayFireCore,
    );
  }

  @override
  AppGradientTokens lerp(ThemeExtension<AppGradientTokens>? other, double t) {
    if (other is! AppGradientTokens) return this;
    return AppGradientTokens(
      primaryButton: Gradient.lerp(primaryButton, other.primaryButton, t)!,
      primary: Gradient.lerp(primary, other.primary, t)!,
      bright: Gradient.lerp(bright, other.bright, t)!,
      ramp: Gradient.lerp(ramp, other.ramp, t)!,
      full: Gradient.lerp(full, other.full, t)!,
      barFill: Gradient.lerp(barFill, other.barFill, t)!,
      darkGlow: Gradient.lerp(darkGlow, other.darkGlow, t)!,
      reversed: Gradient.lerp(reversed, other.reversed, t)!,
      amber: Gradient.lerp(amber, other.amber, t)!,
      effortScale: LinearGradient.lerp(effortScale, other.effortScale, t)!,
      subtle: Gradient.lerp(subtle, other.subtle, t)!,
      orange: Gradient.lerp(orange, other.orange, t)!,
      glowRadial: Gradient.lerp(glowRadial, other.glowRadial, t)!,
      mainBackground: Gradient.lerp(mainBackground, other.mainBackground, t)!,
      innerBackground: Gradient.lerp(
        innerBackground,
        other.innerBackground,
        t,
      )!,
      glowCard: Gradient.lerp(glowCard, other.glowCard, t)!,
      chartArea: Gradient.lerp(chartArea, other.chartArea, t)!,
      orbLight: Gradient.lerp(orbLight, other.orbLight, t)!,
      shareSheen: Gradient.lerp(shareSheen, other.shareSheen, t)!,
      macroProtein: Gradient.lerp(macroProtein, other.macroProtein, t)!,
      macroCarbs: Gradient.lerp(macroCarbs, other.macroCarbs, t)!,
      macroFats: Gradient.lerp(macroFats, other.macroFats, t)!,
      cameraScrim: Gradient.lerp(cameraScrim, other.cameraScrim, t)!,
      mediaScrim: Gradient.lerp(mediaScrim, other.mediaScrim, t)!,
      photoScrim: Gradient.lerp(photoScrim, other.photoScrim, t)!,
      cardPhotoScrim: Gradient.lerp(cardPhotoScrim, other.cardPhotoScrim, t)!,
      photoSideScrim: Gradient.lerp(photoSideScrim, other.photoSideScrim, t)!,
      timerScrim: Gradient.lerp(timerScrim, other.timerScrim, t)!,
      cardSheen: Gradient.lerp(cardSheen, other.cardSheen, t)!,
      actionScrim: Gradient.lerp(actionScrim, other.actionScrim, t)!,
      topFade: Gradient.lerp(topFade, other.topFade, t)!,
      bottomFade: Gradient.lerp(bottomFade, other.bottomFade, t)!,
      photoFade: Gradient.lerp(photoFade, other.photoFade, t)!,
      footerScrim: Gradient.lerp(footerScrim, other.footerScrim, t)!,
      glassFill: Gradient.lerp(glassFill, other.glassFill, t)!,
      glassRim: Gradient.lerp(glassRim, other.glassRim, t)!,
      glassIndicator: Gradient.lerp(glassIndicator, other.glassIndicator, t)!,
      glassLens: Gradient.lerp(glassLens, other.glassLens, t)!,
      waveShimmer: Gradient.lerp(waveShimmer, other.waveShimmer, t)!,
      premiumSheen: Gradient.lerp(premiumSheen, other.premiumSheen, t)!,
      badgeBronze: Gradient.lerp(badgeBronze, other.badgeBronze, t)!,
      badgeSilver: Gradient.lerp(badgeSilver, other.badgeSilver, t)!,
      badgeGold: Gradient.lerp(badgeGold, other.badgeGold, t)!,
      badgeSoftGold: Gradient.lerp(badgeSoftGold, other.badgeSoftGold, t)!,
      badgeEmber: Gradient.lerp(badgeEmber, other.badgeEmber, t)!,
      badgePrism: Gradient.lerp(badgePrism, other.badgePrism, t)!,
      badgeLocked: Gradient.lerp(badgeLocked, other.badgeLocked, t)!,
      dayFire: Gradient.lerp(dayFire, other.dayFire, t)!,
      dayFireMiddle: Gradient.lerp(dayFireMiddle, other.dayFireMiddle, t)!,
      dayFireCore: Gradient.lerp(dayFireCore, other.dayFireCore, t)!,
    );
  }
}
