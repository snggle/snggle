import 'package:cryptography_utils/cryptography_utils.dart';
import 'package:equatable/equatable.dart';
import 'package:snggle/bloc/pages/password_generator/password_preset_type.dart';

class PasswordGeneratorPageState extends Equatable {
  static const int maximumCustomPasswordLength = 256;
  static const int minimumCustomPasswordLength = 4;

  final int checksumCharacterCount;
  final String customPasswordLength;
  final String password;
  final double passwordEntropy;
  final int randomCharacterCount;
  final PasswordGeneratorConfig passwordGeneratorConfig;
  final PasswordPresetType selectedPasswordPresetType;
  final bool obscurePasswordBool;

  const PasswordGeneratorPageState({
    required this.checksumCharacterCount,
    required this.customPasswordLength,
    required this.password,
    required this.passwordEntropy,
    required this.randomCharacterCount,
    required this.passwordGeneratorConfig,
    required this.selectedPasswordPresetType,
    this.obscurePasswordBool = true,
  });

  factory PasswordGeneratorPageState.initial({
    required PasswordGeneratorConfig passwordGeneratorConfig,
    bool obscurePasswordBool = true,
  }) {
    return PasswordGeneratorPageState(
      passwordGeneratorConfig: passwordGeneratorConfig,
      selectedPasswordPresetType: PasswordPresetType.excellent,
      customPasswordLength: '',
      password: '',
      passwordEntropy: 0,
      checksumCharacterCount: 0,
      randomCharacterCount: 0,
      obscurePasswordBool: obscurePasswordBool,
    );
  }

  PasswordGeneratorPageState copyWith({
    PasswordGeneratorConfig? passwordGeneratorConfig,
    PasswordPresetType? selectedPasswordPresetType,
    String? customPasswordLength,
    String? password,
    double? passwordEntropy,
    int? checksumCharacterCount,
    int? randomCharacterCount,
    bool? obscurePasswordBool,
  }) {
    return PasswordGeneratorPageState(
      passwordGeneratorConfig: passwordGeneratorConfig ?? this.passwordGeneratorConfig,
      selectedPasswordPresetType: selectedPasswordPresetType ?? this.selectedPasswordPresetType,
      customPasswordLength: customPasswordLength ?? this.customPasswordLength,
      password: password ?? this.password,
      passwordEntropy: passwordEntropy ?? this.passwordEntropy,
      checksumCharacterCount: checksumCharacterCount ?? this.checksumCharacterCount,
      randomCharacterCount: randomCharacterCount ?? this.randomCharacterCount,
      obscurePasswordBool: obscurePasswordBool ?? this.obscurePasswordBool,
    );
  }

  int? calculatePasswordLength(PasswordPresetType passwordPresetType) {
    int? entropyTarget = passwordPresetType.entropyTarget;
    return entropyTarget == null ? null : passwordGeneratorConfig.minimumLengthForEntropy(entropyTarget);
  }

  bool get customPasswordLengthInvalidBool {
    int? length = int.tryParse(customPasswordLength);
    return length == null || length < minimumCustomPasswordLength || length > maximumCustomPasswordLength;
  }

  bool get generationAvailableBool => setPasswordLength != null;

  bool get passwordUpdatedBool => generationAvailableBool && password.isNotEmpty && password.length == setPasswordLength;

  int? get setPasswordLength => selectedPasswordPresetType == PasswordPresetType.custom
      ? (customPasswordLengthInvalidBool ? null : int.parse(customPasswordLength))
      : calculatePasswordLength(selectedPasswordPresetType);

  @override
  List<Object?> get props => <Object?>[
    passwordGeneratorConfig,
    selectedPasswordPresetType,
    customPasswordLength,
    password,
    passwordEntropy,
    checksumCharacterCount,
    randomCharacterCount,
    obscurePasswordBool,
  ];
}
