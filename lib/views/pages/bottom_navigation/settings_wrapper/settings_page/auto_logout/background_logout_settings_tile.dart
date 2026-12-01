import 'package:flutter/material.dart';
import 'package:snggle/views/widgets/custom/custom_switch_list_tile.dart';

class BackgroundLogoutSettingsTile extends StatelessWidget {
  final bool backgroundLogoutEnabledBool;
  final ValueChanged<bool>? backgroundLogoutEnabledValueChanged;

  const BackgroundLogoutSettingsTile({
    required this.backgroundLogoutEnabledBool,
    required this.backgroundLogoutEnabledValueChanged,
    super.key,
  });

  @override
  Widget build(BuildContext buildContext) {
    return CustomSwitchListTile(
      title: 'Logout when the app is in the background',
      valueBool: backgroundLogoutEnabledBool,
      valueChanged: backgroundLogoutEnabledValueChanged,
      subtitle: 'Log out immediately when the app goes into the background or the screen is locked.',
    );
  }
}
