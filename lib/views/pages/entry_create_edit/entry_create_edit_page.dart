import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/entry_create_edit/entry_create_edit_page/entry_create_edit_page_cubit.dart';
import 'package:snggle/bloc/pages/entry_create_edit/entry_create_edit_page/entry_create_edit_page_state.dart';
import 'package:snggle/config/app_colors.dart';
import 'package:snggle/config/app_icons/app_icons.dart';
import 'package:snggle/shared/models/entries/entry_model.dart';
import 'package:snggle/shared/router/router.gr.dart';
import 'package:snggle/shared/utils/filesystem_path.dart';
import 'package:snggle/views/pages/entry_create_edit/entry_page_type.dart';
import 'package:snggle/views/widgets/button/gradient_outlined_button.dart';
import 'package:snggle/views/widgets/custom/custom_scaffold.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_dialog.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_dialog_option.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_loading_dialog.dart';
import 'package:snggle/views/widgets/form/entry_form/entry_form.dart';
import 'package:snggle/views/widgets/generic/copy_wrapper.dart';
import 'package:snggle/views/widgets/generic/label_wrapper_vertical.dart';
import 'package:snggle/views/widgets/generic/scrollable_layout.dart';
import 'package:snggle/views/widgets/icons/asset_icon.dart';
import 'package:snggle/views/widgets/keyboard/keyboard_value_notifier.dart';
import 'package:snggle/views/widgets/keyboard/keyboard_visibility_builder.dart';
import 'package:snggle/views/widgets/qr/qr_result_scaffold.dart';
import 'package:snggle/views/widgets/tooltip/bottom_tooltip/bottom_tooltip_item.dart';

@RoutePage()
class EntryCreateEditPage extends StatefulWidget {
  final EntryPageType entryPageType;
  final FilesystemPath parentFilesystemPath;
  final bool? obscurePasswordBool;
  final Future<bool> Function(
    EntryModel entryModel,
    Future<void> creationRouteCompletedFuture,
  )?
  entryCreatedFunction;
  final EntryModel? entryModel;

  const EntryCreateEditPage({
    required this.entryPageType,
    required this.parentFilesystemPath,
    this.obscurePasswordBool = true,
    this.entryCreatedFunction,
    this.entryModel,
    super.key,
  });

  @override
  State<StatefulWidget> createState() => _EntryCreateEditPageState();
}

class _EntryCreateEditPageState extends State<EntryCreateEditPage> {
  final ScrollController scrollController = ScrollController();
  final KeyboardValueNotifier keyboardValueNotifier = KeyboardValueNotifier();

  late bool _obscurePasswordBool;

  late final EntryCreateEditPageCubit entryCreateEditPageCubit = EntryCreateEditPageCubit(
    parentFilesystemPath: widget.parentFilesystemPath,
    entryModel: widget.entryModel,
    entryPageType: widget.entryPageType,
  );

  @override
  void initState() {
    super.initState();
    _obscurePasswordBool = widget.obscurePasswordBool ?? true;
    entryCreateEditPageCubit.init();
  }

