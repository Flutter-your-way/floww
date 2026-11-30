import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/animations/app_collapsible_section.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_button.dart';
import 'package:floww/config/widgets/headers/custom_header.dart';
import 'package:floww/config/widgets/tabs/app_chip_tabs.dart';
import 'package:floww/config/widgets/text_field/custom_text_form_field.dart';
import 'package:floww/core/auth/models/email_auth_mode.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/auth/widgets/auth_form_message.dart';
import 'package:floww/core/auth/widgets/password_visibility_button.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EmailSignInView extends StatefulWidget {
  const EmailSignInView({super.key, this.initialMode = EmailAuthMode.signIn});

  final EmailAuthMode initialMode;

  @override
  State<EmailSignInView> createState() => _EmailSignInViewState();
}

class _EmailSignInViewState extends State<EmailSignInView> {
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    context.read<AuthViewModel>().prepareEmailForm(widget.initialMode);
  }

  Future<void> _submit(AuthViewModel viewModel) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final success = await viewModel.submitEmail();
    if (!success || !mounted) return;
    NavigationService.instance.pushAndRemoveUntil(
      AppRouter.routeAfterAuth(viewModel.currentUser!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final isCreating = viewModel.isCreatingAccount;

    return Scaffold(
      backgroundColor: context.colors.backgroundPrimary,
      body: SafeArea(
        child: AutofillGroup(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomHeader(
                  title: "Account Setup",
                  onBackPressed: NavigationService.instance.pop,
                ),
                SizedBox(height: AppSpacing.xl),
                Text(
                  viewModel.emailTitle,
                  textAlign: TextAlign.center,
                  style: context.textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                Text(
                  viewModel.emailSubtitle,
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
                SizedBox(height: AppSpacing.xl3),
                AppChipTabs<EmailAuthMode>(
                  items: EmailAuthMode.values,
                  selected: viewModel.emailMode,
                  labelOf: viewModel.emailModeLabel,
                  onSelected: viewModel.isBusy
                      ? (_) {}
                      : viewModel.setEmailMode,
                ),
                SizedBox(height: AppSpacing.xl3),
                CustomTextFormField(
                  hintText: viewModel.emailHint,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  onChanged: viewModel.updateEmail,
                ),
                SizedBox(height: AppSpacing.lg),
                CustomTextFormField(
                  hintText: viewModel.passwordHint,
                  obscureText: _obscurePassword,
                  textInputAction: isCreating
                      ? TextInputAction.next
                      : TextInputAction.done,
                  autofillHints: isCreating
                      ? const [AutofillHints.newPassword]
                      : const [AutofillHints.password],
                  onChanged: viewModel.updatePassword,
                  suffixIcon: PasswordVisibilityButton(
                    obscured: _obscurePassword,
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                AppCollapsibleSection(
                  visible: isCreating,
                  gap: AppSpacing.lg,
                  child: CustomTextFormField(
                    hintText: viewModel.confirmPasswordHint,
                    obscureText: _obscureConfirm,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    onChanged: viewModel.updateConfirmPassword,
                    suffixIcon: PasswordVisibilityButton(
                      obscured: _obscureConfirm,
                      onPressed: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                ),
                AppCollapsibleSection(
                  visible: !isCreating,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: viewModel.isBusy
                          ? null
                          : viewModel.sendPasswordReset,
                      child: Text(
                        viewModel.forgotPasswordLabel,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                AuthFormMessage(
                  errorMessage: viewModel.errorMessage,
                  infoMessage: viewModel.infoMessage,
                ),
                SizedBox(height: AppSpacing.xl3),
                CustomButton(
                  text: viewModel.emailSubmitLabel,
                  backgroundColor: context.colors.brandLight,
                  foregroundColor: context.colors.backgroundPrimary,
                  isLoading: viewModel.isEmailLoading,
                  isDisabled: !viewModel.canSubmitEmail,
                  onPressed: () => _submit(viewModel),
                ),
                SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
