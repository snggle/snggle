import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:snggle/config/app_colors.dart';
import 'package:snggle/views/widgets/custom/custom_text_field.dart';
import 'package:snggle/views/widgets/generic/copy_wrapper.dart';
import 'package:snggle/views/widgets/generic/label_wrapper_vertical.dart';

class EntryFormField extends StatelessWidget {
  final String label;
  final TextEditingController textEditingController;
  final bool readOnlyBool;
  final bool obscureTextBool;
  final bool obscureClipboardContentBool;
  final bool autofocusBool;
  final bool tapToCopyBool;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final Widget? suffixWidget;
  final BoxConstraints? suffixWidgetConstraints;

  const EntryFormField({
    required this.label,
    required this.textEditingController,
    required this.readOnlyBool,
    this.obscureTextBool = false,
    this.obscureClipboardContentBool = false,
    this.autofocusBool = false,
    this.tapToCopyBool = true,
    this.focusNode,
    this.inputFormatters,
    this.maxLength,
    this.suffixWidget,
    this.suffixWidgetConstraints,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    TextTheme textTheme = Theme.of(context).textTheme;
    bool copyAvailableBool = tapToCopyBool && readOnlyBool && textEditingController.text.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: copyAvailableBool
          ? CopyWrapper.withCopyAction(
              value: textEditingController.text,
              obscureContentBool: obscureClipboardContentBool,
              copyCallbackBuilder: (BuildContext context, VoidCallback copy) => LabelWrapperVertical.textField(
                label: label,
                labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkGrey),
                labelPadding: EdgeInsets.zero,
                child: CustomTextField(
                  readOnlyBool: readOnlyBool,
                  enableInteractiveSelectionBool: readOnlyBool == false,
                  textEditingController: textEditingController,
                  inputBorder: InputBorder.none,
                  keyboardType: TextInputType.text,
                  padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
                  obscureTextBool: obscureTextBool,
                  maxLength: maxLength,
                  focusNode: focusNode,
                  inputFormatters: inputFormatters,
                  onTap: copy,
                  suffixWidget: suffixWidget,
                  suffixWidgetConstraints: suffixWidgetConstraints,
                ),
              ),
            )
          : LabelWrapperVertical.textField(
              label: label,
              labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkGrey),
              labelPadding: EdgeInsets.zero,
              child: CustomTextField(
                readOnlyBool: readOnlyBool,
                enableInteractiveSelectionBool: readOnlyBool == false,
                textEditingController: textEditingController,
                inputBorder: InputBorder.none,
                keyboardType: TextInputType.text,
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
                obscureTextBool: obscureTextBool,
                maxLength: maxLength,
                autofocusBool: autofocusBool,
                focusNode: focusNode,
                inputFormatters: inputFormatters,
                suffixWidget: suffixWidget,
                suffixWidgetConstraints: suffixWidgetConstraints,
              ),
            ),
    );
  }
}
