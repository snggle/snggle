import 'package:auto_route/auto_route.dart';
import 'package:cryptography_utils/cryptography_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/password_generator/password_generator_page/password_generator_page_cubit.dart';
import 'package:snggle/bloc/pages/password_generator/password_generator_page/password_generator_page_state.dart';
import 'package:snggle/bloc/pages/password_generator/password_preset_type.dart';
import 'package:snggle/config/app_colors.dart';
import 'package:snggle/config/app_icons/app_icons.dart';
import 'package:snggle/shared/router/router.gr.dart';
import 'package:snggle/shared/utils/formatters/custom_password_length_input_formatter.dart';
import 'package:snggle/views/widgets/button/gradient_outlined_button.dart';
import 'package:snggle/views/widgets/custom/custom_scaffold.dart';
import 'package:snggle/views/widgets/custom/custom_single_select_menu.dart';
import 'package:snggle/views/widgets/custom/custom_text_field.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_dialog.dart';
import 'package:snggle/views/widgets/custom/dialog/custom_dialog_option.dart';
import 'package:snggle/views/widgets/custom/password_character_checkbox.dart';
import 'package:snggle/views/widgets/generic/error_message_list_tile.dart';
import 'package:snggle/views/widgets/generic/label_wrapper_vertical.dart';
import 'package:snggle/views/widgets/generic/scrollable_layout.dart';
import 'package:snggle/views/widgets/icons/asset_icon.dart';
import 'package:snggle/views/widgets/keyboard/keyboard_value_notifier.dart';
import 'package:snggle/views/widgets/keyboard/keyboard_visibility_builder.dart';
import 'package:snggle/views/widgets/tooltip/bottom_tooltip/bottom_tooltip_item.dart';

@RoutePage()
class PasswordGeneratorPage extends StatefulWidget {
  final PasswordGeneratorConfig passwordGeneratorConfig;
  final bool obscurePasswordBool;

  const PasswordGeneratorPage({
    required this.passwordGeneratorConfig,
    this.obscurePasswordBool = true,
    super.key,
  });

  @override
  State<StatefulWidget> createState() => _PasswordGeneratorPageState();
}

class _PasswordGeneratorPageState extends State<PasswordGeneratorPage> {
  final FocusNode customPasswordLengthFocusNode = FocusNode();
  final KeyboardValueNotifier keyboardValueNotifier = KeyboardValueNotifier();
  final ScrollController scrollController = ScrollController();
  final TextEditingController customPasswordLengthTextEditingController = TextEditingController();
  final TextEditingController passwordTextEditingController = TextEditingController();

  late final PasswordGeneratorPageCubit passwordGeneratorPageCubit;

  @override
  void initState() {
    super.initState();
    passwordGeneratorPageCubit = PasswordGeneratorPageCubit(
      passwordGeneratorConfig: widget.passwordGeneratorConfig,
      obscurePasswordBool: widget.obscurePasswordBool,
    );
    customPasswordLengthFocusNode.addListener(_handleLengthFocus);
    passwordGeneratorPageCubit.generatePassword();
  }

