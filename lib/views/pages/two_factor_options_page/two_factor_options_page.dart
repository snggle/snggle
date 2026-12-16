import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:snggle/config/app_icons/app_icons.dart';
import 'package:snggle/shared/models/entries/entry_model.dart';
import 'package:snggle/shared/router/router.gr.dart';
import 'package:snggle/views/pages/bottom_navigation/entries_wrapper/totp_scan_qr_page/totp_scan_qr_page.dart';
import 'package:snggle/views/widgets/custom/custom_scaffold.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_dialog.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_dialog_option.dart';
import 'package:snggle/views/widgets/icons/asset_icon.dart';

@RoutePage()
class TwoFactorOptionsPage extends StatefulWidget {
  final bool totpExistsBool;
  final EntryModel? entryModel;

  const TwoFactorOptionsPage({
    required this.totpExistsBool,
    this.entryModel,
    super.key,
  });

  @override
  State<TwoFactorOptionsPage> createState() => _TwoFactorOptionsPageState();
}

class _TwoFactorOptionsPageState extends State<TwoFactorOptionsPage> {
  bool _pageContentHiddenBool = false;

  @override
  Widget build(BuildContext context) {
    if (_pageContentHiddenBool) {
      return const SizedBox.shrink();
    }

    return CustomScaffold(
      title: '',
      actions: <Widget>[
        InkWell(
          onTap: () => _showDiscardDialog(context),
          child: const Padding(
            padding: EdgeInsets.only(right: 6),
            child: AssetIcon(AppIcons.app_bar_close),
          ),
        ),
      ],
      body: Column(
        children: <Widget>[
          const Text(
            '2FA OPTIONS',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w500,
              letterSpacing: 4,
            ),
          ),
          const Spacer(flex: 60),
          TextButton(
            onPressed: () => _handleScanQrCodePressed(context),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AssetIcon(AppIcons.connect_wallet_qr, size: 144),
                SizedBox(height: 4),
                Text('SCAN QR CODE'),
              ],
            ),
          ),
          const Spacer(flex: 30),
          TextButton(
            onPressed: _handleManualInputPressed,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AssetIcon(AppIcons.keyboard_gradient, size: 144),
                SizedBox(height: 4),
                Text('MANUAL SECRET INPUT'),
              ],
            ),
          ),
          const Spacer(flex: 200),
        ],
      ),
    );
  }

  Future<void> _handleManualInputPressed() async {
    String? totpSecret = await AutoRouter.of(context).push<String>(
      TotpSecretRoute(
        totpExistsBool: widget.totpExistsBool,
        entryModel: widget.entryModel,
        hidePageContentVoidCallback: _hidePageContent,
      ),
    );

    bool newSecretPassedBool = mounted && totpSecret != null;
    if (newSecretPassedBool) {
      AutoRouter.of(context).pop<String>(totpSecret);
      return;
    }

    bool pageContentHiddenBool = mounted && _pageContentHiddenBool;
    if (pageContentHiddenBool) {
      setState(() => _pageContentHiddenBool = false);
    }
  }

  Future<void> _handleScanQrCodePressed(BuildContext context) async {
    String? totpSecret = await showDialog<String>(
      context: context,
      useRootNavigator: true,
      useSafeArea: false,
      builder: (BuildContext context) {
        return TotpScanQrPage(
          entryModel: widget.entryModel,
        );
      },
    );

    if (totpSecret != null) {
      AutoRouter.of(context).pop<String>(totpSecret);
    }
  }

  void _hidePageContent() {
    if (mounted) {
      setState(() => _pageContentHiddenBool = true);
    }
  }

  Future<void> _showDiscardDialog(BuildContext context) async {
    await showDialog(
      context: context,
      barrierColor: Colors.transparent,
      useRootNavigator: true,
      builder: (BuildContext context) => CustomDialog(
        title: 'Discard changes?',
        content: Text(
          widget.entryModel == null ? 'You will lose all data in this entry.' : 'You will lose all the changes made to this entry.',
          textAlign: TextAlign.center,
        ),
        options: <CustomDialogOption>[
          CustomDialogOption(
            label: 'Cancel',
            onPressed: () {},
          ),
          CustomDialogOption(
            label: 'Discard',
            onPressed: () => _closeEntryFlow(context),
          ),
        ],
      ),
    );
  }

  void _closeEntryFlow(BuildContext context) {
    Navigator.of(context, rootNavigator: true).popUntil(ModalRoute.withName(BottomNavigationRoute.name));
  }
}
