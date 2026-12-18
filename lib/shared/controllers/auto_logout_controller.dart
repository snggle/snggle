import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:snggle/bloc/pages/auto_logout/auto_logout_cubit.dart';
import 'package:snggle/infra/services/app_service.dart';
import 'package:snggle/shared/models/settings/background_logout_mode.dart';
import 'package:snggle/shared/models/settings/inactivity_logout_timer.dart';
import 'package:snggle/shared/router/router.dart';
import 'package:snggle/shared/router/router.gr.dart';
import 'package:snggle/shared/utils/logger/app_logger.dart';
import 'package:snggle/shared/utils/logger/log_level.dart';

class AutoLogoutController with WidgetsBindingObserver {
  final AppRouter _appRouter;
  final AppService _appService;
  final AutoLogoutCubit _autoLogoutCubit;
  final ValueChanged<bool>? _backgroundLockValueChanged;
  final Stopwatch _stopwatch = Stopwatch();

  bool _appUnlockedBool = false;
  bool _logoutInProgressBool = false;
  late bool _nativeKeyboardVisibleBool;

  late AppLifecycleListener _appLifecycleListener;
  late AutoLogoutState _autoLogoutState;
  late StreamSubscription<AutoLogoutState> _autoLogoutStateStreamSubscription;
  Timer? _backgroundLogoutTimer;
  Timer? _inactivityLogoutTimer;
  Timer? _debugTimer;

  AutoLogoutController({
    required this._appRouter,
    required this._appService,
    required this._autoLogoutCubit,
    this._backgroundLockValueChanged,
  });

  @override
  void didChangeMetrics() {
    bool visibleBool = _isNativeKeyboardVisible();
    bool dismissedBool = _nativeKeyboardVisibleBool && visibleBool == false;
    _nativeKeyboardVisibleBool = visibleBool;

    if (dismissedBool) {
      handleKeyboardDismissed();
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _appLifecycleListener.dispose();
    _autoLogoutStateStreamSubscription.cancel();
    _appRouter.removeListener(_handleRouteChanged);
    _cancelBackgroundLogoutTimer();
    _cancelInactivityLogoutTimer();
  }

  void init() {
    _autoLogoutState = _autoLogoutCubit.state;
    _nativeKeyboardVisibleBool = _isNativeKeyboardVisible();
    WidgetsBinding.instance.addObserver(this);
    _appLifecycleListener = AppLifecycleListener(onHide: _handleAppHidden);
    _autoLogoutStateStreamSubscription = _autoLogoutCubit.stream.listen(_handleAutoLogoutChanged);
    _appRouter.addListener(_handleRouteChanged);

    _handleRouteChanged();
  }

  void handleKeyboardDismissed() {
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed && _backgroundLogoutTimer == null) {
      handleUserInteraction();
    }
  }

  void handleUserInteraction() {
    _cancelInactivityLogoutTimer();

    bool inactivityLogoutBlockedBool = _autoLogoutState.inactivityLogoutEnabledBool == false || _appUnlockedBool == false || _logoutInProgressBool;
    if (inactivityLogoutBlockedBool) {
      return;
    }

    Duration inactivityLogoutDuration = switch (_autoLogoutState.inactivityLogoutTimer) {
      InactivityLogoutTimer.oneMinute => const Duration(minutes: 1),
      InactivityLogoutTimer.fiveMinutes => const Duration(minutes: 5),
    };

    _startDebugTimer(inactivityLogoutDuration);
    _inactivityLogoutTimer = Timer(inactivityLogoutDuration, _handleLogout);
  }

  bool _isNativeKeyboardVisible() => (WidgetsBinding.instance.platformDispatcher.implicitView?.viewInsets.bottom ?? 0) > 0;

  void _handleAppHidden() {
    bool backgroundLogoutEnabledBool = _autoLogoutState.backgroundLogoutMode == BackgroundLogoutMode.on;
    if (backgroundLogoutEnabledBool && _appUnlockedBool && _backgroundLogoutTimer == null) {
      _backgroundLogoutTimer = Timer(const Duration(seconds: 1), _handleLogout);
      _backgroundLockValueChanged?.call(true);
    }
  }

  void _handleAutoLogoutChanged(AutoLogoutState autoLogoutState) {
    bool inactivitySettingsChangedBool =
        autoLogoutState.inactivityLogoutEnabledBool != _autoLogoutState.inactivityLogoutEnabledBool ||
        autoLogoutState.inactivityLogoutTimer != _autoLogoutState.inactivityLogoutTimer;
    _autoLogoutState = autoLogoutState;

    if (autoLogoutState.backgroundLogoutMode == BackgroundLogoutMode.off) {
      _cancelBackgroundLogoutTimer(lockDismissedBool: true);
    }
    if (inactivitySettingsChangedBool) {
      handleUserInteraction();
    }
  }

  void _handleRouteChanged() {
    List<AutoRoutePage<dynamic>> routeStackList = _appRouter.stack;

    bool authenticatedRouteBool = routeStackList.any((AutoRoutePage<dynamic> autoRoutePage) => autoRoutePage.name == BottomNavigationRoute.name);
    bool unlockedBool = authenticatedRouteBool && _logoutInProgressBool == false;
    bool unlockedChangedBool = _appUnlockedBool != unlockedBool;
    _appUnlockedBool = unlockedBool;

    if (unlockedBool == false) {
      _cancelBackgroundLogoutTimer();
    }
    if (unlockedChangedBool) {
      handleUserInteraction();
    }
  }

  Future<void> _handleLogout() async {
    bool logoutBlockedBool = _logoutInProgressBool || _appUnlockedBool == false;
    if (logoutBlockedBool) {
      return;
    }

    _logoutInProgressBool = true;
    _appUnlockedBool = false;

    try {
      _cancelBackgroundLogoutTimer();
      _cancelInactivityLogoutTimer();
      _appService.logout();
      AppLogger().log(message: 'App automatically logged out', logLevel: LogLevel.info);
      await _appRouter.replaceAll(<PageRouteInfo>[const SplashRoute()]);
    } finally {
      _logoutInProgressBool = false;
    }
  }

  void _cancelBackgroundLogoutTimer({bool lockDismissedBool = false}) {
    if (_backgroundLogoutTimer == null) {
      return;
    }

    _backgroundLogoutTimer?.cancel();
    _backgroundLogoutTimer = null;

    if (lockDismissedBool) {
      _backgroundLockValueChanged?.call(false);
    }
  }

  void _cancelInactivityLogoutTimer() {
    _inactivityLogoutTimer?.cancel();
    _inactivityLogoutTimer = null;

    _debugTimer?.cancel();
    _debugTimer = null;
    _stopwatch.stop();
  }

  void _startDebugTimer(Duration inactivityLogoutDuration) {
    if (kDebugMode == false) {
      return;
    }
    _stopwatch
      ..reset()
      ..start();

    _debugTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        Duration remainingDuration = inactivityLogoutDuration - _stopwatch.elapsed;
        int remainingSeconds = remainingDuration.isNegative ? 0 : (remainingDuration.inMilliseconds / 1000).ceil();
        debugPrint('[AutoLogout] Time remaining: ${remainingSeconds}s');
      },
    );
  }
}
