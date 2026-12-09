import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:snggle/config/app_colors.dart';
import 'package:snggle/views/widgets/generic/copy_wrapper.dart';
import 'package:snggle/views/widgets/generic/label_wrapper_vertical.dart';

class EntryFormTotpCodeField extends StatelessWidget {
  final int remainingSeconds;
  final ValueListenable<TextEditingValue> totpCodeValueListenable;
  final ValueListenable<double> totpTimerValueListenable;

  const EntryFormTotpCodeField({
    required this.remainingSeconds,
    required this.totpCodeValueListenable,
    required this.totpTimerValueListenable,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    TextTheme textTheme = Theme.of(context).textTheme;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: totpCodeValueListenable,
      builder: (BuildContext context, TextEditingValue textEditingValue, Widget? child) {
        String totpCode = textEditingValue.text;
        String displayedTotpCode = totpCode.length > 3 ? '${totpCode.substring(0, 3)} ${totpCode.substring(3)}' : totpCode;

        return CopyWrapper(
          value: totpCode,
          obscureContentBool: true,
          copyWrapperBuilder: (BuildContext context) => LabelWrapperVertical.textField(
            label: 'One-Time Password',
            labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkGrey),
            labelPadding: EdgeInsets.zero,
            child: InputDecorator(
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 5),
                suffixIcon: child,
                suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
              child: Text(displayedTotpCode, style: textTheme.bodyMedium?.copyWith(color: AppColors.body3)),
            ),
          ),
        );
      },
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Transform.flip(
            flipX: true,
            child: ValueListenableBuilder<double>(
              valueListenable: totpTimerValueListenable,
              builder: (BuildContext context, double timer, Widget? child) {
                return CircularProgressIndicator(
                  value: timer,
                  strokeWidth: 2.2,
                  backgroundColor: AppColors.lightGrey3,
                  color: AppColors.warningOrange,
                );
              },
            ),
          ),
          Text(
            '$remainingSeconds',
            style: textTheme.labelLarge?.copyWith(color: AppColors.body3),
          ),
        ],
      ),
    );
  }
}
