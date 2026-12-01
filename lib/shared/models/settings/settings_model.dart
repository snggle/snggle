import 'package:snggle/shared/models/settings/background_logout_mode.dart';
import 'package:snggle/shared/models/settings/inactivity_logout_timer.dart';

class SettingsModel {
  final bool inactivityLogoutBool;
  final BackgroundLogoutMode backgroundLogoutMode;
  final InactivityLogoutTimer inactivityLogoutTimer;

  static const bool defaultInactivityLogoutBool = false;
  static const BackgroundLogoutMode defaultBackgroundLogoutMode = BackgroundLogoutMode.on;
  static const InactivityLogoutTimer defaultInactivityLogoutTimer = InactivityLogoutTimer.oneMinute;

  const SettingsModel({
    required this.inactivityLogoutBool,
    required this.backgroundLogoutMode,
    required this.inactivityLogoutTimer,
  });
}
