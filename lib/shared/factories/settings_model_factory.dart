import 'package:snggle/infra/entities/settings_entity/settings_entity.dart';
import 'package:snggle/shared/models/settings/background_logout_mode.dart';
import 'package:snggle/shared/models/settings/inactivity_logout_timer.dart';
import 'package:snggle/shared/models/settings/settings_model.dart';

class SettingsModelFactory {
  SettingsModel createFromEntity(SettingsEntity? settingsEntity) {
    BackgroundLogoutMode backgroundLogoutMode = settingsEntity?.backgroundLogoutMode ?? SettingsModel.defaultBackgroundLogoutMode;
    InactivityLogoutTimer inactivityLogoutTimer = settingsEntity?.inactivityLogoutTimer ?? SettingsModel.defaultInactivityLogoutTimer;
    bool inactivityLogoutEnabledBool = settingsEntity?.inactivityLogoutEnabledBool ?? SettingsModel.defaultInactivityLogoutBool;

    return SettingsModel(
      inactivityLogoutEnabledBool: inactivityLogoutEnabledBool,
      backgroundLogoutMode: backgroundLogoutMode,
      inactivityLogoutTimer: inactivityLogoutTimer,
    );
  }
}
