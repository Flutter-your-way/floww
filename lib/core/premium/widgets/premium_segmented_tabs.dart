import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class PremiumSegmentedTabs<T> extends StatefulWidget {
  const PremiumSegmentedTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.badgeOf,
    this.tagOf,
  });

  final List<T> items;
  final T selected;
  final String Function(T item) labelOf;
  final String? Function(T item)? badgeOf;
  final String? Function(T item)? tagOf;
  final ValueChanged<T> onSelected;

  @override
  State<PremiumSegmentedTabs<T>> createState() =>
      _PremiumSegmentedTabsState<T>();
}

class _PremiumSegmentedTabsState<T> extends State<PremiumSegmentedTabs<T>>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _flash;
  late Animation<double> _alignmentX;
  T? _flashItem;

  double _alignmentFor(T item) {
    final count = widget.items.length;
    final index = widget.items.indexOf(item);
    if (count < 2 || index < 0) return 0;

    return -1 + 2 * index / (count - 1);
  }

  String? _tagOf(T item) {
    final tagOf = widget.tagOf;
    return tagOf == null ? null : tagOf(item);
  }

  void _playFlash(T item) {
    if (_tagOf(item) == null) {
      _flash.value = 0;
      _flashItem = null;
      return;
    }
    _flashItem = item;
    _flash.forward(from: 0);
  }

  void _onFlashStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    setState(() => _flashItem = null);
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.paywallSwitch,
    );
    _flash = AnimationController(
      vsync: this,
      duration: AppMotion.segmentTagFlash,
    )..addStatusListener(_onFlashStatus);
    final target = _alignmentFor(widget.selected);
    _alignmentX = AlwaysStoppedAnimation<double>(target);
    _playFlash(widget.selected);
  }

  @override
  void didUpdateWidget(covariant PremiumSegmentedTabs<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected) return;

    final begin = _alignmentX.value;
    final end = _alignmentFor(widget.selected);
    _alignmentX = Tween<double>(begin: begin, end: end).animate(
      CurvedAnimation(parent: _controller, curve: AppMotion.paywallSwitchCurve),
    );
    _controller.forward(from: 0);
    _playFlash(widget.selected);
  }

  @override
  void dispose() {
    _controller.dispose();
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final badgeOf = widget.badgeOf;
    final count = widget.items.length;
    final hasIndicator = count > 0 && widget.items.contains(widget.selected);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: AppShapes.decoration(
        color: context.colors.backgroundPrimary,
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(
          color: context.colors.borderSubtle,
          width: AppSizes.s1,
        ),
      ),
      child: Stack(
        children: [
          if (hasIndicator)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Align(
                    alignment: Alignment(_alignmentX.value, 0),
                    child: FractionallySizedBox(
                      widthFactor: 1 / count,
                      heightFactor: 1,
                      child: child,
                    ),
                  );
                },
                child: const _SegmentIndicator(),
              ),
            ),
          Row(
            children: [
              for (final item in widget.items)
                Expanded(
                  child: PressScale(
                    onTap: () => widget.onSelected(item),
                    child: _SegmentLabel(
                      label: widget.labelOf(item),
                      badge: badgeOf == null ? null : badgeOf(item),
                      tag: item == _flashItem ? _tagOf(item) : null,
                      flash: _flash,
                      isSelected: item == widget.selected,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentIndicator extends StatelessWidget {
  const _SegmentIndicator();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: AppShapes.decoration(
        gradient: context.gradients.primaryButton,
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(color: colors.surfaceTranslucent, width: AppSizes.s1),
        shadows: [
          BoxShadow(
            color: colors.primary.withValues(alpha: AppOpacity.buttonGlow),
            offset: const Offset(0, AppSizes.s4),
            blurRadius: AppSizes.s12,
            spreadRadius: -AppSizes.s4,
          ),
        ],
      ),
    );
  }
}

class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel({
    required this.label,
    required this.isSelected,
    required this.flash,
    this.badge,
    this.tag,
  });

  final String label;
  final String? badge;
  final String? tag;
  final bool isSelected;
  final Animation<double> flash;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tag = this.tag;
    final foreground = isSelected
        ? colors.backgroundPrimary
        : colors.textSecondary;
    final primary = _SegmentText(
      label: label,
      badge: badge,
      foreground: foreground,
    );

    return AnimatedDefaultTextStyle(
      duration: AppMotion.segmentLabel,
      curve: AppMotion.segmentCurve,
      style: AppTypography.labelLargeSemiBold.copyWith(color: foreground),
      child: ClipRect(
        child: Container(
          height: AppSizes.s52,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: tag == null
              ? primary
              : _SegmentRoll(
                  flash: flash,
                  primary: primary,
                  tag: _SegmentTagText(label: tag, foreground: foreground),
                ),
        ),
      ),
    );
  }
}

class _SegmentRoll extends StatelessWidget {
  const _SegmentRoll({
    required this.flash,
    required this.primary,
    required this.tag,
  });

  final Animation<double> flash;
  final Widget primary;
  final Widget tag;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: flash,
      builder: (context, child) {
        final rollIn = AppMotion.segmentTagIn.transform(flash.value);
        final rollOut = AppMotion.segmentTagOut.transform(flash.value);
        final leaving = rollOut > 0;
        final tagShown = leaving ? 1 - rollOut : rollIn;
        final primaryOffset = leaving
            ? (1 - rollOut) * AppMotion.segmentTagRise
            : -rollIn * AppMotion.segmentTagRise;
        final tagOffset = leaving
            ? -rollOut * AppMotion.segmentTagRise
            : (1 - rollIn) * AppMotion.segmentTagRise;
        final tagScale =
            AppMotion.segmentTagScale +
            (1 - AppMotion.segmentTagScale) * tagShown;

        return Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: (1 - tagShown).clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, primaryOffset),
                child: primary,
              ),
            ),
            Opacity(
              opacity: tagShown.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, tagOffset),
                child: Transform.scale(scale: tagScale, child: tag),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SegmentTagText extends StatelessWidget {
  const _SegmentTagText({required this.label, required this.foreground});

  final String label;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppGlyph(
          AppIcons.premium,
          size: AppIconSizes.sm,
          color: foreground,
          glow: false,
        ),
        SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

class _SegmentText extends StatelessWidget {
  const _SegmentText({
    required this.label,
    required this.foreground,
    this.badge,
  });

  final String label;
  final String? badge;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final badge = this.badge;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        if (badge != null) ...[
          SizedBox(width: AppSpacing.sm),
          AnimatedDefaultTextStyle(
            duration: AppMotion.segmentLabel,
            curve: AppMotion.segmentCurve,
            style: AppTypography.labelSmallMedium.copyWith(color: foreground),
            child: Text(badge, maxLines: 1),
          ),
        ],
      ],
    );
  }
}
