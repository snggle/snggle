import 'package:flutter/material.dart';
import 'package:snggle/shared/models/settings/inactivity_logout_timer.dart';
import 'package:snggle/views/widgets/custom/custom_switch_list_tile.dart';

class InactivityAutoLogoutSettingsTile extends StatelessWidget {
  final bool inactivityLogoutEnabledBool;
  final ValueChanged<bool>? inactivityLogoutEnabledValueChanged;
  final InactivityLogoutTimer inactivityLogoutTimer;
  final ValueChanged<InactivityLogoutTimer?>? inactivityLogoutTimerValueChanged;

  const InactivityAutoLogoutSettingsTile({
    required this.inactivityLogoutEnabledBool,
    required this.inactivityLogoutEnabledValueChanged,
    required this.inactivityLogoutTimer,
    required this.inactivityLogoutTimerValueChanged,
    super.key,
  });

  @override
  Widget build(BuildContext buildContext) {
    bool timeoutSelectionEnabledBool = inactivityLogoutEnabledBool && inactivityLogoutTimerValueChanged != null;

    return Column(
      children: <Widget>[
        CustomSwitchListTile(
          title: 'Logout after inactivity',
          valueBool: inactivityLogoutEnabledBool,
          valueChanged: inactivityLogoutEnabledValueChanged,
          subtitle: 'Log out after a period without interaction.',
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          enabled: timeoutSelectionEnabledBool,
          title: const Text('Inactivity timeout'),
          trailing: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: DropdownButton<InactivityLogoutTimer>(
              key: ValueKey<bool>(timeoutSelectionEnabledBool),
              value: inactivityLogoutTimer,
              onChanged: timeoutSelectionEnabledBool ? inactivityLogoutTimerValueChanged : null,
              items: const <DropdownMenuItem<InactivityLogoutTimer>>[
                DropdownMenuItem<InactivityLogoutTimer>(
                  value: InactivityLogoutTimer.oneMinute,
                  child: Text('1 minute'),
                ),
                DropdownMenuItem<InactivityLogoutTimer>(
                  value: InactivityLogoutTimer.fiveMinutes,
                  child: Text('5 minutes'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
