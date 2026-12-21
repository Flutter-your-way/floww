import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/placeholders/app_error_card.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/view_models/premium_view_model.dart';
import 'package:floww/core/premium/widgets/premium_invoice_preview.dart';
import 'package:floww/core/premium/widgets/premium_saved_notice.dart';

class PremiumInvoiceSheet extends StatelessWidget {
  const PremiumInvoiceSheet({
    super.key,
    required this.viewModel,
    required this.invoiceId,
  });

  static Future<void> show(
    BuildContext context, {
    required PremiumViewModel viewModel,
    required String invoiceId,
  }) async {
    HapticManager.light();
    viewModel.loadInvoicePreview(invoiceId);
    await showAppFloatingSheet<void>(
      context: context,
      builder: (_) =>
          PremiumInvoiceSheet(viewModel: viewModel, invoiceId: invoiceId),
    );
    viewModel.clearInvoicePreview();
  }

  final PremiumViewModel viewModel;
  final String invoiceId;

  void _run(Future<bool> Function(String id) action) {
    HapticManager.light();
    action(invoiceId).then((done) {
      if (done) HapticManager.success();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final caption = viewModel.invoiceCaption(invoiceId);
        final missing = caption == null;
        final savedMessage = viewModel.savedMessage;
        final errorMessage = viewModel.errorMessage;
        final busy = viewModel.busyInvoiceAction(invoiceId);
        final locked = viewModel.isBusyWithPdf;

        return AppFloatingSheet(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            viewModel.invoiceTitle(invoiceId),
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          if (caption != null)
                            Text(
                              caption,
                              style: AppTypography.bodySmallRegularTight
                                  .copyWith(color: colors.textSubtle),
                            ),
                        ],
                      ),
                    ),
                    CircularHeaderButton(
                      icon: AppIcons.close,
                      backgroundColor: colors.backgroundPrimary,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.lg),
                Flexible(
                  child: PremiumInvoicePreview(
                    pages: viewModel.invoicePreviewPages(invoiceId),
                    isLoading: viewModel.isInvoicePreviewLoading(invoiceId),
                    error: viewModel.invoicePreviewError(invoiceId),
                  ),
                ),
                if (savedMessage != null) ...[
                  SizedBox(height: AppSpacing.lg),
                  PremiumSavedNotice(
                    message: savedMessage,
                    onDismiss: viewModel.dismissSavedMessage,
                  ),
                ],
                if (errorMessage != null) ...[
                  SizedBox(height: AppSpacing.lg),
                  AppErrorCard(message: errorMessage),
                ],
                SizedBox(height: AppSpacing.xl),
                PillButton(
                  variant: PillButtonVariant.primary,
                  height: AppSizes.s56,
                  icon: AppIcons.download,
                  label: viewModel.invoiceActionLabel(
                    PremiumInvoiceAction.download,
                  ),
                  labelStyle: AppTypography.labelLargeSemiBold,
                  isLoading: busy == PremiumInvoiceAction.download,
                  onPressed: locked || missing
                      ? null
                      : () => _run(viewModel.downloadInvoice),
                ),
                SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: PillButton(
                        variant: PillButtonVariant.outline,
                        height: AppSizes.s48,
                        icon: AppIcons.share,
                        label: viewModel.invoiceActionLabel(
                          PremiumInvoiceAction.share,
                        ),
                        labelStyle: AppTypography.labelMediumSemiBold,
                        isLoading: busy == PremiumInvoiceAction.share,
                        onPressed: locked || missing
                            ? null
                            : () => _run(viewModel.shareInvoice),
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: PillButton(
                        variant: PillButtonVariant.outline,
                        height: AppSizes.s48,
                        icon: AppIcons.eye,
                        label: viewModel.invoiceActionLabel(
                          PremiumInvoiceAction.open,
                        ),
                        labelStyle: AppTypography.labelMediumSemiBold,
                        isLoading: busy == PremiumInvoiceAction.open,
                        onPressed: locked || missing
                            ? null
                            : () => _run(viewModel.openInvoice),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xl2),
              ],
            ),
          ),
        );
      },
    );
  }
}
