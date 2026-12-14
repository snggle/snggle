import 'package:flutter/material.dart';
import 'package:snggle/views/widgets/custom/custom_switch.dart';

class CustomSwitchListTile extends StatelessWidget {
  final String title;
  final bool valueBool;
  final ValueChanged<bool>? valueChanged;

  final String? subtitle;

  const CustomSwitchListTile({
    required this.title,
    required this.valueBool,
    required this.valueChanged,
    this.subtitle,
    super.key,
  });

  @override
  Widget build(BuildContext buildContext) {
    final bool enabledBool = valueChanged != null;

    return MergeSemantics(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        enabled: enabledBool,
        title: Text(
          title,
          style: const TextStyle(height: 1.0),
        ),
        subtitle: switch (subtitle) {
          String subtitle => Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(subtitle),
          ),
          null => null,
        },
        onTap: enabledBool ? () => valueChanged?.call(valueBool == false) : null,
        trailing: ExcludeFocus(
          child: CustomSwitch(
            valueBool: valueBool,
            valueChanged: valueChanged,
          ),
        ),
      ),
    );
  }
}
