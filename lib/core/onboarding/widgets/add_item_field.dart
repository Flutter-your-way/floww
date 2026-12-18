import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:floww/config/constants/app_constants.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/widgets/text_field/custom_text_form_field.dart';

class AddItemField extends StatefulWidget {
  const AddItemField({
    super.key,
    required this.hintText,
    required this.onAdd,
    this.autofocus = false,
  });

  final String hintText;
  final ValueChanged<String> onAdd;
  final bool autofocus;

  @override
  State<AddItemField> createState() => _AddItemFieldState();
}

class _AddItemFieldState extends State<AddItemField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onAdd(text);
    _controller.clear();
  }

  void _showKeyboard() {
    if (!_focus.hasFocus) return;
    SystemChannels.textInput.invokeMethod<void>('TextInput.show');
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: _controller,
      focusNode: _focus,
      hintText: widget.hintText,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      maxLength: AppLimits.displayNameMaxLength,
      onEditingComplete: _add,
      onTap: _showKeyboard,
      suffixIcon: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: CircularHeaderButton(
          icon: AppIcons.plus,
          iconSize: AppIconSizes.sm,
          onPressed: _add,
        ),
      ),
    );
  }
}
