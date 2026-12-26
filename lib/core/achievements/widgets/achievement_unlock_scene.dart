import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/achievements/models/achievement.dart';
import 'package:floww/core/achievements/models/achievement_unlock_layout.dart';
import 'package:floww/core/achievements/widgets/achievement_badge.dart';
import 'package:floww/core/achievements/widgets/achievement_medal_art.dart';

class AchievementUnlockScene {
  AchievementUnlockScene._({
    required this._achievements,
    required this._colors,
    required this._gradients,
    required this._side,
  });

  final List<Achievement> _achievements;
  final AppColorTokens _colors;
  final AppGradientTokens _gradients;
  final double _side;
  final Map<int, AchievementMedalArt> _medals = {};
  final Map<int, Future<void>> _loading = {};

  ui.Image? _page;
  bool _isDisposed = false;

  ui.Image? get page => _page;

  AchievementMedalArt medalAt(int index) => _medals[index]!;

  static Future<AchievementUnlockScene> prepare(
    BuildContext context,
    List<Achievement> achievements, {
    required bool isStill,
  }) async {
    final screen = MediaQuery.sizeOf(context);
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final boundary = isStill ? null : _pageOf(context, screen);
    final scene = AchievementUnlockScene._(
      achievements: achievements,
      colors: context.colors,
      gradients: context.gradients,
      side: AchievementUnlockLayout.of(screen).medal * ratio,
    );

    await scene.load(0);
    if (boundary == null) return scene;
    await WidgetsBinding.instance.endOfFrame;
    scene._page = _capture(boundary, ratio);
    return scene;
  }

  Future<void> load(int index) async {
    if (index >= _achievements.length || _isDisposed) return;
    await (_loading[index] ??= _render(index));
  }

  Future<void> _render(int index) async {
    final achievement = _achievements[index];
    final medal = await AchievementMedalArt.render(
      achievement: achievement,
      metal: AchievementBadge.metalOf(_gradients, achievement.rarity).colors,
      face: _colors.backgroundSecondary,
      shine: _colors.textPrimary,
      shade: _colors.backgroundPrimary,
      side: _side,
    );
    if (_isDisposed) {
      medal.dispose();
      return;
    }
    _medals[index] = medal;
  }

  static RenderRepaintBoundary? _pageOf(BuildContext context, Size screen) {
    RenderRepaintBoundary? page;
    var node = context.findRenderObject();
    while (node != null) {
      if (node is RenderRepaintBoundary && node.size == screen) page = node;
      node = node.parent;
    }
    return page;
  }

  static ui.Image? _capture(RenderRepaintBoundary page, double ratio) {
    if (!page.attached) return null;
    try {
      return page.toImageSync(pixelRatio: ratio);
    } catch (error) {
      debugPrint('page capture unavailable: $error');
      return null;
    }
  }

  void dispose() {
    _isDisposed = true;
    _page?.dispose();
    for (final medal in _medals.values) {
      medal.dispose();
    }
  }
}
