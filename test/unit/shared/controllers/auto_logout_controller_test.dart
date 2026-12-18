import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snggle/bloc/pages/auto_logout/auto_logout_cubit.dart';
import 'package:snggle/config/locator.dart';
import 'package:snggle/infra/services/app_service.dart';
import 'package:snggle/shared/controllers/active_wallet_controller.dart';
import 'package:snggle/shared/controllers/auto_logout_controller.dart';
import 'package:snggle/shared/controllers/master_key_controller.dart';
import 'package:snggle/shared/models/password_model.dart';
import 'package:snggle/shared/models/settings/background_logout_mode.dart';
import 'package:snggle/shared/models/settings/inactivity_logout_timer.dart';
import 'package:snggle/shared/models/wallets/wallet_model.dart';
import 'package:snggle/shared/router/router.dart';
import 'package:snggle/shared/router/router.gr.dart';
import 'package:snggle/shared/utils/filesystem_path.dart';
import 'package:snggle/views/pages/app_pin_page/app_pin_type.dart';

import '../../../utils/database_mock.dart';
import '../../../utils/test_database.dart';

// ignore_for_file: cascade_invocations

void main() {
  TestWidgetsFlutterBinding testWidgetsFlutterBinding = TestWidgetsFlutterBinding.ensureInitialized();

  late List<bool> backgroundLockChanges;
  late TestDatabase testDatabase;
  late AppRouter appRouter;
  late AutoLogoutCubit autoLogoutCubit;
  late AutoLogoutController autoLogoutController;
  late ActiveWalletController activeWalletController;
  late WalletModel walletModel;

  bool controllerInitializedBool = false;

  setUp(() async {
    testWidgetsFlutterBinding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    testDatabase = TestDatabase();
    await testDatabase.init(
      databaseMock: DatabaseMock.emptyDatabaseMock,
      appPasswordModel: PasswordModel.fromPlaintext('1111'),
    );

    appRouter = AppRouter();
    autoLogoutCubit = AutoLogoutCubit();
    await autoLogoutCubit.init();

    activeWalletController = globalLocator<ActiveWalletController>();
    walletModel = WalletModel(
      id: 1,
      encryptedBool: false,
      pinnedBool: false,
      address: '0x4BD51C77E08Ac696789464A079cEBeE203963Dce',
      derivationPath: "m/44'/60'/0'/0/0",
      filesystemPath: FilesystemPath.fromString('vaults/vault1/network1/wallet1'),
      name: 'WALLET 0',
    );
    activeWalletController.setActiveWallet(walletModel: walletModel);

    controllerInitializedBool = false;
    backgroundLockChanges = <bool>[];
    autoLogoutController = AutoLogoutController(
      appRouter: appRouter,
      appService: globalLocator<AppService>(),
      autoLogoutCubit: autoLogoutCubit,
      backgroundLockValueChanged: backgroundLockChanges.add,
    );
  });

  tearDown(() async {
    if (controllerInitializedBool) {
      autoLogoutController.dispose();
    }

    appRouter.dispose();
    await autoLogoutCubit.close();
    await testDatabase.close();
    await globalLocator.reset();

    testWidgetsFlutterBinding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  void controllerTest(String description, Future<void> Function() testBody) {
    test(description, () {
      addTearDown(testWidgetsFlutterBinding.postTest);

      return testWidgetsFlutterBinding.runTest(
        () async {
          testWidgetsFlutterBinding.reset();
          try {
            await testBody();
          } finally {
            if (controllerInitializedBool) {
              autoLogoutController.dispose();
              controllerInitializedBool = false;
            }
          }
        },
        () {},
        description: description,
      );
    });
  }

  void initController() {
    autoLogoutController.init();
    controllerInitializedBool = true;
  }

  void disposeController() {
    if (controllerInitializedBool) {
      autoLogoutController.dispose();
      controllerInitializedBool = false;
    }
  }

  Future<void> enableInactivityLogout() async {
    await testWidgetsFlutterBinding.runAsync(() => autoLogoutCubit.setInactivityEnabled(inactivityLogoutEnabledBool: true));
    await testWidgetsFlutterBinding.pump();
  }

  Future<void> setBackgroundLogoutMode(BackgroundLogoutMode backgroundLogoutMode) async {
    await testWidgetsFlutterBinding.runAsync(() => autoLogoutCubit.setBackgroundLogoutMode(backgroundLogoutMode: backgroundLogoutMode));
    await testWidgetsFlutterBinding.pump();
  }

  Future<void> navigateToAuthenticatedRoute() async {
    await appRouter.replaceAll(<PageRouteInfo>[BottomNavigationRoute()]);
    expect(appRouter.stack, hasLength(1));
    expect(appRouter.stack.single.name, BottomNavigationRoute.name);
  }

  Future<void> restoreSession() async {
    globalLocator<MasterKeyController>().setPassword(PasswordModel.fromPlaintext('1111'));
    activeWalletController.setActiveWallet(walletModel: walletModel);
    await navigateToAuthenticatedRoute();
  }

  void hideApp() {
    testWidgetsFlutterBinding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    testWidgetsFlutterBinding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  }

  void showApp() {
    testWidgetsFlutterBinding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    testWidgetsFlutterBinding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  }

  Future<void> pumpElapsed(Duration duration) async {
    await testWidgetsFlutterBinding.pump(duration);
    await testWidgetsFlutterBinding.pump();
  }

  void expectSessionPreserved() {
    expect(activeWalletController.hasActiveWallet, true);
    expect(activeWalletController.walletModel, walletModel);
  }

  void expectAppLoggedOut() {
    expect(activeWalletController.hasActiveWallet, false);
    expect(activeWalletController.walletModel, null);
    expect(appRouter.stack, hasLength(1));
    expect(appRouter.stack.single.name, SplashRoute.name);
  }

  group('Tests of AutoLogoutController.init()', () {
    controllerTest('Should [not start the timer] before the first authenticated route', () async {
      // Arrange
      await enableInactivityLogout();
      initController();

      // Act
      await pumpElapsed(const Duration(minutes: 6));

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack, isEmpty);
    });

    controllerTest('Should [start the timer] after navigating from PIN authentication to the app', () async {
      // Arrange
      await enableInactivityLogout();
      await appRouter.replaceAll(<PageRouteInfo>[AppPinAuthRoute()]);
      initController();
      await pumpElapsed(const Duration(minutes: 6));
      expectSessionPreserved();

      // Act
      await navigateToAuthenticatedRoute();
      await pumpElapsed(const Duration(seconds: 59));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [logout after oneMinute] on an authenticated route', () async {
      // Arrange
      await enableInactivityLogout();
      await testWidgetsFlutterBinding.runAsync(() async {
        await autoLogoutCubit.setInactivityLogoutTimer(inactivityLogoutTimer: InactivityLogoutTimer.oneMinute);
      });
      await navigateToAuthenticatedRoute();

      // Act
      initController();
      await pumpElapsed(const Duration(seconds: 59));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [logout after fiveMinutes] on an authenticated route', () async {
      // Arrange
      await enableInactivityLogout();
      await testWidgetsFlutterBinding.runAsync(() async {
        await autoLogoutCubit.setInactivityLogoutTimer(inactivityLogoutTimer: InactivityLogoutTimer.fiveMinutes);
      });
      await navigateToAuthenticatedRoute();

      // Act
      initController();
      await pumpElapsed(const Duration(minutes: 4, seconds: 59));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [keep inactivity logout disabled] by default', () async {
      // Arrange
      expect(autoLogoutCubit.state.inactivityLogoutEnabledBool, false);
      await navigateToAuthenticatedRoute();

      // Act
      initController();
      autoLogoutController.handleUserInteraction();
      await pumpElapsed(const Duration(minutes: 6));

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.single.name, BottomNavigationRoute.name);
    });

    controllerTest('Should [not start the timer] while reading privacy policy on first launch', () async {
      // Arrange
      await enableInactivityLogout();
      await appRouter.replaceAll(<PageRouteInfo>[const SplashRoute(), const PrivacyPolicyRoute()]);
      initController();

      // Act
      autoLogoutController.handleUserInteraction();
      await pumpElapsed(const Duration(minutes: 6));

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.last.name, PrivacyPolicyRoute.name);
    });

    controllerTest('Should [not start the timer] during removed MasterKey', () async {
      // Arrange
      await enableInactivityLogout();
      await appRouter.replaceAll(<PageRouteInfo>[const AppMasterKeyRemovedRoute()]);
      initController();

      // Act
      autoLogoutController.handleUserInteraction();
      await pumpElapsed(const Duration(minutes: 6));

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.single.name, AppMasterKeyRemovedRoute.name);
    });

    controllerTest('Should [not start the timer] during MasterKey creation', () async {
      // Arrange
      await enableInactivityLogout();
      await appRouter.replaceAll(<PageRouteInfo>[const AppMasterKeyCreateRoute()]);
      initController();

      // Act
      autoLogoutController.handleUserInteraction();
      await pumpElapsed(const Duration(minutes: 6));

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.single.name, AppMasterKeyCreateRoute.name);
    });

    controllerTest('Should [not start the timer] during MasterKey recovery', () async {
      // Arrange
      await enableInactivityLogout();
      await appRouter.replaceAll(<PageRouteInfo>[const AppMasterKeyRecoverRoute()]);
      initController();

      // Act
      autoLogoutController.handleUserInteraction();
      await pumpElapsed(const Duration(minutes: 6));

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.single.name, AppMasterKeyRecoverRoute.name);
    });
  });

  group('Tests of AutoLogoutController.handleUserInteraction()', () {
    controllerTest('Should [restart the full timeout] after user interaction', () async {
      // Arrange
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 30));

      // Act
      autoLogoutController.handleUserInteraction();
      await pumpElapsed(const Duration(seconds: 59));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [not restart the timer] after manual logout to the PIN screen', () async {
      // Arrange
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 30));

      // Act
      globalLocator<AppService>().logout();
      await appRouter.replaceAll(<PageRouteInfo>[AppPinAuthRoute()]);
      autoLogoutController.handleUserInteraction();
      await pumpElapsed(const Duration(minutes: 6));

      // Assert
      expect(activeWalletController.walletModel, null);
      expect(appRouter.stack.single.name, AppPinAuthRoute.name);
    });

    controllerTest('Should [restart the timer] after logging in again following automatic logout', () async {
      // Arrange
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(minutes: 1));
      expectAppLoggedOut();

      // Act
      await restoreSession();
      await pumpElapsed(const Duration(seconds: 59));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [preserve the pending background logout] after user interaction', () async {
      // Arrange
      await enableInactivityLogout();
      await setBackgroundLogoutMode(BackgroundLogoutMode.on);
      await navigateToAuthenticatedRoute();
      initController();

      hideApp();
      await pumpElapsed(const Duration(milliseconds: 500));
      expectSessionPreserved();

      // Act
      autoLogoutController.handleUserInteraction();
      await pumpElapsed(const Duration(milliseconds: 499));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(milliseconds: 1));

      // Assert
      expectAppLoggedOut();
    });
  });

  group('Tests of AutoLogoutController keyboard dismissal', () {
    controllerTest('Should [restart the full timeout once] when the native keyboard closes', () async {
      // Arrange
      TestFlutterView view = testWidgetsFlutterBinding.platformDispatcher.implicitView!;
      addTearDown(view.resetViewInsets);
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      view.viewInsets = const FakeViewPadding(bottom: 300);
      await pumpElapsed(const Duration(seconds: 55));

      // Act
      view.viewInsets = FakeViewPadding.zero;
      await pumpElapsed(const Duration(seconds: 10));
      view.viewInsets = FakeViewPadding.zero;
      await pumpElapsed(const Duration(seconds: 49));

      // Assert
      expectSessionPreserved();
      await pumpElapsed(const Duration(seconds: 1));
      expectAppLoggedOut();
    });

    controllerTest('Should [keep the original timeout] when the native keyboard opens or changes height', () async {
      // Arrange
      TestFlutterView view = testWidgetsFlutterBinding.platformDispatcher.implicitView!;
      addTearDown(view.resetViewInsets);
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 55));

      // Act
      view.viewInsets = const FakeViewPadding(bottom: 300);
      view.viewInsets = const FakeViewPadding(bottom: 120);
      await pumpElapsed(const Duration(seconds: 5));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [restart the full timeout] when the custom keyboard reports dismissal', () async {
      // Arrange
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 55));

      // Act
      autoLogoutController.handleKeyboardDismissed();
      await pumpElapsed(const Duration(seconds: 59));

      // Assert
      expectSessionPreserved();
      await pumpElapsed(const Duration(seconds: 1));
      expectAppLoggedOut();
    });

    controllerTest('Should [keep the original timeout] when the keyboard closes in the background', () async {
      // Arrange
      await setBackgroundLogoutMode(BackgroundLogoutMode.off);
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 55));

      // Act
      hideApp();
      autoLogoutController.handleKeyboardDismissed();
      showApp();
      await pumpElapsed(const Duration(seconds: 5));

      // Assert
      expectAppLoggedOut();
    });
  });

  group('Tests of AutoLogoutController route changes', () {
    controllerTest('Should [keep the timer running] during Change Application PIN', () async {
      // Arrange
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 30));

      // Act
      unawaited(
        appRouter.pushAll(<PageRouteInfo>[
          AppPinChangeRoute(children: <PageRouteInfo>[AppPinAuthRoute(appPinType: AppPinType.change)]),
        ]),
      );
      await testWidgetsFlutterBinding.pump();
      expect(appRouter.stack.last.name, AppPinChangeRoute.name);
      await pumpElapsed(const Duration(seconds: 29));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [keep the timer running] while privacy policy is opened from Settings', () async {
      // Arrange
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 30));

      // Act
      unawaited(appRouter.pushAll(<PageRouteInfo>[const PrivacyPolicyRoute()]));
      await testWidgetsFlutterBinding.pump();
      expect(appRouter.stack.last.name, PrivacyPolicyRoute.name);
      await pumpElapsed(const Duration(seconds: 29));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [cancel the timer] after navigating away from the authenticated stack', () async {
      // Arrange
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 30));

      // Act
      await appRouter.replaceAll(<PageRouteInfo>[const SplashRoute()]);
      await pumpElapsed(const Duration(minutes: 6));

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.single.name, SplashRoute.name);
    });

    controllerTest('Should [cancel the pending background logout] after leaving the authenticated stack', () async {
      // Arrange
      await setBackgroundLogoutMode(BackgroundLogoutMode.on);
      await navigateToAuthenticatedRoute();
      initController();

      hideApp();
      await pumpElapsed(const Duration(milliseconds: 500));
      expectSessionPreserved();

      // Act
      await appRouter.replaceAll(<PageRouteInfo>[AppPinAuthRoute()]);
      showApp();
      await testWidgetsFlutterBinding.pump();

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.single.name, AppPinAuthRoute.name);

      // Act
      await navigateToAuthenticatedRoute();
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.single.name, BottomNavigationRoute.name);
    });
  });

  group('Tests of AutoLogoutController settings updates', () {
    controllerTest('Should [cancel logout when disabled] and [restart it when enabled]', () async {
      // Arrange
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 30));

      // Act
      await testWidgetsFlutterBinding.runAsync(() async {
        await autoLogoutCubit.setInactivityEnabled(inactivityLogoutEnabledBool: false);
      });
      await testWidgetsFlutterBinding.pump();
      await pumpElapsed(const Duration(minutes: 6));

      // Assert
      expectSessionPreserved();

      // Act
      await enableInactivityLogout();
      await pumpElapsed(const Duration(seconds: 59));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [replace the pending timeout] when its duration changes', () async {
      // Arrange
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 30));

      // Act
      await testWidgetsFlutterBinding.runAsync(() async {
        await autoLogoutCubit.setInactivityLogoutTimer(inactivityLogoutTimer: InactivityLogoutTimer.fiveMinutes);
      });
      await testWidgetsFlutterBinding.pump();
      await pumpElapsed(const Duration(minutes: 4, seconds: 59));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [preserve the pending timeout] when only background logout changes', () async {
      // Arrange
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 30));

      // Act
      await setBackgroundLogoutMode(BackgroundLogoutMode.off);
      await pumpElapsed(const Duration(seconds: 29));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [not start the timer] when settings change on the locked PIN screen', () async {
      // Arrange
      await appRouter.replaceAll(<PageRouteInfo>[AppPinAuthRoute()]);
      initController();

      // Act
      await testWidgetsFlutterBinding.runAsync(() async {
        await autoLogoutCubit.setInactivityLogoutTimer(inactivityLogoutTimer: InactivityLogoutTimer.fiveMinutes);
        await autoLogoutCubit.setInactivityEnabled(inactivityLogoutEnabledBool: false);
        await autoLogoutCubit.setInactivityEnabled(inactivityLogoutEnabledBool: true);
      });
      await testWidgetsFlutterBinding.pump();
      autoLogoutController.handleUserInteraction();
      await pumpElapsed(const Duration(minutes: 6));

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.single.name, AppPinAuthRoute.name);
    });

    controllerTest('Should [cancel the pending background logout] when background logout is disabled', () async {
      // Arrange
      await setBackgroundLogoutMode(BackgroundLogoutMode.on);
      await navigateToAuthenticatedRoute();
      initController();

      hideApp();
      await pumpElapsed(const Duration(milliseconds: 500));
      expectSessionPreserved();

      // Act
      await setBackgroundLogoutMode(BackgroundLogoutMode.off);
      expect(backgroundLockChanges, <bool>[true, false]);
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectSessionPreserved();

      // Act
      showApp();
      await testWidgetsFlutterBinding.pump();

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.single.name, BottomNavigationRoute.name);
    });

    controllerTest('Should [logout when hidden] after background logout is enabled', () async {
      // Arrange
      await setBackgroundLogoutMode(BackgroundLogoutMode.off);
      await navigateToAuthenticatedRoute();
      initController();

      hideApp();
      await pumpElapsed(const Duration(seconds: 1));
      expectSessionPreserved();

      showApp();
      await testWidgetsFlutterBinding.pump();

      // Act
      await setBackgroundLogoutMode(BackgroundLogoutMode.on);
      hideApp();
      await pumpElapsed(const Duration(milliseconds: 999));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(milliseconds: 1));

      // Assert
      expectAppLoggedOut();
    });
  });

  group('Tests of AutoLogoutController background logout timing', () {
    controllerTest('Should [log out one second after hiding] with the default background setting', () async {
      // Arrange
      expect(autoLogoutCubit.state.backgroundLogoutMode, BackgroundLogoutMode.on);
      await navigateToAuthenticatedRoute();
      initController();

      // Act
      testWidgetsFlutterBinding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectSessionPreserved();

      // Act
      testWidgetsFlutterBinding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      expect(backgroundLockChanges, <bool>[true]);
      await pumpElapsed(const Duration(milliseconds: 999));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(milliseconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [preserve the pending background logout] when the app is shown before the timer fires', () async {
      // Arrange
      await setBackgroundLogoutMode(BackgroundLogoutMode.on);
      await navigateToAuthenticatedRoute();
      initController();

      hideApp();
      await pumpElapsed(const Duration(milliseconds: 500));

      // Act
      showApp();
      await pumpElapsed(const Duration(milliseconds: 499));

      // Assert
      expect(backgroundLockChanges, <bool>[true]);
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(milliseconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [keep the first deadline and request the lock once] when hidden twice', () async {
      // Arrange
      await navigateToAuthenticatedRoute();
      initController();
      hideApp();
      await pumpElapsed(const Duration(milliseconds: 500));

      // Act
      showApp();
      hideApp();
      await pumpElapsed(const Duration(milliseconds: 499));

      // Assert
      expect(backgroundLockChanges, <bool>[true]);
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(milliseconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [start a fresh background timeout] after cancelling a pending logout and enabling it again', () async {
      // Arrange
      await navigateToAuthenticatedRoute();
      initController();
      hideApp();
      await pumpElapsed(const Duration(milliseconds: 500));
      await setBackgroundLogoutMode(BackgroundLogoutMode.off);
      showApp();
      await setBackgroundLogoutMode(BackgroundLogoutMode.on);

      // Act
      hideApp();
      await pumpElapsed(const Duration(milliseconds: 999));

      // Assert
      expect(backgroundLockChanges, <bool>[true, false, true]);
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(milliseconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [keep the background deadline] when inactivity logout is enabled during the delay', () async {
      // Arrange
      await navigateToAuthenticatedRoute();
      initController();
      hideApp();
      await pumpElapsed(const Duration(milliseconds: 500));

      // Act
      await enableInactivityLogout();
      await pumpElapsed(const Duration(milliseconds: 499));

      // Assert
      expect(backgroundLockChanges, <bool>[true]);
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(milliseconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [preserve the session] when the app becomes inactive and resumes without hiding', () async {
      // Arrange
      await setBackgroundLogoutMode(BackgroundLogoutMode.on);
      await navigateToAuthenticatedRoute();
      initController();

      // Act
      testWidgetsFlutterBinding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectSessionPreserved();

      // Act
      testWidgetsFlutterBinding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectSessionPreserved();
      expect(backgroundLockChanges, isEmpty);
      expect(appRouter.stack.single.name, BottomNavigationRoute.name);
    });
  });

  group('Tests of AutoLogoutController background logout', () {
    controllerTest('Should [not logout when hidden] after background logout is disabled', () async {
      // Arrange
      expect(autoLogoutCubit.state.inactivityLogoutEnabledBool, false);
      await navigateToAuthenticatedRoute();
      initController();

      // Act
      await setBackgroundLogoutMode(BackgroundLogoutMode.off);
      hideApp();
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expect(backgroundLockChanges, isEmpty);
      expectSessionPreserved();
      expect(appRouter.stack.single.name, BottomNavigationRoute.name);
    });

    controllerTest('Should [not logout when hidden] before authentication', () async {
      // Arrange
      await setBackgroundLogoutMode(BackgroundLogoutMode.on);
      await appRouter.replaceAll(<PageRouteInfo>[AppPinAuthRoute()]);
      initController();

      // Act
      hideApp();
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expect(backgroundLockChanges, isEmpty);
      expectSessionPreserved();
      expect(appRouter.stack.single.name, AppPinAuthRoute.name);
    });
  });

  group('Tests of AutoLogoutController simultaneous logout timers', () {
    controllerTest('Should [cancel the inactivity timer] after background logout', () async {
      // Arrange
      await enableInactivityLogout();
      await setBackgroundLogoutMode(BackgroundLogoutMode.on);
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 30));

      // Act
      hideApp();
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectAppLoggedOut();

      // Act
      showApp();
      await testWidgetsFlutterBinding.pump();
      await restoreSession();

      await pumpElapsed(const Duration(seconds: 59));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectAppLoggedOut();
    });

    controllerTest('Should [cancel the background timer] after inactivity logout', () async {
      // Arrange
      await enableInactivityLogout();
      await setBackgroundLogoutMode(BackgroundLogoutMode.on);
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 59, milliseconds: 500));

      // Act
      hideApp();
      await pumpElapsed(const Duration(milliseconds: 499));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(milliseconds: 1));

      // Assert
      expectAppLoggedOut();

      // Act
      showApp();
      await testWidgetsFlutterBinding.pump();
      await restoreSession();

      await pumpElapsed(const Duration(milliseconds: 500));

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.single.name, BottomNavigationRoute.name);

      // Act
      await pumpElapsed(const Duration(seconds: 59, milliseconds: 499));

      // Assert
      expectSessionPreserved();

      // Act
      await pumpElapsed(const Duration(milliseconds: 1));

      // Assert
      expectAppLoggedOut();
    });
  });

  group('Tests of AutoLogoutController.dispose()', () {
    controllerTest('Should [cancel the timer] and [remove route, settings and lifecycle listeners]', () async {
      // Arrange
      await enableInactivityLogout();
      await navigateToAuthenticatedRoute();
      initController();
      await pumpElapsed(const Duration(seconds: 30));

      // Act
      disposeController();
      await testWidgetsFlutterBinding.runAsync(() async {
        await autoLogoutCubit.setInactivityLogoutTimer(inactivityLogoutTimer: InactivityLogoutTimer.fiveMinutes);
      });
      await appRouter.replaceAll(<PageRouteInfo>[const SplashRoute()]);
      await navigateToAuthenticatedRoute();

      hideApp();
      await pumpElapsed(const Duration(minutes: 6));

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.single.name, BottomNavigationRoute.name);
    });

    controllerTest('Should [cancel the pending background logout] when disposed', () async {
      // Arrange
      await setBackgroundLogoutMode(BackgroundLogoutMode.on);
      await navigateToAuthenticatedRoute();
      initController();

      hideApp();
      await pumpElapsed(const Duration(milliseconds: 500));
      expectSessionPreserved();

      // Act
      disposeController();
      await pumpElapsed(const Duration(seconds: 1));

      // Assert
      expectSessionPreserved();

      // Act
      showApp();
      await testWidgetsFlutterBinding.pump();

      // Assert
      expectSessionPreserved();
      expect(appRouter.stack.single.name, BottomNavigationRoute.name);
    });
  });
}