  @override
  void dispose() {
    scrollController.dispose();
    keyboardValueNotifier.dispose();
    entryCreateEditPageCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EntryCreateEditPageCubit, EntryCreateEditPageState>(
      bloc: entryCreateEditPageCubit,
      builder: (BuildContext context, EntryCreateEditPageState state) {
        return CustomScaffold(
          title: switch (widget.entryPageType) {
            EntryPageType.create => 'CREATE ENTRY',
            EntryPageType.edit => 'EDIT ENTRY',
          },
          popAvailableBool: false,
          customSystemPopCallback: _showDiscardDialog,
          customPopCallback: _showDiscardDialog,
          resizeToAvoidBottomInsetBool: true,
          body: KeyboardVisibilityBuilder(
            keyboardValueNotifier: keyboardValueNotifier,
            builder: ({required bool customKeyboardVisibleBool, required bool nativeKeyboardVisibleBool}) {
              bool anyKeyboardVisibleBool = customKeyboardVisibleBool || nativeKeyboardVisibleBool;
              bool finishButtonEnabledBool = state.loadingBool == false && state.entryNameEmptyBool == false && state.emailInvalidBool == false;

              return ScrollableLayout(
                scrollController: scrollController,
                bottomMarginVisibleBool: anyKeyboardVisibleBool == false,
                tooltipVisibleBool: anyKeyboardVisibleBool == false,
                tooltipItems: <Widget>[
                  BottomTooltipItem(
                    label: 'Save',
                    assetIconData: AppIcons.menu_save,
                    onTap: finishButtonEnabledBool ? _save : null,
                  ),
                ],
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    children: <Widget>[
                      EntryForm(
                        nameTextEditingController: entryCreateEditPageCubit.nameTextEditingController,
                        websiteTextEditingController: entryCreateEditPageCubit.websiteTextEditingController,
                        emailTextEditingController: entryCreateEditPageCubit.emailTextEditingController,
                        emailInvalidBool: state.emailInvalidBool,
                        usernameTextEditingController: entryCreateEditPageCubit.usernameTextEditingController,
                        passwordTextEditingController: entryCreateEditPageCubit.passwordTextEditingController,
                        readOnlyBool: false,
                        entryNameEmptyBool: state.entryNameEmptyBool,
                        obscurePasswordBool: _obscurePasswordBool,
                        onTogglePasswordVisibility: () => setState(() => _obscurePasswordBool = _obscurePasswordBool == false),
                        totpSectionWidget: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  'TOTP Secret Key',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.darkGrey),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () => _showTotpHintDialog(context),
                                    child: const Padding(
                                      padding: EdgeInsets.only(left: 5, right: 11),
                                      child: SizedBox(
                                        width: 34,
                                        height: 34,
                                        child: AssetIcon(AppIcons.help, size: 25),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Flexible(
                            child: GradientOutlinedButton.small(
                              width: 176,
                              label: state.totpExistsBool ? 'Overwrite 2FA' : 'Enable 2FA',
                              onPressed: _showTwoFactorOptions,
                            ),
                          ),
                          if (state.totpExistsBool) ...<Widget>[
                            const SizedBox(width: 12),
                            Flexible(
                              child: GradientOutlinedButton.small(
                                width: 176,
                                label: 'Display 2FA',
                                onPressed: _showTotpExport,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            GradientOutlinedButton.small(
                              width: 186,
                              label: 'Generate password',
                              onPressed: _showPasswordGeneratorPage,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            GradientOutlinedButton.small(
                              width: 186,
                              label: 'Generate password',
                              onPressed: _showPasswordGeneratorPage,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: anyKeyboardVisibleBool ? 40 : 100),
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

  void _save() {
    ModalRoute<dynamic>? entryRoute = ModalRoute.of(Navigator.of(context).context);
    bool routeUnavailableBool = entryRoute == null || entryRoute.isCurrent == false;
    if (routeUnavailableBool) {
      return;
    }

    CustomLoadingDialog.show<EntryModel?>(
      context: context,
      title: 'Saving...',
      futureFunction: () => _saveAndOpenDetails(entryRoute),
      onSuccess: (EntryModel? entryModel) {
        bool savedEntryAvailableBool = entryModel != null && mounted && entryRoute.isCurrent;
        if (savedEntryAvailableBool == false) {
          return;
        }

        bool newEntryBool = widget.entryPageType == EntryPageType.create;
        if (newEntryBool) {
          context.router.root.pop<EntryModel>(entryModel);
        } else {
          context.router.root.pop<bool>(true);
        }
      },
    );
  }

  Future<EntryModel?> _saveAndOpenDetails(ModalRoute<dynamic> modalRoute) async {
    EntryModel? entryModel = await entryCreateEditPageCubit.save();
    bool detailsUnavailableBool = entryModel == null || mounted == false || widget.entryPageType != EntryPageType.create;
    if (detailsUnavailableBool) {
      return entryModel;
    }

    Future<void> creationRouteCompletedFuture = modalRoute.completed.then<void>((_) {});
    bool detailsOpenedBool = await widget.entryCreatedFunction?.call(entryModel, creationRouteCompletedFuture) ?? true;

    return detailsOpenedBool ? entryModel : null;
  }

  Future<void> _showTwoFactorOptions() async {
    FocusScope.of(context).unfocus();

    String? totpSecret = await AutoRouter.of(context).push<String>(
      TwoFactorRoute(
        children: <PageRouteInfo>[
          TwoFactorOptionsRoute(entryModel: widget.entryModel, totpExistsBool: entryCreateEditPageCubit.state.totpExistsBool),
        ],
      ),
    );

    bool secretApplicableBool = mounted && totpSecret != null;
    if (secretApplicableBool) {
      entryCreateEditPageCubit.updateTotpSecret(totpSecret);
    }
  }

  void _showDiscardDialog() {
    String discardTitle = switch (widget.entryPageType) {
      EntryPageType.edit => 'Discard changes?',
      EntryPageType.create => 'Discard new entry?',
    };

    String discardMessage = switch (widget.entryPageType) {
      EntryPageType.edit => 'You will lose all changes made to this entry.',
      EntryPageType.create => 'You will lose all data in this entry.',
    };

    showDialog(
      context: context,
      useRootNavigator: true,
      builder: (BuildContext context) => CustomDialog(
        title: discardTitle,
        content: Text(
          discardMessage,
          textAlign: TextAlign.center,
        ),
        options: <CustomDialogOption>[
          CustomDialogOption(
            label: 'Cancel',
            onPressed: () {},
          ),
          CustomDialogOption(
            label: 'Discard',
            onPressed: () => context.router.root.pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _showPasswordGeneratorPage() async {
    String? generatedPassword = await AutoRouter.of(context).push<String>(
      const PasswordGeneratorWrapperRoute(),
    );

    bool passwordApplicableBool = mounted && generatedPassword != null;
    if (passwordApplicableBool) {
      entryCreateEditPageCubit.updatePassword(generatedPassword);
    }
  }

  void _showTotpHintDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      useRootNavigator: true,
      builder: (BuildContext context) => CustomDialog(
        title: '2 Factor Authentication\n',
        content: const Text(
          '2FA is an electronic authentication method in which a user is granted access to a service only after successfully presenting '
          'at least two distinct types of evidence (or factors) to an authentication mechanism. It prevents a single point of failure '
          '(e.g. leaked password) from compromising personal data.\n\n'
          'Time-based One-Time Password (TOTP) 2FA can be enabled by providing the TOTP secret, via QR code or manual input. '
          'Setting a new secret will overwrite the already existing one. Saving empty value in Manual Secret Input option will disable 2FA.',
          textAlign: TextAlign.center,
        ),
        options: <CustomDialogOption>[
          CustomDialogOption(label: 'Close', onPressed: () {}),
        ],
      ),
    );
  }

  Future<void> _showTotpExport() {
    Uri totpExportUri = entryCreateEditPageCubit.getTotpExportUri();
    String totpSecret = totpExportUri.queryParameters['secret'].toString();

    return showDialog<void>(
      context: context,
      useSafeArea: false,
      builder: (BuildContext context) {
        return QRResultScaffold.fromPlaintext(
          title: 'Export TOTP Secret',
          plaintext: totpExportUri.toString(),
          customPopCallback: () => Navigator.of(context).pop(),
          child: LabelWrapperVertical(
            label: '',
            bottomBorderVisibleBool: false,
            child: CopyWrapper(
              value: totpSecret,
              obscureContentBool: true,
              copyWrapperBuilder: (BuildContext context) {
                return Text(totpSecret);
              },
            ),
          ),
        );
      },
    );
  }
}
