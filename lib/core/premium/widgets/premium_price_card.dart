import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/animated_value_text.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/premium/widgets/premium_best_value_tag.dart';
import 'package:floww/core/premium/widgets/premium_savings_line.dart';

class PremiumPriceCard extends StatelessWidget {
  const PremiumPriceCard({
    super.key,
    required this.priceLabel,
    required this.periodLabel,
    this.priceAmount,
    this.formatPrice,
    this.savingsLabel,
    this.highlightLabel,
  });

  final String priceLabel;
  final double? priceAmount;
  final String Function(double amount)? formatPrice;
  final String periodLabel;
  final String? savingsLabel;
  final String? highlightLabel;

  @override
  Widget build(BuildContext context) {
    final highlightLabel = this.highlightLabel;

    final card = AppCard(
      variant: AppCardVariant.glow,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl,
      ),
      child: AnimatedSize(
        duration: AppMotion.paywallSwitch,
        curve: AppMotion.paywallSwitchCurve,
        alignment: Alignment.topCenter,
        child: _PremiumPriceContent(
          priceLabel: priceLabel,
          priceAmount: priceAmount,
          formatPrice: formatPrice,
          periodLabel: periodLabel,
          savingsLabel: savingsLabel,
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        Positioned(
          top: AppSizes.s4,
          right: AppSpacing.lg,
          child: FractionalTranslation(
            translation: const Offset(0, -0.5),
            child: AnimatedSwitcher(
              duration: AppMotion.paywallSwitch,
              switchInCurve: AppMotion.paywallPriceFadeIn,
              switchOutCurve: AppMotion.paywallPriceFadeOut,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: highlightLabel == null
                  ? const SizedBox.shrink()
                  : PremiumBestValueTag(
                      key: ValueKey(highlightLabel),
                      label: highlightLabel,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PremiumPriceContent extends StatelessWidget {
  const _PremiumPriceContent({
    required this.priceLabel,
    required this.periodLabel,
    this.priceAmount,
    this.formatPrice,
    this.savingsLabel,
  });

  final String priceLabel;
  final double? priceAmount;
  final String Function(double amount)? formatPrice;
  final String periodLabel;
  final String? savingsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final savingsLabel = this.savingsLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            _PriceCount(
              label: priceLabel,
              amount: priceAmount,
              format: formatPrice,
            ),
            AnimatedSize(
              duration: AppMotion.paywallSwitch,
              curve: AppMotion.paywallSwitchCurve,
              child: AnimatedValueText(
                value: periodLabel,
                duration: AppMotion.paywallSwitch,
                style: AppTypography.bodyLargeMedium.copyWith(
                  color: colors.textSubtle,
                ),
              ),
            ),
          ],
        ),
        AnimatedSwitcher(
          duration: AppMotion.paywallSwitch,
          switchInCurve: AppMotion.paywallPriceFadeIn,
          switchOutCurve: AppMotion.paywallPriceFadeOut,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              for (final child in previous)
                Positioned(top: 0, left: 0, right: 0, child: child),
              ?current,
            ],
          ),
          child: savingsLabel == null
              ? const SizedBox(width: double.infinity)
              : PremiumSavingsLine(
                  key: ValueKey(savingsLabel),
                  label: savingsLabel,
                ),
        ),
      ],
    );
  }
}

class _PriceCount extends StatelessWidget {
  const _PriceCount({required this.label, this.amount, this.format});

  final String label;
  final double? amount;
  final String Function(double amount)? format;

  static final TextStyle _style = AppTypography.bodyXXLargeBold.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  @override
  Widget build(BuildContext context) {
    final amount = this.amount;
    final format = this.format;
    if (amount == null || format == null) return Text(label, style: _style);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: amount, end: amount),
      duration: AppMotion.paywallSwitch,
      curve: AppMotion.paywallSwitchCurve,
      builder: (context, value, _) => Text(
        value == amount ? label : format(value),
        style: _style,
        maxLines: 1,
      ),
    );
  }
}
