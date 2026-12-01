import 'package:isar_community/isar.dart';
import 'package:snggle/shared/models/settings/background_logout_mode.dart';
import 'package:snggle/shared/models/settings/inactivity_logout_timer.dart';
import 'package:snggle/shared/models/settings/settings_model.dart';

part 'settings_entity.g.dart';

@Collection(accessor: 'settings')
class SettingsEntity {
  static const int settingsId = 1;

  Id id = settingsId;
  bool inactivityLogoutEnabledBool = SettingsModel.defaultInactivityLogoutBool;

  @Name('inactivityLogoutTimerName')
  @Enumerated(EnumType.name)
  InactivityLogoutTimer? inactivityLogoutTimer;

  @Name('backgroundLogoutModeName')
  @Enumerated(EnumType.name)
  BackgroundLogoutMode? backgroundLogoutMode;
}
