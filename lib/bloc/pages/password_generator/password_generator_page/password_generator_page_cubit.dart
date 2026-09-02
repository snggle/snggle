import 'package:cryptography_utils/cryptography_utils.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/password_generator/password_generator_page/password_generator_page_state.dart';
import 'package:snggle/bloc/pages/password_generator/password_preset_type.dart';

class PasswordGeneratorPageCubit extends Cubit<PasswordGeneratorPageState> {
  static const int maximumCustomPasswordLength = PasswordGeneratorPageState.maximumCustomPasswordLength;
  static const int minimumCustomPasswordLength = PasswordGeneratorPageState.minimumCustomPasswordLength;

  PasswordGeneratorPageCubit({
    required PasswordGeneratorConfig passwordGeneratorConfig,
    bool obscurePasswordBool = true,
  }) : super(
         PasswordGeneratorPageState.initial(
           passwordGeneratorConfig: passwordGeneratorConfig,
           obscurePasswordBool: obscurePasswordBool,
         ),
       );

  void applyCustomPasswordPreset() {
    bool regenerationRequiredBool = state.selectedPasswordPresetType == PasswordPresetType.custom && state.passwordUpdatedBool == false;
    if (regenerationRequiredBool) {
      generatePassword();
    }
  }

  void changePasswordPreset(PasswordPresetType passwordPresetType) {
    bool samePresetBool = state.selectedPasswordPresetType == passwordPresetType;
    if (samePresetBool) {
      return;
    }

    _generatePassword(state.copyWith(selectedPasswordPresetType: passwordPresetType));
  }

  void generatePassword() {
    _generatePassword(state);
  }

  void selectCustomPasswordPreset() {
    changePasswordPreset(PasswordPresetType.custom);
  }

  bool shouldWarnPassword() {
    bool generationPendingBool = state.password.isEmpty && state.generationAvailableBool;
    return generationPendingBool == false && state.passwordEntropy < PasswordPresetType.minimumGoodEntropy;
  }

  void toggleLowercase() {
    _updateAdvancedSettings(lowercaseBool: state.passwordGeneratorConfig.passwordCharactersConfig?.lowercase == false);
  }

  void toggleNumbers() {
    _updateAdvancedSettings(numbersBool: state.passwordGeneratorConfig.passwordCharactersConfig?.numbers == false);
  }

  void toggleObscurePassword() {
    emit(state.copyWith(obscurePasswordBool: state.obscurePasswordBool == false));
  }

  void toggleSpecial() {
    _updateAdvancedSettings(specialBool: state.passwordGeneratorConfig.passwordCharactersConfig?.special == false);
  }

  void toggleUppercase() {
    _updateAdvancedSettings(uppercaseBool: state.passwordGeneratorConfig.passwordCharactersConfig?.uppercase == false);
  }

  void updateCustomLength(String customPasswordLength) {
    bool matchingLengthBool = state.customPasswordLength == customPasswordLength;
    if (matchingLengthBool) {
      return;
    }

    PasswordGeneratorPageState passwordGeneratorPageState = state.copyWith(customPasswordLength: customPasswordLength);
    bool customPresetSelectedBool = state.selectedPasswordPresetType == PasswordPresetType.custom;
    if (customPresetSelectedBool) {
      _generatePassword(passwordGeneratorPageState);
    } else {
      emit(passwordGeneratorPageState);
    }
  }

  void _generatePassword(PasswordGeneratorPageState passwordGeneratorPageState) {
    PasswordGeneratorConfig passwordGeneratorConfig = passwordGeneratorPageState.passwordGeneratorConfig;
    int? length = passwordGeneratorPageState.setPasswordLength;
    bool invalidLengthBool = length == null;
    if (invalidLengthBool) {
      emit(
        passwordGeneratorPageState.copyWith(
          password: '',
          passwordEntropy: 0,
          checksumCharacterCount: 0,
          randomCharacterCount: 0,
        ),
      );
      return;
    }

    Password password = PasswordGenerator(passwordGeneratorConfig).generate(length);
    emit(
      passwordGeneratorPageState.copyWith(
        password: password.password,
        passwordEntropy: password.entropy,
        checksumCharacterCount: password.checksumCharacterCount,
        randomCharacterCount: password.randomCharacterCount,
      ),
    );
  }

  void _updateAdvancedSettings({bool? lowercaseBool, bool? uppercaseBool, bool? numbersBool, bool? specialBool}) {
    PasswordCharactersConfig? oldPasswordCharactersConfig = state.passwordGeneratorConfig.passwordCharactersConfig;
    bool fixedCharacterSetBool = oldPasswordCharactersConfig == null;
    if (fixedCharacterSetBool) {
      return;
    }

    bool nextLowercaseBool = lowercaseBool ?? oldPasswordCharactersConfig.lowercase;
    bool nextUppercaseBool = uppercaseBool ?? oldPasswordCharactersConfig.uppercase;
    bool nextNumbersBool = numbersBool ?? oldPasswordCharactersConfig.numbers;
    bool nextSpecialBool = specialBool ?? oldPasswordCharactersConfig.special;
    bool emptyCharacterSetBool = nextLowercaseBool == false && nextUppercaseBool == false && nextNumbersBool == false && nextSpecialBool == false;
    if (emptyCharacterSetBool) {
      return;
    }

    PasswordCharactersConfig newPasswordCharactersConfig = oldPasswordCharactersConfig.copyWith(
      lowercase: nextLowercaseBool,
      uppercase: nextUppercaseBool,
      numbers: nextNumbersBool,
      special: nextSpecialBool,
    );

    PasswordGeneratorConfig passwordGeneratorConfig = PasswordGeneratorConfig.advanced(newPasswordCharactersConfig);
    _generatePassword(state.copyWith(passwordGeneratorConfig: passwordGeneratorConfig));
  }
}
