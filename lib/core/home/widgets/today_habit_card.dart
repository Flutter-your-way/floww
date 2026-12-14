import 'package:flutter/material.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/home/models/home_view_data.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/home/widgets/home_card_empty_state.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class TodayHabitCard extends StatelessWidget {
  const TodayHabitCard({
    super.key,
    required this.habits,
    this.onCreateFirstHabit,
    this.onTap,
    this.onToggleHabit,
  });

  final List<HabitItem> habits;
  final VoidCallback? onCreateFirstHabit;
  final VoidCallback? onTap;
  final ValueChanged<HabitItem>? onToggleHabit;

  @override
  Widget build(BuildContext context) {
    final completedCount = habits.where((h) => h.completed).length;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeader(
            title: "Today's Habit",
            trailingText: '$completedCount/${habits.length}',
            showChevron: true,
            onTap: onTap,
          ),
          SizedBox(height: AppSpacing.xl),
          if (habits.isEmpty)
            HomeCardEmptyState(
              icon: AppIcons.addHabit,
              message:
                  'No habits set up yet. Create habits to build your daily plan.',
              buttonText: 'CREATE FIRST HABIT',
              buttonIcon: AppIcons.plus,
              onPressed: onCreateFirstHabit,
            )
          else
            for (var i = 0; i < habits.length; i++) ...[
              if (i > 0) SizedBox(height: AppSpacing.lg),
              _HabitRow(
                habit: habits[i],
                onTap: onToggleHabit == null
                    ? onTap
                    : () => onToggleHabit!(habits[i]),
              ),
            ],
        ],
      ),
    );
  }
}

class _HabitRow extends StatefulWidget {
  const _HabitRow({required this.habit, this.onTap});

  final HabitItem habit;
  final VoidCallback? onTap;

  @override
  State<_HabitRow> createState() => _HabitRowState();
}

class _HabitRowState extends State<_HabitRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.habitCheck,
    reverseDuration: AppMotion.habitCheckOut,
    value: widget.habit.completed ? 1 : 0,
  );

  @override
  void didUpdateWidget(covariant _HabitRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.habit.completed == widget.habit.completed) return;
    if (widget.habit.completed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: PressScale(
        onTap: widget.onTap,
        child: Row(
          children: [
            _HabitCheck(completed: widget.habit.completed),
            SizedBox(width: AppSpacing.lg),
            Expanded(
              child: _HabitTitle(
                title: widget.habit.title,
                animation: _controller,
              ),
            ),
            Text(
              widget.habit.valueLabel,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitCheck extends StatelessWidget {
  const _HabitCheck({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.habitCheck,
      reverseDuration: AppMotion.habitCheckOut,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: AppMotion.fadeIn),
        child: ScaleTransition(
          scale: Tween(begin: AppMotion.habitCheckStartScale, end: 1.0).animate(
            CurvedAnimation(
              parent: animation,
              curve: AppMotion.habitCheckPop,
              reverseCurve: Curves.easeIn,
            ),
          ),
          child: child,
        ),
      ),
      layoutBuilder: (current, previous) =>
          Stack(alignment: Alignment.center, children: [...previous, ?current]),
      child: AppGlyph(
        completed ? AppIcons.habits : AppIcons.unchecked,
        key: ValueKey(completed),
        color: completed ? context.colors.primary : context.colors.borderMedium,
        size: AppIconSizes.lg,
      ),
    );
  }
}

class _HabitTitle extends StatelessWidget {
  const _HabitTitle({required this.title, required this.animation});

  final String title;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final strike = CurvedAnimation(
      parent: animation,
      curve: AppMotion.habitStrikeIn,
    );
    final fade = CurvedAnimation(
      parent: animation,
      curve: AppMotion.habitFadeIn,
    );
    final baseStyle = context.textTheme.bodyLarge;
    final startColor = baseStyle?.color ?? context.colors.textPrimary;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final color = Color.lerp(
          startColor,
          context.colors.textSecondary,
          fade.value,
        );
        return Align(
          alignment: Alignment.centerLeft,
          child: Stack(
            children: [
              Text(title, style: baseStyle?.copyWith(color: color)),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: strike.value,
                    child: Container(
                      height: AppSizes.s2,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
