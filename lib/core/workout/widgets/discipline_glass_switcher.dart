import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/tabs/app_glass_segmented_control.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/navigation/widgets/liquid_glass_tab_bar.dart';

class DisciplineGlassSwitcher extends StatelessWidget {
  const DisciplineGlassSwitcher({
    super.key,
    required this.disciplines,
    required this.selected,
    required this.onSelected,
  });

  final List<WorkoutDiscipline> disciplines;
  final WorkoutDiscipline selected;
  final ValueChanged<WorkoutDiscipline> onSelected;

  static LiquidGlassStyle _styleOf(BuildContext context) {
    final colors = context.colors;
    final ink = colors.textPrimary;
    return LiquidGlassStyle(
      barColor: ink.withValues(alpha: AppGlass.tabVeilOpacity),
      barPressedColor: ink.withValues(alpha: AppGlass.tabVeilPressedOpacity),
      borderColor: ink.withValues(alpha: AppGlass.tabBorderOpacity),
      borderPressedColor: ink.withValues(
        alpha: AppGlass.tabBorderPressedOpacity,
      ),
      pillColor: ink.withValues(alpha: AppGlass.tabPillOpacity),
      glassTint: ink.withValues(alpha: AppGlass.tabGlassTintOpacity),
      selectedColor: colors.primary,
      unselectedColor: colors.textSecondary,
      rimColor: ink,
      rimStrength: AppGlass.tabRimStrength,
      iridescence: AppGlass.tabIridescence,
      iconSize: AppGlass.segmentIconSize,
      labelStyle: AppTypography.labelMediumSemiBold,
      iconLabelGap: AppGlass.segmentIconLabelGap,
      inset: AppGlass.tabInset,
      pillExtraWidth: AppGlass.segmentPillExtraWidth,
      pressedZoom: AppGlass.tabPressedZoom,
      refraction: AppGlass.tabRefraction,
      refractionBlur: AppGlass.tabRefractionBlur,
      dispersion: AppGlass.tabDispersion,
      lensGrowHeight: AppGlass.tabLensGrowHeight,
      lensExtraWidth: AppGlass.segmentLensExtraWidth,
      barSwell: AppGlass.tabBarSwell,
      frost: AppGlass.tabFrost,
      saturation: AppGlass.tabSaturation,
      barRefraction: AppGlass.tabBarRefraction,
      dragGrowWidth: AppGlass.tabDragGrowWidth,
      dragGrowHeight: AppGlass.tabDragGrowHeight,
      lensOverhang: AppGlass.tabLensOverhang,
      horizontal: true,
      tintIcons: false,
    );
  }

  void _select(int index) {
    final discipline = disciplines[index];
    if (discipline == selected) return;
    HapticManager.selection();
    onSelected(discipline);
  }

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return AppGlassSegmentedControl<WorkoutDiscipline>(
        items: disciplines,
        selected: selected,
        labelOf: (discipline) => discipline.label,
        iconOf: (discipline) => discipline.icon,
        height: AppGlass.segmentBarHeight,
        onSelected: onSelected,
      );
    }
    return LiquidGlassTabBar(
      height: AppGlass.segmentBarHeight,
      currentIndex: disciplines.indexOf(selected),
      onChanged: _select,
      style: _styleOf(context),
      items: [
        for (final discipline in disciplines)
          LiquidGlassTabItem(
            iconAsset: AppIcons.assetOf(discipline.icon) ?? '',
            label: discipline.label,
          ),
      ],
    );
  }
}
