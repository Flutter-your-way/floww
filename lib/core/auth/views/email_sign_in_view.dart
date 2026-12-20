import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/animations/app_collapsible_section.dart';
import 'package:floww/config/widgets/animations/staggered_reveal_mixin.dart';
import 'package:floww/config/widgets/animations/step_reveal_item.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_button.dart';
import 'package:floww/config/widgets/headers/custom_header.dart';
import 'package:floww/config/widgets/tabs/app_glass_segmented_control.dart';
import 'package:floww/config/widgets/text_field/custom_text_form_field.dart';
import 'package:floww/core/auth/models/email_auth_mode.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/auth/widgets/auth_field_glyph.dart';
import 'package:floww/core/auth/widgets/auth_form_message.dart';
import 'package:floww/core/auth/widgets/auth_heading.dart';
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

class _EmailSignInViewState extends State<EmailSignInView>
    with SingleTickerProviderStateMixin, StaggeredRevealMixin {
  @override
  int get revealCount => 5;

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

  Future<void> _openForgotPassword() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await NavigationService.instance.push(AppRouter.forgotPassword);
    if (mounted) context.read<AuthViewModel>().clearError();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();
    final isCreating = viewModel.isCreatingAccount;

    return Scaffold(
      backgroundColor: context.colors.backgroundPrimary,
      body: SafeArea(
        child: AutofillGroup(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CustomHeader(
                              title: "Account Setup",
                              onBackPressed: NavigationService.instance.pop,
                            ),
                            SizedBox(height: AppSpacing.xl),
                            StepRevealItem(
                              presence: presence(0),
                              child: AuthHeading(
                                title: viewModel.emailTitle,
                                subtitle: viewModel.emailSubtitle,
                                reverse: !isCreating,
                              ),
                            ),
                            SizedBox(height: AppSpacing.xl4),
                            StepRevealItem(
                              presence: presence(1),
                              child: AppGlassSegmentedControl<EmailAuthMode>(
                                items: EmailAuthMode.values,
                                selected: viewModel.emailMode,
                                labelOf: viewModel.emailModeLabel,
                                onSelected: viewModel.isBusy
                                    ? (_) {}
                                    : viewModel.setEmailMode,
                              ),
                            ),
                            SizedBox(height: AppSpacing.xl3),
                            StepRevealItem(
                              presence: presence(2),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  CustomTextFormField(
                                    hintText: viewModel.emailHint,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    onChanged: viewModel.updateEmail,
                                    prefixIcon: const AuthFieldGlyph(
                                      AppIcons.mail,
                                    ),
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
                                    prefixIcon: const AuthFieldGlyph(
                                      AppIcons.lock,
                                    ),
                                    suffixIcon: PasswordVisibilityButton(
                                      obscured: _obscurePassword,
                                      onPressed: () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                                    ),
                                  ),
                                  AppCollapsibleSection(
                                    visible: isCreating,
                                    gap: AppSpacing.lg,
                                    duration: AppMotion.tabSwitch,
                                    expandCurve: AppMotion.tabSwitchSizeCurve,
                                    collapseCurve: AppMotion.tabSwitchSizeCurve,
                                    fadeInCurve: AppMotion.tabSwitchFadeIn,
                                    fadeOutCurve: AppMotion.tabSwitchFadeIn,
                                    child: CustomTextFormField(
                                      hintText: viewModel.confirmPasswordHint,
                                      obscureText: _obscureConfirm,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [
                                        AutofillHints.newPassword,
                                      ],
                                      onChanged:
                                          viewModel.updateConfirmPassword,
                                      prefixIcon: const AuthFieldGlyph(
                                        AppIcons.shield,
                                      ),
                                      suffixIcon: PasswordVisibilityButton(
                                        obscured: _obscureConfirm,
                                        onPressed: () => setState(
                                          () => _obscureConfirm =
                                              !_obscureConfirm,
                                        ),
                                      ),
                                    ),
                                  ),
                                  AppCollapsibleSection(
                                    visible: isCreating,
                                    gap: AppSpacing.md,
                                    duration: AppMotion.tabSwitch,
                                    expandCurve: AppMotion.tabSwitchSizeCurve,
                                    collapseCurve: AppMotion.tabSwitchSizeCurve,
                                    fadeInCurve: AppMotion.tabSwitchFadeIn,
                                    fadeOutCurve: AppMotion.tabSwitchFadeIn,
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: AppSpacing.xs,
                                      ),
                                      child: Text(
                                        viewModel.passwordRuleHint,
                                        style: context.textTheme.bodySmall
                                            ?.copyWith(
                                              color: context.colors.textMuted,
                                            ),
                                      ),
                                    ),
                                  ),
                                  AppCollapsibleSection(
                                    visible: !isCreating,
                                    gap: AppSpacing.xs,
                                    duration: AppMotion.tabSwitch,
                                    expandCurve: AppMotion.tabSwitchSizeCurve,
                                    collapseCurve: AppMotion.tabSwitchSizeCurve,
                                    fadeInCurve: AppMotion.tabSwitchFadeIn,
                                    fadeOutCurve: AppMotion.tabSwitchFadeIn,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: viewModel.isBusy
                                            ? null
                                            : _openForgotPassword,
                                        child: Text(
                                          viewModel.forgotPasswordLabel,
                                          style: context.textTheme.labelMedium
                                              ?.copyWith(
                                                color: context.colors.primary,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StepRevealItem(
                              presence: presence(3),
                              child: AuthFormMessage(
                                errorMessage: viewModel.errorMessage,
                                infoMessage: viewModel.infoMessage,
                              ),
                            ),
                            SizedBox(height: AppSpacing.xl3),
                          ],
                        ),
                        StepRevealItem(
                          presence: presence(4),
                          child: Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xl,
                            ),
                            child: CustomButton(
                              text: viewModel.emailSubmitLabel,
                              animateLabel: true,
                              backgroundColor: context.colors.brandLight,
                              foregroundColor: context.colors.backgroundPrimary,
                              isLoading: viewModel.isEmailLoading,
                              isDisabled: !viewModel.canSubmitEmail,
                              onPressed: () => _submit(viewModel),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
