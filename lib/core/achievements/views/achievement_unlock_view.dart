import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/core/achievements/models/achievement.dart';
import 'package:floww/core/achievements/view_models/achievement_unlock_view_model.dart';
import 'package:floww/core/achievements/views/achievement_unlock_route.dart';
import 'package:floww/core/achievements/widgets/achievement_unlock_scene.dart';
import 'package:floww/core/achievements/widgets/achievement_unlock_stage.dart';

class AchievementUnlockView extends StatelessWidget {
  const AchievementUnlockView({
    super.key,
    required this.scene,
    required this.onCovered,
  });

  final AchievementUnlockScene scene;
  final VoidCallback onCovered;

  static bool _isPreparing = false;

  static Future<void> show(
    BuildContext context, {
    required List<Achievement> achievements,
  }) async {
    if (achievements.isEmpty || _isPreparing) return;
    final isStill = MediaQuery.disableAnimationsOf(context);
    final AchievementUnlockScene scene;
    _isPreparing = true;
    try {
      scene = await AchievementUnlockScene.prepare(
        context,
        achievements,
        isStill: isStill,
      );
    } finally {
      _isPreparing = false;
    }
    if (!context.mounted) {
      scene.dispose();
      return;
    }

    await Navigator.of(context, rootNavigator: true).push(
      AchievementUnlockRoute(
        fadesIn: isStill,
        isCovered: isStill || scene.page != null,
        onDisposed: scene.dispose,
        builder: (context, onCovered) => ChangeNotifierProvider(
          create: (_) => AchievementUnlockViewModel(achievements),
          child: AchievementUnlockView(scene: scene, onCovered: onCovered),
        ),
      ),
    );
  }

  Future<void> _continue(
    BuildContext context,
    AchievementUnlockViewModel viewModel,
  ) async {
    if (viewModel.isLast) {
      Navigator.of(context).pop();
      return;
    }
    await scene.load(viewModel.index + 1);
    if (context.mounted) viewModel.advance();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AchievementUnlockViewModel>();

    return AchievementUnlockStage(
      key: ValueKey(viewModel.index),
      viewModel: viewModel,
      art: scene.medalAt(viewModel.index),
      page: scene.page,
      onCovered: onCovered,
      onRevealed: () => scene.load(viewModel.index + 1),
      onFinished: () => _continue(context, viewModel),
    );
  }
}
