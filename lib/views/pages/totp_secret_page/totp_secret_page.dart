import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/totp_secret_page/totp_secret_page_cubit.dart';
import 'package:snggle/bloc/pages/totp_secret_page/totp_secret_page_state.dart';
import 'package:snggle/config/app_colors.dart';
import 'package:snggle/config/app_icons/app_icons.dart';
import 'package:snggle/shared/models/entries/entry_model.dart';
import 'package:snggle/shared/router/router.gr.dart';
import 'package:snggle/views/widgets/custom/custom_scaffold.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_dialog.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_dialog_option.dart';
import 'package:snggle/views/widgets/form/entry_form/entry_form_field.dart';
import 'package:snggle/views/widgets/generic/error_message_list_tile.dart';
import 'package:snggle/views/widgets/generic/scrollable_layout.dart';
import 'package:snggle/views/widgets/icons/asset_icon.dart';
import 'package:snggle/views/widgets/keyboard/keyboard_value_notifier.dart';
import 'package:snggle/views/widgets/keyboard/keyboard_visibility_builder.dart';
import 'package:snggle/views/widgets/tooltip/bottom_tooltip/bottom_tooltip_item.dart';

@RoutePage()
class TotpSecretPage extends StatefulWidget {
  final bool totpExistsBool;
  final EntryModel? entryModel;
  final VoidCallback hidePageContentVoidCallback;

  const TotpSecretPage({
    required this.totpExistsBool,
    required this.entryModel,
    required this.hidePageContentVoidCallback,
    super.key,
  });

  @override
  State<TotpSecretPage> createState() => _TotpSecretPageState();
}

class _TotpSecretPageState extends State<TotpSecretPage> {
  final ScrollController scrollController = ScrollController();
  final KeyboardValueNotifier keyboardValueNotifier = KeyboardValueNotifier();
  final TotpSecretPageCubit totpSecretPageCubit = TotpSecretPageCubit();

  bool _obscureSecretBool = true;

  @override
  void dispose() {
    scrollController.dispose();
    keyboardValueNotifier.dispose();
    totpSecretPageCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TotpSecretPageCubit, TotpSecretPageState>(
      bloc: totpSecretPageCubit,
      builder: (BuildContext context, TotpSecretPageState state) {
        return CustomScaffold(
          title: 'Manual Secret Input',
          popAvailableBool: false,
          customPopCallback: _handleBackPressed,
          resizeToAvoidBottomInsetBool: true,
          actions: <Widget>[
            InkWell(
              onTap: _showDiscardDialog,
              child: const Padding(
                padding: EdgeInsets.only(right: 6),
                child: AssetIcon(
                  AppIcons.app_bar_close,
                ),
              ),
            ),
          ],
          body: KeyboardVisibilityBuilder(
            keyboardValueNotifier: keyboardValueNotifier,
            builder: ({required bool customKeyboardVisibleBool, required bool nativeKeyboardVisibleBool}) {
              bool keyboardVisibleBool = customKeyboardVisibleBool || nativeKeyboardVisibleBool;

              return ScrollableLayout(
                scrollController: scrollController,
                bottomMarginVisibleBool: keyboardVisibleBool == false,
                tooltipVisibleBool: keyboardVisibleBool == false,
                tooltipItems: <Widget>[
                  BottomTooltipItem(
                    label: 'Confirm',
                    assetIconData: AppIcons.menu_save,
                    onTap: state.secretInvalidBool ? null : _confirm,
                  ),
                ],
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    children: <Widget>[
                      EntryFormField(
                        label: 'TOTP Secret Key',
                        textEditingController: totpSecretPageCubit.secretTextEditingController,
                        readOnlyBool: false,
                        obscureTextBool: _obscureSecretBool,
                        tapToCopyBool: false,
                        suffixWidget: InkWell(
                          onTap: _toggleSecretVisibility,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: AssetIcon(_obscureSecretBool ? AppIcons.details_hide : AppIcons.details_show),
                          ),
                        ),
                        suffixWidgetConstraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                      ),
                      if (state.secretInvalidBool)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: ErrorMessageListTile(message: 'Secret is invalid'),
                        ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _confirm() async {
    String? totpSecret = totpSecretPageCubit.confirm();
    bool secretInvalidBool = totpSecret == null;
    if (secretInvalidBool) {
      return;
    }

    bool removalRequestedBool = widget.totpExistsBool && totpSecret.isEmpty;
    if (removalRequestedBool) {
      _showDisableTotpDialog();
    } else {
      await _returnSecret(totpSecret);
    }
  }

  void _handleBackPressed() {
    bool secretInputEmptyBool = totpSecretPageCubit.isSecretInputEmpty();
    if (secretInputEmptyBool) {
      AutoRouter.of(context).pop<String>();
    } else {
      _showDiscardNewSecretDialog();
    }
  }

  Future<void> _returnSecret(String totpSecret) async {
    ModalRoute<dynamic>? secretRoute = ModalRoute.of(context);
    widget.hidePageContentVoidCallback();
    await WidgetsBinding.instance.endOfFrame;

    bool secretRouteActiveBool = mounted && secretRoute?.isCurrent == true;
    if (secretRouteActiveBool) {
      AutoRouter.of(context).pop<String>(totpSecret);
    }
  }

  void _showDisableTotpDialog() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      useRootNavigator: true,
      builder: (BuildContext context) => CustomDialog(
        title: 'Disabling 2FA',
        content: const Text(
          'Saving an empty secret will disable 2FA.\n'
          'You may lose access to the service.\n'
          'Are you sure you want to continue?',
          textAlign: TextAlign.center,
        ),
        options: <CustomDialogOption>[
          CustomDialogOption(
            label: 'Cancel',
            onPressed: () {},
          ),
          CustomDialogOption(
            label: 'Confirm',
            onPressed: () => _returnSecret(''),
          ),
        ],
      ),
    );
  }

  void _showDiscardNewSecretDialog() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      useRootNavigator: true,
      builder: (BuildContext dialogContext) => CustomDialog(
        title: 'Discard new 2FA?',
        content: const Text(
          'You will lose the secret you entered.',
          textAlign: TextAlign.center,
        ),
        options: <CustomDialogOption>[
          CustomDialogOption(label: 'Cancel', onPressed: () {}),
          CustomDialogOption(label: 'Discard', onPressed: () => AutoRouter.of(context).pop<String>()),
        ],
      ),
    );
  }

  Future<void> _showDiscardDialog() async {
    await showDialog(
      context: context,
      barrierColor: AppColors.body2.withValues(alpha: 0.3),
      useRootNavigator: true,
      builder: (BuildContext context) => CustomDialog(
        backgroundColor: AppColors.body2.withValues(alpha: 0.5),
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
            onPressed: _closeEntry,
          ),
        ],
      ),
    );
  }

  void _closeEntry() {
    Navigator.of(context, rootNavigator: true).popUntil(ModalRoute.withName(BottomNavigationRoute.name));
  }

  void _toggleSecretVisibility() {
    setState(() => _obscureSecretBool = _obscureSecretBool == false);
  }
}