  @override
  void dispose() {
    customPasswordLengthFocusNode.removeListener(_handleLengthFocus);
    scrollController.dispose();
    keyboardValueNotifier.dispose();
    customPasswordLengthTextEditingController.dispose();
    passwordTextEditingController.dispose();
    customPasswordLengthFocusNode.dispose();
    passwordGeneratorPageCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    TextTheme textTheme = Theme.of(context).textTheme;

    return BlocBuilder<PasswordGeneratorPageCubit, PasswordGeneratorPageState>(
      bloc: passwordGeneratorPageCubit,
      builder: (BuildContext context, PasswordGeneratorPageState state) {
        bool passwordChangedBool = passwordTextEditingController.text != state.password;
        if (passwordChangedBool) {
          passwordTextEditingController.text = state.password;
        }
        bool customLengthChangedBool = customPasswordLengthTextEditingController.text != state.customPasswordLength;
        if (customLengthChangedBool) {
          customPasswordLengthTextEditingController.text = state.customPasswordLength;
        }

        PasswordCharactersConfig? passwordCharactersConfig = state.passwordGeneratorConfig.passwordCharactersConfig;
        bool characterSetEditableBool = passwordCharactersConfig != null;
        bool checksumEnabledBool = state.passwordGeneratorConfig.checksumEnabled;
        return CustomScaffold(
          title: 'GENERATE PASSWORD',
          resizeToAvoidBottomInsetBool: true,
          actions: <Widget>[
            IconButton(
              tooltip: 'Use a photo to generate a password',
              onPressed: state.generationAvailableBool ? _getEntropyFromImage : null,
              icon: Icon(
                Icons.photo_camera_outlined,
                size: 22,
                color: AppColors.body1,
              ),
            ),
          ],
          body: KeyboardVisibilityBuilder(
            keyboardValueNotifier: keyboardValueNotifier,
            builder: ({required bool customKeyboardVisibleBool, required bool nativeKeyboardVisibleBool}) {
              bool anyKeyboardVisibleBool = customKeyboardVisibleBool || nativeKeyboardVisibleBool;
              bool keyboardHiddenBool = anyKeyboardVisibleBool == false;
              bool confirmButtonActiveBool = state.passwordUpdatedBool;

              return ScrollableLayout(
                scrollController: scrollController,
                bottomMarginVisibleBool: anyKeyboardVisibleBool == false,
                tooltipVisibleBool: anyKeyboardVisibleBool == false,
                tooltipItems: <Widget>[
                  BottomTooltipItem(
                    label: 'Confirm',
                    assetIconData: AppIcons.menu_save,
                    onTap: confirmButtonActiveBool ? _initConfirm : null,
                  ),
                ],
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    return SingleChildScrollView(
                      controller: scrollController,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight),
                        child: IntrinsicHeight(
                          child: Column(
                            children: <Widget>[
                              if (characterSetEditableBool) ...<Widget>[
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    'Password Characters',
                                    style: textTheme.bodyMedium?.copyWith(color: AppColors.darkGrey),
                                  ),
                                ),
                                PasswordCharacterCheckbox(
                                  title: 'Lowercase letters',
                                  selectedBool: passwordCharactersConfig.lowercase,
                                  onTapVoidCallback: passwordGeneratorPageCubit.toggleLowercase,
                                ),
                                PasswordCharacterCheckbox(
                                  title: 'Uppercase letters',
                                  selectedBool: passwordCharactersConfig.uppercase,
                                  onTapVoidCallback: passwordGeneratorPageCubit.toggleUppercase,
                                ),
                                PasswordCharacterCheckbox(
                                  title: 'Numbers',
                                  selectedBool: passwordCharactersConfig.numbers,
                                  onTapVoidCallback: passwordGeneratorPageCubit.toggleNumbers,
                                ),
                                Stack(
                                  children: <Widget>[
                                    Padding(
                                      padding: const EdgeInsets.only(right: 44),
                                      child: PasswordCharacterCheckbox(
                                        title: 'Special characters',
                                        selectedBool: passwordCharactersConfig.special,
                                        onTapVoidCallback: passwordGeneratorPageCubit.toggleSpecial,
                                      ),
                                    ),
                                    Positioned(
                                      top: 0,
                                      bottom: 0,
                                      right: 10,
                                      child: Center(
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            onTap: _showCharactersHint,
                                            child: const SizedBox(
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
                                const SizedBox(height: 6),
                              ],
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  'Password Security and Length',
                                  style: textTheme.bodyMedium?.copyWith(color: AppColors.darkGrey),
                                ),
                              ),
                              CustomSingleSelectMenu<PasswordPresetType>(
                                selectedValue: state.selectedPasswordPresetType,
                                options: PasswordPresetType.values,
                                onSelected: _handleLengthChanged,
                                itemBuilder: (BuildContext context, PasswordPresetType passwordPresetType) {
                                  bool customFieldBool = passwordPresetType == PasswordPresetType.custom;
                                  Color passwordColor = _getPresetColor(passwordPresetType);

                                  return Row(
                                    children: <Widget>[
                                      Text(
                                        passwordPresetType.displayName,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: passwordColor,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 22),
                                        child: Text(
                                          '\u2022',
                                          style: textTheme.bodyMedium?.copyWith(color: AppColors.body3),
                                        ),
                                      ),
                                      if (customFieldBool) ...<Widget>[
                                        SizedBox(
                                          width: 44,
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.6)),
                                            ),
                                            child: CustomTextField(
                                              readOnlyBool: false,
                                              textEditingController: customPasswordLengthTextEditingController,
                                              focusNode: customPasswordLengthFocusNode,
                                              inputBorder: InputBorder.none,
                                              inputFormatters: <TextInputFormatter>[
                                                CustomPasswordLengthInputFormatter(
                                                  maximumLength: PasswordGeneratorPageState.maximumCustomPasswordLength,
                                                ),
                                              ],
                                              keyboardType: TextInputType.number,
                                              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
                                              obscureTextBool: false,
                                              onChanged: passwordGeneratorPageCubit.updateCustomLength,
                                            ),
                                          ),
                                        ),
                                      ],
                                      Flexible(
                                        child: Text(
                                          _getLengthDescription(state, passwordPresetType),
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodyMedium?.copyWith(color: AppColors.body3),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              AnimatedOpacity(
                                opacity:
                                    state.customPasswordLength.isNotEmpty &&
                                        state.customPasswordLengthInvalidBool &&
                                        state.selectedPasswordPresetType == PasswordPresetType.custom
                                    ? 1.0
                                    : 0.0,
                                duration: const Duration(milliseconds: 150),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 40),
                                  child: ErrorMessageListTile(
                                    message: 'Password length must be at least 4',
                                  ),
                                ),
                              ),
                              if (keyboardHiddenBool) ...<Widget>[
                                const Spacer(),
                                SizedBox(
                                  width: double.infinity,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: <Widget>[
                                      GradientOutlinedButton.small(
                                        width: 176,
                                        label: 'Re-roll',
                                        icon: const AssetIcon(AppIcons.dice),
                                        onPressed: confirmButtonActiveBool ? passwordGeneratorPageCubit.generatePassword : null,
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: LabelWrapperVertical.textField(
                                    label: 'Password',
                                    labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkGrey),
                                    labelPadding: EdgeInsets.zero,
                                    child: CustomTextField(
                                      readOnlyBool: true,
                                      enableInteractiveSelectionBool: true,
                                      textEditingController: passwordTextEditingController,
                                      inputBorder: InputBorder.none,
                                      keyboardType: TextInputType.text,
                                      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
                                      obscureTextBool: state.obscurePasswordBool,
                                      suffixWidget: InkWell(
                                        onTap: passwordGeneratorPageCubit.toggleObscurePassword,
                                        child: Padding(
                                          padding: const EdgeInsets.only(right: 6),
                                          child: AssetIcon(
                                            state.obscurePasswordBool ? AppIcons.details_hide : AppIcons.details_show,
                                          ),
                                        ),
                                      ),
                                      suffixWidgetConstraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Row(
                                    children: <Widget>[
                                      Text(
                                        confirmButtonActiveBool ? 'Entropy: ${state.passwordEntropy.toStringAsFixed(1)} bits' : 'Entropy: N/A',
                                        style: textTheme.bodySmall?.copyWith(color: AppColors.darkGrey),
                                      ),
                                      if (checksumEnabledBool) ...<Widget>[
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                          child: Text(
                                            '\u2022',
                                            style: textTheme.bodySmall?.copyWith(color: AppColors.body3),
                                          ),
                                        ),
                                        Text(
                                          confirmButtonActiveBool ? 'Random: ${state.randomCharacterCount}' : 'Random: N/A',
                                          style: textTheme.bodySmall?.copyWith(color: AppColors.darkGrey),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 12),
                                          child: Text(
                                            '\u2022',
                                            style: textTheme.bodySmall?.copyWith(color: AppColors.body3),
                                          ),
                                        ),
                                        Text(
                                          confirmButtonActiveBool ? 'Checksum: ${state.checksumCharacterCount}' : 'Checksum: N/A',
                                          style: textTheme.bodySmall?.copyWith(color: AppColors.darkGrey),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: <Widget>[
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: Material(
                                            color: Colors.transparent,
                                            child: InkWell(
                                              onTap: _showSecurityHint,
                                              child: const SizedBox(
                                                width: 34,
                                                height: 34,
                                                child: AssetIcon(AppIcons.help, size: 25),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              SizedBox(height: anyKeyboardVisibleBool ? 40 : 100),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _cancelLengthFocus() {
    customPasswordLengthFocusNode.unfocus();
  }

  void _confirm() {
    bool passwordUnavailableBool = passwordGeneratorPageCubit.state.passwordUpdatedBool == false;
    if (passwordUnavailableBool) {
      return;
    }
    AutoRouter.of(context).parent<StackRouter>()?.pop<String>(passwordGeneratorPageCubit.state.password);
  }

  Future<void> _getEntropyFromImage() async {
    Uint8List? imageEntropy = await AutoRouter.of(context).push<Uint8List>(const CameraCaptureRoute());
    bool captureCompletedBool = mounted && imageEntropy != null;
    if (captureCompletedBool) {
      passwordGeneratorPageCubit.generateFromImage(imageEntropy);
    }
  }

  String _getLengthDescription(PasswordGeneratorPageState state, PasswordPresetType passwordPresetType) {
    bool customPresetBool = passwordPresetType == PasswordPresetType.custom;
    if (customPresetBool) {
      return '(${PasswordGeneratorPageCubit.minimumCustomPasswordLength} - ${PasswordGeneratorPageCubit.maximumCustomPasswordLength}) characters';
    }

    int? length = state.calculatePasswordLength(passwordPresetType);
    return length == null ? 'N/A characters' : '$length characters';
  }

  Color _getPresetColor(PasswordPresetType passwordPresetType) {
    switch (passwordPresetType) {
      case PasswordPresetType.excellent:
        return AppColors.excellent;
      case PasswordPresetType.magnificent:
        return AppColors.magnificent;
      case PasswordPresetType.good:
      case PasswordPresetType.custom:
        return AppColors.body3;
    }
  }

  void _handleLengthChanged(PasswordPresetType passwordPresetType) {
    bool customPresetBool = passwordPresetType == PasswordPresetType.custom;
    if (customPresetBool) {
      passwordGeneratorPageCubit.selectCustomPasswordPreset();
      _requestLengthFocus();
      return;
    }

    bool customLengthFocusedBool = customPasswordLengthFocusNode.hasFocus;
    if (customLengthFocusedBool) {
      _cancelLengthFocus();
    }

    passwordGeneratorPageCubit.changePasswordPreset(passwordPresetType);
  }

  void _handleLengthFocus() {
    bool customLengthFocusedBool = customPasswordLengthFocusNode.hasFocus;
    if (customLengthFocusedBool) {
      passwordGeneratorPageCubit.selectCustomPasswordPreset();
      return;
    }

    passwordGeneratorPageCubit.applyCustomPasswordPreset();
  }

  Future<void> _initConfirm() async {
    bool passwordUnavailableBool = passwordGeneratorPageCubit.state.passwordUpdatedBool == false;
    if (passwordUnavailableBool) {
      return;
    }

    bool weakPasswordBool = passwordGeneratorPageCubit.shouldWarnPassword();

    if (weakPasswordBool) {
      await _showWeakPasswordDialog();
    } else {
      _confirm();
    }
  }

  void _requestLengthFocus() {
    customPasswordLengthFocusNode.requestFocus();
  }

  Future<void> _showCharactersHint() async {
    await showDialog(
      context: context,
      barrierColor: Colors.transparent,
      useRootNavigator: true,
      builder: (BuildContext context) => CustomDialog(
        title: 'Special characters\n',
        content: const Text(
          'The following special characters may be included in a password:'
          '\n!"#\$%&\'()*+, -./:;<=>?@[\\]^_`{|}~',
          textAlign: TextAlign.center,
        ),
        options: <CustomDialogOption>[
          CustomDialogOption(label: 'Close', onPressed: () {}),
        ],
      ),
    );
  }

  Future<void> _showSecurityHint() async {
    await showDialog(
      context: context,
      barrierColor: Colors.transparent,
      useRootNavigator: true,
      builder: (BuildContext context) => CustomDialog(
        title: 'Password security\n',
        content: const Text(
          'Password entropy is used to estimate password strength. The higher the entropy, the more difficult it is to guess a password through brute-force attacks.'
          '\n\nWe recognize the following levels of password security:'
          '\nUnsafe: below 80 security bits'
          '\nWeak: 80-112 security bits'
          '\nGood: 112-128 security bits'
          '\nExcellent: 128-256 security bits'
          '\nMagnificent: 256+ security bits'
          '\n\nDisambiguated Character Set (SIP-2 standard) lowers the risk of transcription errors and ensures the password remains safe with at least 112 bits of entropy within the total length of 20 characters, including checksum.',
          textAlign: TextAlign.center,
        ),
        options: <CustomDialogOption>[
          CustomDialogOption(
            label: 'Close',
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Future<void> _showWeakPasswordDialog() async {
    await showDialog(
      context: context,
      barrierColor: Colors.transparent,
      useRootNavigator: true,
      builder: (BuildContext context) => CustomDialog(
        title: 'Insecure password\n',
        content: const Text(
          'This password may have insufficient security\n'
          'and be susceptible to brute-force attacks.\n'
          'Are you sure you want to use this password?',
          textAlign: TextAlign.center,
        ),
        options: <CustomDialogOption>[
          CustomDialogOption(
            label: 'Cancel',
            onPressed: () {},
          ),
          CustomDialogOption(
            label: 'Confirm',
            onPressed: _confirm,
          ),
        ],
      ),
    );
  }
}
