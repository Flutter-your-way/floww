import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';
import 'package:floww/core/workout/widgets/program_prompt_wave_card.dart';
import 'package:floww/core/workout/widgets/workout_hero_card.dart';

class ProgramPromptCarousel extends StatefulWidget {
  const ProgramPromptCarousel({
    super.key,
    required this.cards,
    required this.onFocused,
    required this.onOpen,
  });

  final List<WorkoutHeroCardItem> cards;
  final ValueChanged<int> onFocused;
  final ValueChanged<WorkoutHeroCardItem> onOpen;

  @override
  State<ProgramPromptCarousel> createState() => _ProgramPromptCarouselState();
}

class _ProgramPromptCarouselState extends State<ProgramPromptCarousel> {
  static const double _viewportFraction = 0.8;
  static const double _heightRatio = 0.96;

  final PageController _controller = PageController(
    viewportFraction: _viewportFraction,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cards = widget.cards;
    final height = screenWidth * _heightRatio;

    if (cards.length == 1) {
      return SizedBox(
        height: height,
        child: WorkoutHeroCard(
          card: cards.single,
          onTap: () => widget.onOpen(cards.single),
        ),
      );
    }
    return SizedBox(
      height: height,
      child: OverflowBox(
        minWidth: screenWidth,
        maxWidth: screenWidth,
        child: PageView.builder(
          controller: _controller,
          clipBehavior: Clip.none,
          physics: const BouncingScrollPhysics(),
          onPageChanged: widget.onFocused,
          itemCount: cards.length,
          itemBuilder: (context, index) => _CarouselSlide(
            controller: _controller,
            index: index,
            child: cards[index].isWave
                ? ProgramPromptWaveCard(
                    card: cards[index],
                    onTap: () => widget.onOpen(cards[index]),
                  )
                : WorkoutHeroCard(
                    card: cards[index],
                    onTap: () => widget.onOpen(cards[index]),
                  ),
          ),
        ),
      ),
    );
  }
}

class _CarouselSlide extends StatelessWidget {
  const _CarouselSlide({
    required this.controller,
    required this.index,
    required this.child,
  });

  static const double _restScale = 0.94;
  static const double _restOpacity = 0.55;

  final PageController controller;
  final int index;
  final Widget child;

  double get _distance {
    final page = controller.hasClients && controller.position.haveDimensions
        ? controller.page ?? 0
        : controller.initialPage.toDouble();
    return (page - index).abs().clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) => Opacity(
        opacity: 1 - (1 - _restOpacity) * _distance,
        child: Transform.scale(
          scale: 1 - (1 - _restScale) * _distance,
          child: child,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: child,
      ),
    );
  }
}
