import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/placeholders/app_spinner.dart';

class PremiumInvoicePreview extends StatelessWidget {
  const PremiumInvoicePreview({
    super.key,
    required this.pages,
    required this.isLoading,
    this.error,
  });

  static const double pageRatio = 1 / 1.4142;
  static const double _maxZoom = 4;

  final List<Uint8List>? pages;
  final bool isLoading;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pages = this.pages;
    final error = this.error;
    final radius = BorderRadius.circular(AppRadius.md);

    return AspectRatio(
      aspectRatio: pageRatio,
      child: DecoratedBox(
        decoration: AppShapes.decoration(
          color: colors.backgroundSurface,
          borderRadius: radius,
          side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
          shadows: [
            BoxShadow(
              color: colors.primary.withValues(alpha: AppOpacity.softGlow),
              blurRadius: AppSizes.s24,
              spreadRadius: -AppSizes.s4,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: pages != null && pages.isNotEmpty
              ? InteractiveViewer(
                  maxScale: _maxZoom,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        for (final page in pages)
                          Image.memory(
                            page,
                            fit: BoxFit.fitWidth,
                            width: double.infinity,
                            gaplessPlayback: true,
                          ),
                      ],
                    ),
                  ),
                )
              : Center(
                  child: error != null
                      ? Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl,
                          ),
                          child: Text(
                            error,
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmallRegularTight.copyWith(
                              color: colors.textSubtle,
                            ),
                          ),
                        )
                      : isLoading
                      ? AppSpinner(color: colors.primary)
                      : const SizedBox.shrink(),
                ),
        ),
      ),
    );
  }
}
