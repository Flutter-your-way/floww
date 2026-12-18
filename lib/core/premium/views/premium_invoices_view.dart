import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/placeholders/app_error_card.dart';
import 'package:floww/config/widgets/scaffolds/inner_page_scaffold.dart';
import 'package:floww/core/premium/view_models/premium_view_model.dart';
import 'package:floww/core/premium/views/premium_invoice_sheet.dart';
import 'package:floww/core/premium/widgets/premium_invoices_card.dart';
import 'package:floww/core/premium/widgets/premium_payments_summary_card.dart';
import 'package:floww/core/premium/widgets/premium_saved_notice.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class PremiumInvoicesView extends StatelessWidget {
  const PremiumInvoicesView({super.key});

  void _exportAll(PremiumViewModel viewModel) {
    HapticManager.light();
    viewModel.exportAllInvoices();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PremiumViewModel>(
      builder: (context, viewModel, child) {
        final errorMessage = viewModel.errorMessage;
        final savedMessage = viewModel.savedMessage;

        return InnerPageScaffold(
          title: viewModel.allInvoicesPageTitle,
          onBack: () => NavigationService.instance.pop(),
          children: [
            if (errorMessage != null) ...[
              AppErrorCard(message: errorMessage),
              SizedBox(height: AppSpacing.xl2),
            ],
            if (savedMessage != null) ...[
              PremiumSavedNotice(
                message: savedMessage,
                onDismiss: viewModel.dismissSavedMessage,
              ),
              SizedBox(height: AppSpacing.xl2),
            ],
            PremiumPaymentsSummaryCard(
              totalLabel: viewModel.totalPaidLabel,
              totalCaption: viewModel.totalPaidCaption,
              countLabel: viewModel.paymentCountLabel,
              sinceLabel: viewModel.paymentsSinceLabel,
            ),
            SizedBox(height: AppSpacing.xl2),
            PremiumInvoicesCard(
              title: viewModel.allInvoicesTitle,
              invoices: viewModel.invoices,
              exportLabel: viewModel.exportInvoicesLabel,
              isExporting: viewModel.isExportingAll,
              onInvoiceTap: (invoice) => PremiumInvoiceSheet.show(
                context,
                viewModel: viewModel,
                invoiceId: invoice.id,
              ),
              onExport: () => _exportAll(viewModel),
            ),
          ],
        );
      },
    );
  }
}
