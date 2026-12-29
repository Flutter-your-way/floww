import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_option_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/config/widgets/text_field/compact_text_field.dart';
import 'package:floww/core/nutrition/models/custom_food_field.dart';
import 'package:floww/core/nutrition/models/food_log_method.dart';
import 'package:floww/core/nutrition/models/food_photo_source.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/providers/food_photo_provider.dart';
import 'package:floww/core/nutrition/view_models/create_food_view_model.dart';
import 'package:floww/core/nutrition/widgets/ai_fill_button.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class CreateFoodSheet extends StatelessWidget {
  const CreateFoodSheet({super.key});

  static const _valueRows = [
    (CustomFoodField.calories, CustomFoodField.weight),
    (CustomFoodField.protein, CustomFoodField.carbs),
    (CustomFoodField.fat, CustomFoodField.fiber),
    (CustomFoodField.sugar, CustomFoodField.sodium),
  ];

  static Future<void> show(
    BuildContext context, {
    required DateTime date,
    required MealType meal,
  }) {
    final photos = context.read<FoodPhotoProvider>();
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => ChangeNotifierProvider(
        create: (_) => CreateFoodViewModel(date, meal, photos),
        child: const CreateFoodSheet(),
      ),
    );
  }

  Future<void> _pickPhoto(
    BuildContext context,
    CreateFoodViewModel viewModel,
  ) async {
    final source = await AppOptionSheet.show<FoodPhotoSource>(
      context,
      title: 'Food photo',
      icon: AppIcons.photo,
      options: const [
        AppSheetOption(
          icon: AppIcons.camera,
          label: 'Take photo',
          value: FoodPhotoSource.camera,
        ),
        AppSheetOption(
          icon: AppIcons.photo,
          label: 'Choose from library',
          value: FoodPhotoSource.library,
        ),
      ],
    );
    if (source != null) await viewModel.pickPhoto(source);
  }

  Future<void> _fill(
    BuildContext context,
    CreateFoodViewModel viewModel,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final filled = await viewModel.fill();
    if (filled) {
      HapticManager.success();
      return;
    }
    if (!viewModel.isQuotaReached || !context.mounted) return;
    final access = context.read<PremiumAccessProvider>();
    if (!access.hasAccess) access.openUpgrade();
  }

  Future<void> _save(
    BuildContext context,
    CreateFoodViewModel viewModel,
  ) async {
    final saved = await viewModel.save();
    if (!saved || !context.mounted) return;
    HapticManager.success();
    NavigationService.instance.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CreateFoodViewModel>(
      builder: (context, viewModel, child) {
        final errorMessage = viewModel.errorMessage;

        return AppFloatingSheet(
          child: AppSheetPanel(
            title: FoodLogMethod.create.label,
            subtitle:
                'Saved for next time and logged to ${viewModel.meal.label}',
            onClose: () => NavigationService.instance.pop(),
            body: IgnorePointer(
              ignoring: viewModel.isBusy,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PhotoSlot(
                    photo: viewModel.photo,
                    onTap: () => _pickPhoto(context, viewModel),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  CompactTextField(
                    hintText: CustomFoodField.name.hint,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (value) =>
                        viewModel.update(CustomFoodField.name, value),
                    suffix: AiFillButton(
                      isLoading: viewModel.isFilling,
                      onPressed: viewModel.canFill || viewModel.isFilling
                          ? () => _fill(context, viewModel)
                          : null,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    viewModel.isFilled
                        ? CreateFoodViewModel.filledMessage
                        : 'Type a name and tap AI Fill, or enter the details '
                              'yourself.',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  CompactTextField(
                    key: ValueKey((
                      CustomFoodField.serving,
                      viewModel.fillRevision,
                    )),
                    hintText: CustomFoodField.serving.hint,
                    initialText: viewModel.textOf(CustomFoodField.serving),
                    onChanged: (value) =>
                        viewModel.update(CustomFoodField.serving, value),
                  ),
                  for (final (left, right) in _valueRows) ...[
                    SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(child: _ValueField(left)),
                        SizedBox(width: AppSpacing.lg),
                        Expanded(child: _ValueField(right)),
                      ],
                    ),
                  ],
                  SizedBox(height: AppSpacing.lg),
                  const _ValueField(CustomFoodField.water),
                  if (errorMessage != null) ...[
                    SizedBox(height: AppSpacing.md),
                    Text(
                      errorMessage,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.destructiveBorder,
                      ),
                    ),
                  ],
                  SizedBox(height: AppSpacing.xl),
                  PillButton(
                    label: viewModel.isSaving ? 'Saving...' : 'Save and Log',
                    height: AppSizes.s48,
                    onPressed: viewModel.isBusy
                        ? null
                        : () => _save(context, viewModel),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ValueField extends StatelessWidget {
  const _ValueField(this.field);

  final CustomFoodField field;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CreateFoodViewModel>();

    return CompactTextField(
      key: ValueKey((field, viewModel.fillRevision)),
      hintText: field.hint,
      initialText: viewModel.textOf(field),
      suffix: viewModel.isFilled ? _FieldUnit(field) : null,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
      onChanged: (value) => viewModel.update(field, value),
    );
  }
}

class _FieldUnit extends StatelessWidget {
  const _FieldUnit(this.field);

  final CustomFoodField field;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Text(
        field.hint,
        style: context.textTheme.labelSmall?.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  const _PhotoSlot({required this.photo, required this.onTap});

  final Uint8List? photo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final photo = this.photo;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Container(
            width: AppSizes.s64,
            height: AppSizes.s64,
            clipBehavior: Clip.antiAlias,
            decoration: AppShapes.decoration(
              color: colors.backgroundElevated,
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
            ),
            child: photo == null
                ? AppGlyph(
                    AppIcons.camera,
                    size: AppIconSizes.lg,
                    color: colors.textSecondary,
                  )
                : Image.memory(photo, fit: BoxFit.cover),
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  photo == null ? 'Add a photo' : 'Change photo',
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  photo == null
                      ? "Optional. We'll find one online if you skip it."
                      : 'This photo shows only for you.',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
