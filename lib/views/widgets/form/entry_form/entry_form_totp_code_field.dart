import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:snggle/config/app_colors.dart';
import 'package:snggle/views/widgets/form/entry_form/entry_form_field.dart';

class EntryFormTotpCodeField extends StatelessWidget {
  final int remainingSeconds;
  final ValueListenable<double> totpTimerValueListenable;
  final TextEditingController totpTextEditingController;

  const EntryFormTotpCodeField({
    required this.remainingSeconds,
    required this.totpTimerValueListenable,
    required this.totpTextEditingController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    TextTheme textTheme = Theme.of(context).textTheme;

    return EntryFormField(
      label: 'One-Time Password',
      textEditingController: totpTextEditingController,
      readOnlyBool: true,
      obscureClipboardContentBool: true,
      suffixWidget: Stack(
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
      suffixWidgetConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
    );
  }
}
