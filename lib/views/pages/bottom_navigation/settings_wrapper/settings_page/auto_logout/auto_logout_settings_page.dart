import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/bottom_navigation/settings_wrapper/settings_page/auto_logout_cubit/auto_logout_cubit.dart';
import 'package:snggle/shared/models/settings/background_logout_mode.dart';
import 'package:snggle/shared/models/settings/inactivity_logout_timer.dart';
import 'package:snggle/views/pages/bottom_navigation/settings_wrapper/settings_page/auto_logout/inactive_auto_logout_settings_tile.dart';
import 'package:snggle/views/widgets/custom/custom_scaffold.dart';
import 'package:snggle/views/widgets/custom/custom_switch_list_tile.dart';

@RoutePage()
class AutoLogoutSettingsPage extends StatelessWidget {
  const AutoLogoutSettingsPage({super.key});

  @override
  Widget build(BuildContext buildContext) {
    return CustomScaffold(
      title: 'Automatic Logout',
      body: BlocBuilder<AutoLogoutCubit, AutoLogoutState>(
        builder: (BuildContext buildContext, AutoLogoutState autoLogoutState) {
          AutoLogoutCubit autoLogoutCubit = buildContext.read<AutoLogoutCubit>();

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                InactivityAutoLogoutSettingsTile(
                  inactivityLogoutEnabledBool: autoLogoutState.inactivityLogoutEnabledBool,
                  inactivityLogoutEnabledValueChanged: (bool inactivityLogoutEnabledBool) =>
                      autoLogoutCubit.setInactivityEnabled(inactivityLogoutEnabledBool: inactivityLogoutEnabledBool),
                  inactivityLogoutTimer: autoLogoutState.inactivityLogoutTimer,
                  inactivityLogoutTimerValueChanged: (InactivityLogoutTimer? inactivityLogoutTimer) =>
                      _handleTimeoutChanged(buildContext, inactivityLogoutTimer),
                ),
                const Divider(height: 32, indent: 24, endIndent: 24),
                CustomSwitchListTile(
                  title: 'Logout when the app is in the background',
                  valueBool: autoLogoutState.backgroundLogoutMode == BackgroundLogoutMode.on,
                  valueChanged: (bool backgroundLogoutEnabledBool) => _handleModeChanged(buildContext, backgroundLogoutEnabledBool),
                  subtitle: 'Log out immediately when the app goes into the background or the screen is locked.',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleModeChanged(BuildContext buildContext, bool backgroundLogoutEnabledBool) {
    BackgroundLogoutMode backgroundLogoutMode = backgroundLogoutEnabledBool ? BackgroundLogoutMode.on : BackgroundLogoutMode.off;
    return buildContext.read<AutoLogoutCubit>().setBackgroundLogoutMode(backgroundLogoutMode: backgroundLogoutMode);
  }

  Future<void> _handleTimeoutChanged(BuildContext buildContext, InactivityLogoutTimer? inactivityLogoutTimer) async {
    await buildContext.read<AutoLogoutCubit>().setInactivityLogoutTimer(inactivityLogoutTimer: inactivityLogoutTimer!);
  }
}
