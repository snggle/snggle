import 'package:flutter_test/flutter_test.dart';
import 'package:snggle/bloc/pages/two_factor/totp_secret_page/totp_secret_page_cubit.dart';
import 'package:snggle/bloc/pages/two_factor/totp_secret_page/totp_secret_page_state.dart';

void main() {
  group('Tests of TotpSecretPageCubit.confirm()', () {
    late TotpSecretPageCubit actualTotpSecretPageCubit;

    setUp(() {
      actualTotpSecretPageCubit = TotpSecretPageCubit();
    });

    tearDown(() async {
      await actualTotpSecretPageCubit.close();
    });

    test('Should [return normalized secret] if [TOTP secret VALID]', () {
      // Arrange
      actualTotpSecretPageCubit.secretTextEditingController.text = ' JBSW Y3DP EHPK3PXP ';

      // Act
      // ignore: cascade_invocations
      String? actualTotpSecret = actualTotpSecretPageCubit.confirm();

      // Assert
      const String expectedTotpSecret = 'jbswy3dpehpk3pxp';
      const TotpSecretPageState expectedTotpSecretPageState = TotpSecretPageState(secretInvalidBool: false);

      expect(actualTotpSecret, expectedTotpSecret);
      expect(actualTotpSecretPageCubit.state, expectedTotpSecretPageState);
    });

    test('Should [return NULL and flag invalid input, then clear validation] if [invalid secret is edited]', () {
      // Arrange
      actualTotpSecretPageCubit.secretTextEditingController.text = '0000';

      // Act
      // ignore: cascade_invocations
      String? actualTotpSecret = actualTotpSecretPageCubit.confirm();
      TotpSecretPageState actualInvalidTotpSecretPageState = actualTotpSecretPageCubit.state;
      actualTotpSecretPageCubit.secretTextEditingController.text = 'JBSWY3DPEHPK3PXP';

      // Assert
      const TotpSecretPageState expectedInvalidTotpSecretPageState = TotpSecretPageState(secretInvalidBool: true);
      const TotpSecretPageState expectedEditedTotpSecretPageState = TotpSecretPageState(secretInvalidBool: false);

      expect(actualTotpSecret, isNull);
      expect(actualInvalidTotpSecretPageState, expectedInvalidTotpSecretPageState);
      expect(actualTotpSecretPageCubit.state, expectedEditedTotpSecretPageState);
    });

    test('Should [return an empty secret] if [input contains only WHITESPACE]', () {
      // Arrange
      actualTotpSecretPageCubit.secretTextEditingController.text = '   ';

      // Act
      // ignore: cascade_invocations
      String? actualTotpSecret = actualTotpSecretPageCubit.confirm();

      // Assert
      const String expectedTotpSecret = '';
      const TotpSecretPageState expectedTotpSecretPageState = TotpSecretPageState(secretInvalidBool: false);

      expect(actualTotpSecret, expectedTotpSecret);
      expect(actualTotpSecretPageCubit.state, expectedTotpSecretPageState);
    });
  });
}
