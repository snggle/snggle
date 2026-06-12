import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';

@RoutePage(name: 'TwoFactorRoute')
class TwoFactorWrapper extends StatelessWidget {
  const TwoFactorWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return const AutoRouter();
  }
}
