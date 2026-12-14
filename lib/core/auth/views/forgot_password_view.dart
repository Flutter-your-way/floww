import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/animations/app_collapsible_section.dart';
import 'package:floww/config/widgets/animations/staggered_reveal_mixin.dart';
import 'package:floww/config/widgets/animations/step_reveal_item.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_button.dart';
import 'package:floww/config/widgets/headers/custom_header.dart';
import 'package:floww/config/widgets/text_field/custom_text_form_field.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/auth/widgets/auth_field_glyph.dart';
import 'package:floww/core/auth/widgets/auth_form_message.dart';
import 'package:floww/core/auth/widgets/auth_heading.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView>
    with SingleTickerProviderStateMixin, StaggeredRevealMixin {
  @override
  int get revealCount => 4;

  @override
  void initState() {
    super.initState();
    context.read<AuthViewModel>().prepareResetForm();
  }

  Future<void> _send(AuthViewModel viewModel) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await viewModel.sendPasswordReset();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: context.colors.backgroundPrimary,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CustomHeader(
                          title: viewModel.resetHeaderTitle,
                          onBackPressed: NavigationService.instance.pop,
                        ),
                        SizedBox(height: AppSpacing.xl),
                        StepRevealItem(
                          presence: presence(0),
                          child: AuthHeading(
                            title: viewModel.resetTitle,
                            subtitle: viewModel.resetSubtitle,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xl4),
                        StepRevealItem(
                          presence: presence(1),
                          child: CustomTextFormField(
                            initialValue: viewModel.email,
                            hintText: viewModel.emailHint,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.email],
                            onChanged: viewModel.updateEmail,
                            prefixIcon: const AuthFieldGlyph(AppIcons.mail),
                          ),
                        ),
                        StepRevealItem(
                          presence: presence(2),
                          child: AuthFormMessage(
                            errorMessage: viewModel.errorMessage,
                            infoMessage: viewModel.infoMessage,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(height: AppSpacing.xl3),
                        StepRevealItem(
                          presence: presence(3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              CustomButton(
                                text: viewModel.resetSubmitLabel,
                                backgroundColor: context.colors.brandLight,
                                foregroundColor:
                                    context.colors.backgroundPrimary,
                                isLoading: viewModel.isResetLoading,
                                isDisabled: viewModel.isBusy,
                                onPressed: () => _send(viewModel),
                              ),
                              AppCollapsibleSection(
                                visible: viewModel.resetLinkSent,
                                gap: AppSpacing.md,
                                child: TextButton(
                                  onPressed: NavigationService.instance.pop,
                                  child: Text(
                                    viewModel.backToSignInLabel,
                                    style: context.textTheme.labelLarge
                                        ?.copyWith(
                                          color: context.colors.primary,
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: AppSpacing.xl),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
