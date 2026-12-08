import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:snggle/config/app_colors.dart';
import 'package:snggle/config/app_icons/app_animated_icons.dart';
import 'package:snggle/views/widgets/icons/asset_animated_icon.dart';

class CustomLockingDialog extends StatelessWidget {
  static final Expando<DialogRoute<bool>> _lockingRouteExpando = Expando<DialogRoute<bool>>();

  const CustomLockingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    TextTheme textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      child: SizedBox.expand(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Center(
            child: Dialog(
              shadowColor: Colors.transparent,
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        width: 250,
                        decoration: BoxDecoration(
                          color: AppColors.body2.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.middleGrey),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 11),
                              child: AssetAnimatedIcon(AppAnimatedIcons.snggle_eyes, height: 30),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Locking...',
                              style: textTheme.bodyMedium!.copyWith(color: AppColors.body3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Future<void> runWhenUnlocked(NavigatorState navigatorState, FutureOr<void> Function() action) async {
    DialogRoute<bool>? lockingRoute = _lockingRouteExpando[navigatorState];
    while (lockingRoute != null) {
      bool lockReleasedBool = await lockingRoute.popped == true;
      if (lockReleasedBool == false) {
        return;
      }
      lockingRoute = _lockingRouteExpando[navigatorState];
    }

    if (navigatorState.mounted) {
      await action();
    }
  }

  static void setLocking(NavigatorState navigatorState, {required bool pendingBool}) {
    DialogRoute<bool>? existingRoute = _lockingRouteExpando[navigatorState];
    bool lockActiveBool = existingRoute?.isActive == true;

    if (pendingBool == false) {
      if (lockActiveBool) {
        navigatorState.removeRoute<bool>(existingRoute!, true);
      }
      return;
    }

    if (lockActiveBool) {
      return;
    }

    BuildContext context = navigatorState.context;
    DialogRoute<bool> lockingRoute = DialogRoute<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 1),
      animationStyle: AnimationStyle.noAnimation,
      builder: (_) => const CustomLockingDialog(),
    );

    _lockingRouteExpando[navigatorState] = lockingRoute;
    unawaited(navigatorState.push<bool>(lockingRoute).then<void>((_) {
      bool sameRouteBool = identical(_lockingRouteExpando[navigatorState], lockingRoute);
      if (sameRouteBool) {
        _lockingRouteExpando[navigatorState] = null;
      }
    }));
  }
}
