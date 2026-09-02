import 'package:cryptography_utils/cryptography_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snggle/bloc/pages/password_generator/password_generator_page/password_generator_page_cubit.dart';
import 'package:snggle/bloc/pages/password_generator/password_generator_page/password_generator_page_state.dart';
import 'package:snggle/bloc/pages/password_generator/password_preset_type.dart';

void main() {
  late PasswordGeneratorPageCubit actualPasswordGeneratorPageCubit;

  tearDown(() async {
    await actualPasswordGeneratorPageCubit.close();
  });

  group('Tests of PasswordGeneratorPageCubit initialization', () {
    test('Should [return default state] if [ASCII config provided and visibility omitted]', () {
      // Act
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii());

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.ascii(),
        selectedPasswordPresetType: PasswordPresetType.excellent,
        obscurePasswordBool: true,
      );

      expect(actualPasswordGeneratorPageCubit.state, expectedPasswordGeneratorPageState);
      expect(actualPasswordGeneratorPageCubit.state.passwordUpdatedBool, false);
    });

    test('Should [use provided settings] if [character set ASCII and visibility provided]', () {
      // Act
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(
        passwordGeneratorConfig: PasswordGeneratorConfig.ascii(),
        obscurePasswordBool: false,
      );

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.ascii(),
        selectedPasswordPresetType: PasswordPresetType.excellent,
        obscurePasswordBool: false,
      );

      expect(actualPasswordGeneratorPageCubit.state, expectedPasswordGeneratorPageState);
    });

    test('Should [use provided settings] if [character set SIP-2 and visibility provided]', () {
      // Act
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(
        passwordGeneratorConfig: PasswordGeneratorConfig.sip2(),
        obscurePasswordBool: false,
      );

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.sip2(),
        selectedPasswordPresetType: PasswordPresetType.excellent,
        obscurePasswordBool: false,
      );

      expect(actualPasswordGeneratorPageCubit.state, expectedPasswordGeneratorPageState);
    });

    test('Should [use provided settings] if [character set ADVANCED and visibility provided]', () {
      // Act
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(
        passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()),
        obscurePasswordBool: false,
      );

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()),
        selectedPasswordPresetType: PasswordPresetType.excellent,
        obscurePasswordBool: false,
      );

      expect(actualPasswordGeneratorPageCubit.state, expectedPasswordGeneratorPageState);
    });
  });

  group('Tests of PasswordGeneratorPageCubit.generatePassword()', () {
    test('Should [generate EXCELLENT ASCII password] if [ASCII config provided]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii());

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.generatePassword();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 131.09177703355275);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 20);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.ascii());
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 20);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
      expect(actualPasswordGeneratorPageState.password, matches(RegExp(r'^[\x21-\x7e]+$')));
    });

    test('Should [generate SIP-2 password] if [SIP-2 config provided]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2());

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.generatePassword();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 2);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 132);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 22);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.sip2());
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 24);
      expect(actualPasswordGeneratorPageState.password, matches(RegExp(r'^[!+\-0-9=@A-HJ-NP-Za-km-z]+$')));
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
    });

    test('Should [generate lowercase-only password] if [ADVANCED config enables only lowercase]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(
        passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig(uppercase: false, numbers: false, special: false)),
      );

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.generatePassword();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 131.6123121079506);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 28);
      expect(
        actualPasswordGeneratorPageState.passwordGeneratorConfig,
        PasswordGeneratorConfig.advanced(PasswordCharactersConfig(uppercase: false, numbers: false, special: false)),
      );
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 28);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
      expect(actualPasswordGeneratorPageState.password, matches(RegExp(r'^[a-z]+$')));
    });

    test('Should [regenerate password and preserve settings] if [custom SIP-2 password configured]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..selectCustomPasswordPreset()
        ..updateCustomLength('24')
        ..toggleObscurePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.generatePassword();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.password, isNot(actualPreviousPasswordPageState.password));
      expect(actualPasswordGeneratorPageState.password.length, 24);
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 2);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '24');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 132);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 22);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.sip2());
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, false);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
    });

    test('Should [keep password EMPTY] if [custom length INVALID]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii())
        ..generatePassword()
        ..selectCustomPasswordPreset()
        ..updateCustomLength('3');

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.generatePassword();

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '3',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.ascii(),
        selectedPasswordPresetType: PasswordPresetType.custom,
        obscurePasswordBool: true,
      );

      expect(actualPasswordGeneratorPageCubit.state, expectedPasswordGeneratorPageState);
      expect(actualPasswordGeneratorPageCubit.state.password, '');
      expect(actualPasswordGeneratorPageCubit.state.passwordEntropy, 0);
      expect(actualPasswordGeneratorPageCubit.state.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageCubit.state.randomCharacterCount, 0);
      expect(actualPasswordGeneratorPageCubit.state.passwordUpdatedBool, false);
    });
  });

  group('Tests of PasswordGeneratorPageCubit.changePasswordPreset()', () {
    setUp(() {
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii());
    });

    test('Should [select GOOD preset] if [GOOD preset selected]', () {
      // Arrange
      actualPasswordGeneratorPageCubit.generatePassword();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.changePasswordPreset(PasswordPresetType.good);
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 117.98259933019747);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 18);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.ascii());
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.good);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 18);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
    });

    test('Should [select MAGNIFICENT preset] if [MAGNIFICENT preset selected]', () {
      // Arrange
      actualPasswordGeneratorPageCubit.generatePassword();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.changePasswordPreset(PasswordPresetType.magnificent);
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 262.1835540671055);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 40);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.ascii());
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.magnificent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 40);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
    });

    test('Should [select EXCELLENT preset] if [GOOD preset currently selected]', () {
      // Arrange
      actualPasswordGeneratorPageCubit.changePasswordPreset(PasswordPresetType.good);

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.changePasswordPreset(PasswordPresetType.excellent);
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 131.09177703355275);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 20);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.ascii());
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 20);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
    });

    test('Should [retain saved custom length] if [GOOD preset selected after CUSTOM preset]', () {
      // Arrange
      actualPasswordGeneratorPageCubit
        ..updateCustomLength('32')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.changePasswordPreset(PasswordPresetType.good);
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '32');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 117.98259933019747);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 18);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.ascii());
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.good);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 18);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
    });

    test('Should [NOT change state] if [EXCELLENT preset ALREADY selected]', () {
      // Arrange
      actualPasswordGeneratorPageCubit.generatePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.changePasswordPreset(PasswordPresetType.excellent);

      // Assert
      expect(actualPasswordGeneratorPageCubit.state, same(actualPreviousPasswordPageState));
    });
  });

  group('Tests of PasswordGeneratorPageCubit.selectCustomPasswordPreset()', () {
    test('Should [clear generated password] if [custom length EMPTY]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..generatePassword();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.selectCustomPasswordPreset();

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.sip2(),
        selectedPasswordPresetType: PasswordPresetType.custom,
        obscurePasswordBool: true,
      );

      expect(actualPasswordGeneratorPageCubit.state, expectedPasswordGeneratorPageState);
      expect(actualPasswordGeneratorPageCubit.state.passwordUpdatedBool, false);
      expect(actualPasswordGeneratorPageCubit.state.generationAvailableBool, false);
    });

    test('Should [generate password with saved length] if [CUSTOM preset selected]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii())
        ..generatePassword()
        ..updateCustomLength('32');

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.selectCustomPasswordPreset();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '32');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 209.7468432536844);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 32);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.ascii());
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 32);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
    });
  });

  group('Tests of PasswordGeneratorPageCubit.updateCustomLength()', () {
    test('Should [save custom length WITHOUT regenerating password] if [named preset SELECTED]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii())
        ..generatePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.updateCustomLength('32');

      // Assert
      expect(actualPasswordGeneratorPageCubit.state.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageCubit.state.customPasswordLength, '32');
      expect(actualPasswordGeneratorPageCubit.state.passwordEntropy, 131.09177703355275);
      expect(actualPasswordGeneratorPageCubit.state.randomCharacterCount, 20);
      expect(actualPasswordGeneratorPageCubit.state.passwordGeneratorConfig, PasswordGeneratorConfig.ascii());
      expect(actualPasswordGeneratorPageCubit.state.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageCubit.state.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageCubit.state.password, actualPreviousPasswordPageState.password);
      expect(actualPasswordGeneratorPageCubit.state.passwordUpdatedBool, true);
    });

    test('Should [generate password] if [custom length at MINIMUM boundary]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii())
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('4');
      PasswordGeneratorPageState actualMinimumLengthPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualMinimumLengthPasswordPageState.checksumCharacterCount, 0);
      expect(actualMinimumLengthPasswordPageState.customPasswordLength, '4');
      expect(actualMinimumLengthPasswordPageState.passwordEntropy, 26.21835540671055);
      expect(actualMinimumLengthPasswordPageState.randomCharacterCount, 4);
      expect(actualMinimumLengthPasswordPageState.passwordGeneratorConfig, PasswordGeneratorConfig.ascii());
      expect(actualMinimumLengthPasswordPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualMinimumLengthPasswordPageState.obscurePasswordBool, true);
      expect(actualMinimumLengthPasswordPageState.password.length, 4);
      expect(actualMinimumLengthPasswordPageState.passwordUpdatedBool, true);
    });

    test('Should [generate password] if [custom length at MAXIMUM boundary]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii())
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('256');
      PasswordGeneratorPageState actualMaximumLengthPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualMaximumLengthPasswordPageState.checksumCharacterCount, 0);
      expect(actualMaximumLengthPasswordPageState.customPasswordLength, '256');
      expect(actualMaximumLengthPasswordPageState.passwordEntropy, 1677.9747460294752);
      expect(actualMaximumLengthPasswordPageState.randomCharacterCount, 256);
      expect(actualMaximumLengthPasswordPageState.passwordGeneratorConfig, PasswordGeneratorConfig.ascii());
      expect(actualMaximumLengthPasswordPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualMaximumLengthPasswordPageState.obscurePasswordBool, true);
      expect(actualMaximumLengthPasswordPageState.password.length, 256);
      expect(actualMaximumLengthPasswordPageState.passwordUpdatedBool, true);
    });

    test('Should [clear password and metadata] if [custom length EMPTY]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('24')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('');
      PasswordGeneratorPageState actualInvalidPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.sip2(),
        selectedPasswordPresetType: PasswordPresetType.custom,
        obscurePasswordBool: true,
      );

      expect(actualInvalidPasswordPageState, expectedPasswordGeneratorPageState);
      expect(actualInvalidPasswordPageState.customPasswordLengthInvalidBool, true);
      expect(actualInvalidPasswordPageState.generationAvailableBool, false);
      expect(actualInvalidPasswordPageState.passwordUpdatedBool, false);
    });

    test('Should [clear password and metadata] if [custom length ZERO]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('24')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('0');
      PasswordGeneratorPageState actualInvalidPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '0',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.sip2(),
        selectedPasswordPresetType: PasswordPresetType.custom,
        obscurePasswordBool: true,
      );

      expect(actualInvalidPasswordPageState, expectedPasswordGeneratorPageState);
      expect(actualInvalidPasswordPageState.customPasswordLengthInvalidBool, true);
      expect(actualInvalidPasswordPageState.generationAvailableBool, false);
      expect(actualInvalidPasswordPageState.passwordUpdatedBool, false);
    });

    test('Should [clear password and metadata] if [custom length BELOW MINIMUM]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('24')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('3');
      PasswordGeneratorPageState actualInvalidPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '3',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.sip2(),
        selectedPasswordPresetType: PasswordPresetType.custom,
        obscurePasswordBool: true,
      );

      expect(actualInvalidPasswordPageState, expectedPasswordGeneratorPageState);
      expect(actualInvalidPasswordPageState.customPasswordLengthInvalidBool, true);
      expect(actualInvalidPasswordPageState.generationAvailableBool, false);
      expect(actualInvalidPasswordPageState.passwordUpdatedBool, false);
    });

    test('Should [clear password and metadata] if [custom length ABOVE MAXIMUM]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('24')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('257');
      PasswordGeneratorPageState actualInvalidPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '257',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.sip2(),
        selectedPasswordPresetType: PasswordPresetType.custom,
        obscurePasswordBool: true,
      );

      expect(actualInvalidPasswordPageState, expectedPasswordGeneratorPageState);
      expect(actualInvalidPasswordPageState.customPasswordLengthInvalidBool, true);
      expect(actualInvalidPasswordPageState.generationAvailableBool, false);
      expect(actualInvalidPasswordPageState.passwordUpdatedBool, false);
    });

    test('Should [clear password and metadata] if [custom length NEGATIVE]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('24')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('-4');
      PasswordGeneratorPageState actualInvalidPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '-4',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.sip2(),
        selectedPasswordPresetType: PasswordPresetType.custom,
        obscurePasswordBool: true,
      );

      expect(actualInvalidPasswordPageState, expectedPasswordGeneratorPageState);
      expect(actualInvalidPasswordPageState.customPasswordLengthInvalidBool, true);
      expect(actualInvalidPasswordPageState.generationAvailableBool, false);
      expect(actualInvalidPasswordPageState.passwordUpdatedBool, false);
    });

    test('Should [clear password and metadata] if [custom length NONNUMERIC]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('24')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('invalid');
      PasswordGeneratorPageState actualInvalidPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: 'invalid',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.sip2(),
        selectedPasswordPresetType: PasswordPresetType.custom,
        obscurePasswordBool: true,
      );

      expect(actualInvalidPasswordPageState, expectedPasswordGeneratorPageState);
      expect(actualInvalidPasswordPageState.customPasswordLengthInvalidBool, true);
      expect(actualInvalidPasswordPageState.generationAvailableBool, false);
      expect(actualInvalidPasswordPageState.passwordUpdatedBool, false);
    });

    test('Should [clear password and metadata] if [custom length FRACTIONAL]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('24')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('4.5');
      PasswordGeneratorPageState actualInvalidPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '4.5',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.sip2(),
        selectedPasswordPresetType: PasswordPresetType.custom,
        obscurePasswordBool: true,
      );

      expect(actualInvalidPasswordPageState, expectedPasswordGeneratorPageState);
      expect(actualInvalidPasswordPageState.customPasswordLengthInvalidBool, true);
      expect(actualInvalidPasswordPageState.generationAvailableBool, false);
      expect(actualInvalidPasswordPageState.passwordUpdatedBool, false);
    });

    test('Should [generate password] if [invalid custom length corrected]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..selectCustomPasswordPreset()
        ..updateCustomLength('3');

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('24');
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 2);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '24');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 132);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 22);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.sip2());
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 24);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
    });

    test('Should [NOT change state] if [custom length UNCHANGED]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii())
        ..updateCustomLength('24')
        ..selectCustomPasswordPreset();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.updateCustomLength('24');

      // Assert
      expect(actualPasswordGeneratorPageCubit.state, same(actualPreviousPasswordPageState));
    });

    test('Should [update password and entropy] if [custom SIP-2 length changed to 14]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('32')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('14');
      PasswordGeneratorPageState actualChangedPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualChangedPasswordPageState.checksumCharacterCount, 1);
      expect(actualChangedPasswordPageState.customPasswordLength, '14');
      expect(actualChangedPasswordPageState.passwordEntropy, 78);
      expect(actualChangedPasswordPageState.randomCharacterCount, 13);
      expect(actualChangedPasswordPageState.passwordGeneratorConfig, PasswordGeneratorConfig.sip2());
      expect(actualChangedPasswordPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualChangedPasswordPageState.obscurePasswordBool, true);
      expect(actualChangedPasswordPageState.password.length, 14);
      expect(actualChangedPasswordPageState.passwordUpdatedBool, true);
    });

    test('Should [update password and entropy] if [custom SIP-2 length changed to 15]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('32')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('15');
      PasswordGeneratorPageState actualChangedPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualChangedPasswordPageState.checksumCharacterCount, 1);
      expect(actualChangedPasswordPageState.customPasswordLength, '15');
      expect(actualChangedPasswordPageState.passwordEntropy, 84);
      expect(actualChangedPasswordPageState.randomCharacterCount, 14);
      expect(actualChangedPasswordPageState.passwordGeneratorConfig, PasswordGeneratorConfig.sip2());
      expect(actualChangedPasswordPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualChangedPasswordPageState.obscurePasswordBool, true);
      expect(actualChangedPasswordPageState.password.length, 15);
      expect(actualChangedPasswordPageState.passwordUpdatedBool, true);
    });

    test('Should [update password and entropy] if [custom SIP-2 length changed to 19]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('32')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('19');
      PasswordGeneratorPageState actualChangedPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualChangedPasswordPageState.checksumCharacterCount, 1);
      expect(actualChangedPasswordPageState.customPasswordLength, '19');
      expect(actualChangedPasswordPageState.passwordEntropy, 108);
      expect(actualChangedPasswordPageState.randomCharacterCount, 18);
      expect(actualChangedPasswordPageState.passwordGeneratorConfig, PasswordGeneratorConfig.sip2());
      expect(actualChangedPasswordPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualChangedPasswordPageState.obscurePasswordBool, true);
      expect(actualChangedPasswordPageState.password.length, 19);
      expect(actualChangedPasswordPageState.passwordUpdatedBool, true);
    });

    test('Should [update password and entropy] if [custom SIP-2 length changed to 20]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('32')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('20');
      PasswordGeneratorPageState actualChangedPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualChangedPasswordPageState.checksumCharacterCount, 1);
      expect(actualChangedPasswordPageState.customPasswordLength, '20');
      expect(actualChangedPasswordPageState.passwordEntropy, 114);
      expect(actualChangedPasswordPageState.randomCharacterCount, 19);
      expect(actualChangedPasswordPageState.passwordGeneratorConfig, PasswordGeneratorConfig.sip2());
      expect(actualChangedPasswordPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualChangedPasswordPageState.obscurePasswordBool, true);
      expect(actualChangedPasswordPageState.password.length, 20);
      expect(actualChangedPasswordPageState.passwordUpdatedBool, true);
    });

    test('Should [update password and entropy] if [custom SIP-2 length changed to 23]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('32')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('23');
      PasswordGeneratorPageState actualChangedPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualChangedPasswordPageState.checksumCharacterCount, 2);
      expect(actualChangedPasswordPageState.customPasswordLength, '23');
      expect(actualChangedPasswordPageState.passwordEntropy, 126);
      expect(actualChangedPasswordPageState.randomCharacterCount, 21);
      expect(actualChangedPasswordPageState.passwordGeneratorConfig, PasswordGeneratorConfig.sip2());
      expect(actualChangedPasswordPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualChangedPasswordPageState.obscurePasswordBool, true);
      expect(actualChangedPasswordPageState.password.length, 23);
      expect(actualChangedPasswordPageState.passwordUpdatedBool, true);
    });

    test('Should [update password and entropy] if [custom SIP-2 length changed to 24]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('32')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('24');
      PasswordGeneratorPageState actualChangedPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualChangedPasswordPageState.checksumCharacterCount, 2);
      expect(actualChangedPasswordPageState.customPasswordLength, '24');
      expect(actualChangedPasswordPageState.passwordEntropy, 132);
      expect(actualChangedPasswordPageState.randomCharacterCount, 22);
      expect(actualChangedPasswordPageState.passwordGeneratorConfig, PasswordGeneratorConfig.sip2());
      expect(actualChangedPasswordPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualChangedPasswordPageState.obscurePasswordBool, true);
      expect(actualChangedPasswordPageState.password.length, 24);
      expect(actualChangedPasswordPageState.passwordUpdatedBool, true);
    });

    test('Should [update password and entropy] if [custom SIP-2 length changed to 44]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('32')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('44');
      PasswordGeneratorPageState actualChangedPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualChangedPasswordPageState.checksumCharacterCount, 2);
      expect(actualChangedPasswordPageState.customPasswordLength, '44');
      expect(actualChangedPasswordPageState.passwordEntropy, 252);
      expect(actualChangedPasswordPageState.randomCharacterCount, 42);
      expect(actualChangedPasswordPageState.passwordGeneratorConfig, PasswordGeneratorConfig.sip2());
      expect(actualChangedPasswordPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualChangedPasswordPageState.obscurePasswordBool, true);
      expect(actualChangedPasswordPageState.password.length, 44);
      expect(actualChangedPasswordPageState.passwordUpdatedBool, true);
    });

    test('Should [update password and entropy] if [custom SIP-2 length changed to 45]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..updateCustomLength('32')
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.updateCustomLength('45');
      PasswordGeneratorPageState actualChangedPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualChangedPasswordPageState.checksumCharacterCount, 2);
      expect(actualChangedPasswordPageState.customPasswordLength, '45');
      expect(actualChangedPasswordPageState.passwordEntropy, 258);
      expect(actualChangedPasswordPageState.randomCharacterCount, 43);
      expect(actualChangedPasswordPageState.passwordGeneratorConfig, PasswordGeneratorConfig.sip2());
      expect(actualChangedPasswordPageState.selectedPasswordPresetType, PasswordPresetType.custom);
      expect(actualChangedPasswordPageState.obscurePasswordBool, true);
      expect(actualChangedPasswordPageState.password.length, 45);
      expect(actualChangedPasswordPageState.passwordUpdatedBool, true);
    });
  });

  group('Tests of PasswordGeneratorPageCubit.applyCustomPasswordPreset()', () {
    setUp(() {
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii());
    });

    test('Should [NOT regenerate password] if [named preset SELECTED]', () {
      // Arrange
      actualPasswordGeneratorPageCubit.generatePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.applyCustomPasswordPreset();

      // Assert
      expect(actualPasswordGeneratorPageCubit.state, same(actualPreviousPasswordPageState));
    });

    test('Should [NOT regenerate password] if [custom password READY]', () {
      // Arrange
      actualPasswordGeneratorPageCubit
        ..updateCustomLength('24')
        ..selectCustomPasswordPreset();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.applyCustomPasswordPreset();

      // Assert
      expect(actualPasswordGeneratorPageCubit.state, same(actualPreviousPasswordPageState));
      expect(actualPasswordGeneratorPageCubit.state.passwordUpdatedBool, true);
    });

    test('Should [keep password EMPTY] if [custom length INVALID]', () {
      // Arrange
      actualPasswordGeneratorPageCubit
        ..generatePassword()
        ..selectCustomPasswordPreset();

      // Act
      // ignore: cascade_invocations
      actualPasswordGeneratorPageCubit.applyCustomPasswordPreset();

      // Assert
      PasswordGeneratorPageState expectedPasswordGeneratorPageState = PasswordGeneratorPageState(
        checksumCharacterCount: 0,
        customPasswordLength: '',
        password: '',
        passwordEntropy: 0,
        randomCharacterCount: 0,
        passwordGeneratorConfig: PasswordGeneratorConfig.ascii(),
        selectedPasswordPresetType: PasswordPresetType.custom,
        obscurePasswordBool: true,
      );

      expect(actualPasswordGeneratorPageCubit.state, expectedPasswordGeneratorPageState);
      expect(actualPasswordGeneratorPageCubit.state.password, '');
      expect(actualPasswordGeneratorPageCubit.state.passwordUpdatedBool, false);
    });
  });

  group('Tests of PasswordGeneratorPageCubit.toggleLowercase()', () {
    test('Should [keep state unchanged] if [ASCII config is fixed]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii())
        ..generatePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleLowercase();

      // Assert
      expect(actualPasswordGeneratorPageCubit.state, same(actualPreviousPasswordPageState));
    });

    test('Should [disable lowercase and regenerate password] if [ADVANCED config and category ENABLED]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()))
        ..generatePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleLowercase();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 133.92418250750748);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 22);
      expect(
        actualPasswordGeneratorPageState.passwordGeneratorConfig,
        PasswordGeneratorConfig.advanced(PasswordCharactersConfig(lowercase: false)),
      );
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 22);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
      expect(actualPasswordGeneratorPageState.password, isNot(actualPreviousPasswordPageState.password));
      expect(actualPasswordGeneratorPageState.password, isNot(matches(RegExp('[a-z]'))));
    });

    test('Should [enable lowercase and regenerate password] if [ADVANCED config and category DISABLED]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()))
        ..toggleLowercase();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleLowercase();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 131.09177703355275);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 20);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.advanced(PasswordCharactersConfig()));
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 20);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
      expect(actualPasswordGeneratorPageState.password, isNot(actualPreviousPasswordPageState.password));
    });

    test('Should [NOT disable lowercase] if [LAST enabled category]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()))
        ..toggleUppercase()
        ..toggleNumbers()
        ..toggleSpecial();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleLowercase();

      // Assert
      expect(actualPasswordGeneratorPageCubit.state, same(actualPreviousPasswordPageState));
      expect(actualPasswordGeneratorPageCubit.state.password, matches(RegExp(r'^[a-z]+$')));
    });
  });

  group('Tests of PasswordGeneratorPageCubit.toggleNumbers()', () {
    test('Should [keep state unchanged] if [SIP-2 config is fixed]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2())
        ..generatePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleNumbers();

      // Assert
      expect(actualPasswordGeneratorPageCubit.state, same(actualPreviousPasswordPageState));
    });

    test('Should [disable numbers and regenerate password] if [ADVANCED config and category ENABLED]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()))
        ..generatePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleNumbers();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 134.23866587835397);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 21);
      expect(
        actualPasswordGeneratorPageState.passwordGeneratorConfig,
        PasswordGeneratorConfig.advanced(PasswordCharactersConfig(numbers: false)),
      );
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 21);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
      expect(actualPasswordGeneratorPageState.password, isNot(actualPreviousPasswordPageState.password));
      expect(actualPasswordGeneratorPageState.password, isNot(matches(RegExp('[0-9]'))));
    });

    test('Should [enable numbers and regenerate password] if [ADVANCED config and category DISABLED]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()))
        ..toggleNumbers();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleNumbers();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 131.09177703355275);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 20);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.advanced(PasswordCharactersConfig()));
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 20);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
      expect(actualPasswordGeneratorPageState.password, isNot(actualPreviousPasswordPageState.password));
    });

    test('Should [NOT disable numbers] if [LAST enabled category]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()))
        ..toggleLowercase()
        ..toggleUppercase()
        ..toggleSpecial();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleNumbers();

      // Assert
      expect(actualPasswordGeneratorPageCubit.state, same(actualPreviousPasswordPageState));
      expect(actualPasswordGeneratorPageCubit.state.password, matches(RegExp(r'^[0-9]+$')));
    });
  });

  group('Tests of PasswordGeneratorPageCubit.toggleSpecial()', () {
    test('Should [keep state unchanged] if [ASCII config is fixed]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii())
        ..generatePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleSpecial();

      // Assert
      expect(actualPasswordGeneratorPageCubit.state, same(actualPreviousPasswordPageState));
    });

    test('Should [disable special and regenerate password] if [ADVANCED config and category ENABLED]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()))
        ..generatePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleSpecial();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 130.99231882851126);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 22);
      expect(
        actualPasswordGeneratorPageState.passwordGeneratorConfig,
        PasswordGeneratorConfig.advanced(PasswordCharactersConfig(special: false)),
      );
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 22);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
      expect(actualPasswordGeneratorPageState.password, isNot(actualPreviousPasswordPageState.password));
      expect(actualPasswordGeneratorPageState.password, matches(RegExp(r'^[a-zA-Z0-9]+$')));
    });

    test('Should [enable special and regenerate password] if [ADVANCED config and category DISABLED]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()))
        ..toggleSpecial();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleSpecial();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 131.09177703355275);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 20);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.advanced(PasswordCharactersConfig()));
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 20);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
      expect(actualPasswordGeneratorPageState.password, isNot(actualPreviousPasswordPageState.password));
    });

    test('Should [NOT disable special characters] if [LAST enabled category]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()))
        ..toggleLowercase()
        ..toggleUppercase()
        ..toggleNumbers();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleSpecial();

      // Assert
      expect(actualPasswordGeneratorPageCubit.state, same(actualPreviousPasswordPageState));
      expect(actualPasswordGeneratorPageCubit.state.password, matches(RegExp(r'^[^a-zA-Z0-9]+$')));
    });
  });

  group('Tests of PasswordGeneratorPageCubit.toggleUppercase()', () {
    test('Should [keep state unchanged] if [ASCII config is fixed]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii())
        ..generatePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleUppercase();

      // Assert
      expect(actualPasswordGeneratorPageCubit.state, same(actualPreviousPasswordPageState));
    });

    test('Should [disable uppercase and regenerate password] if [ADVANCED config and category ENABLED]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()))
        ..generatePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleUppercase();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 133.92418250750748);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 22);
      expect(
        actualPasswordGeneratorPageState.passwordGeneratorConfig,
        PasswordGeneratorConfig.advanced(PasswordCharactersConfig(uppercase: false)),
      );
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 22);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
      expect(actualPasswordGeneratorPageState.password, isNot(actualPreviousPasswordPageState.password));
      expect(actualPasswordGeneratorPageState.password, isNot(matches(RegExp('[A-Z]'))));
    });

    test('Should [enable uppercase and regenerate password] if [ADVANCED config and category DISABLED]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()))
        ..toggleUppercase();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleUppercase();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 131.09177703355275);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 20);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.advanced(PasswordCharactersConfig()));
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password.length, 20);
      expect(actualPasswordGeneratorPageState.passwordUpdatedBool, true);
      expect(actualPasswordGeneratorPageState.password, isNot(actualPreviousPasswordPageState.password));
    });

    test('Should [NOT disable uppercase] if [LAST enabled category]', () {
      // Arrange
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.advanced(PasswordCharactersConfig()))
        ..toggleLowercase()
        ..toggleNumbers()
        ..toggleSpecial();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleUppercase();

      // Assert
      expect(actualPasswordGeneratorPageCubit.state, same(actualPreviousPasswordPageState));
      expect(actualPasswordGeneratorPageCubit.state.password, matches(RegExp(r'^[A-Z]+$')));
    });
  });

  group('Tests of PasswordGeneratorPageCubit.shouldWarnPassword()', () {
    setUp(() {
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.sip2());
    });

    test('Should [return FALSE] if [initial password PENDING]', () {
      // Act
      bool actualWarningBool = actualPasswordGeneratorPageCubit.shouldWarnPassword();

      // Assert
      bool expectedWarningBool = false;
      expect(actualWarningBool, expectedWarningBool);
    });

    test('Should [return TRUE] if [password entropy BELOW 112 bits]', () {
      // Arrange
      actualPasswordGeneratorPageCubit
        ..selectCustomPasswordPreset()
        ..updateCustomLength('19');

      // Act
      bool actualWarningBool = actualPasswordGeneratorPageCubit.shouldWarnPassword();

      // Assert
      double expectedPasswordEntropy = 108;
      bool expectedWarningBool = true;
      expect(actualPasswordGeneratorPageCubit.state.passwordEntropy, expectedPasswordEntropy);
      expect(actualWarningBool, expectedWarningBool);
    });

    test('Should [return FALSE] if [password entropy ABOVE 112 bits]', () {
      // Arrange
      actualPasswordGeneratorPageCubit
        ..selectCustomPasswordPreset()
        ..updateCustomLength('20');

      // Act
      bool actualWarningBool = actualPasswordGeneratorPageCubit.shouldWarnPassword();

      // Assert
      double expectedPasswordEntropy = 114;
      bool expectedWarningBool = false;
      expect(actualPasswordGeneratorPageCubit.state.passwordEntropy, expectedPasswordEntropy);
      expect(actualWarningBool, expectedWarningBool);
    });

    test('Should [return TRUE] if [custom length INVALID]', () {
      // Arrange
      actualPasswordGeneratorPageCubit.selectCustomPasswordPreset();

      // Act
      bool actualWarningBool = actualPasswordGeneratorPageCubit.shouldWarnPassword();

      // Assert
      bool expectedWarningBool = true;

      expect(actualWarningBool, expectedWarningBool);
    });
  });

  group('Tests of PasswordGeneratorPageCubit.toggleObscurePassword()', () {
    setUp(() {
      actualPasswordGeneratorPageCubit = PasswordGeneratorPageCubit(passwordGeneratorConfig: PasswordGeneratorConfig.ascii());
    });

    test('Should [reveal password without regeneration] if [password OBSCURED]', () {
      // Arrange
      actualPasswordGeneratorPageCubit.generatePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleObscurePassword();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 131.09177703355275);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 20);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.ascii());
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, false);
      expect(actualPasswordGeneratorPageState.password, actualPreviousPasswordPageState.password);
    });

    test('Should [obscure password without regeneration] if [password VISIBLE]', () {
      // Arrange
      actualPasswordGeneratorPageCubit
        ..generatePassword()
        ..toggleObscurePassword();
      PasswordGeneratorPageState actualPreviousPasswordPageState = actualPasswordGeneratorPageCubit.state;

      // Act
      actualPasswordGeneratorPageCubit.toggleObscurePassword();
      PasswordGeneratorPageState actualPasswordGeneratorPageState = actualPasswordGeneratorPageCubit.state;

      // Assert
      expect(actualPasswordGeneratorPageState.checksumCharacterCount, 0);
      expect(actualPasswordGeneratorPageState.customPasswordLength, '');
      expect(actualPasswordGeneratorPageState.passwordEntropy, 131.09177703355275);
      expect(actualPasswordGeneratorPageState.randomCharacterCount, 20);
      expect(actualPasswordGeneratorPageState.passwordGeneratorConfig, PasswordGeneratorConfig.ascii());
      expect(actualPasswordGeneratorPageState.selectedPasswordPresetType, PasswordPresetType.excellent);
      expect(actualPasswordGeneratorPageState.obscurePasswordBool, true);
      expect(actualPasswordGeneratorPageState.password, actualPreviousPasswordPageState.password);
    });
  });
}
