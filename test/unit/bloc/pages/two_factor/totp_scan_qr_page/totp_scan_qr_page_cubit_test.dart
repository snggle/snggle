import 'package:flutter_test/flutter_test.dart';
import 'package:snggle/bloc/pages/two_factor/totp_scan_qr_page/totp_scan_qr_page_cubit.dart';
import 'package:snggle/bloc/pages/two_factor/totp_scan_qr_page/totp_scan_qr_page_state.dart';
import 'package:snggle/shared/exceptions/totp_scan_qr_exception_type.dart';

void main() {
  late TotpScanQrPageCubit actualTotpScanQrPageCubit;
  late TotpScanQrExceptionType? actualTotpScanQrExceptionType;

  group('Tests of TotpScanQrPageCubit process (scanning supported TOTP QR)', () {
    setUp(() {
      actualTotpScanQrExceptionType = null;

      actualTotpScanQrPageCubit = TotpScanQrPageCubit(
        onError: (TotpScanQrExceptionType totpScanQrExceptionType) {
          actualTotpScanQrExceptionType = totpScanQrExceptionType;
        },
      );
    });

    tearDown(() async {
      await actualTotpScanQrPageCubit.close();
    });

    test('Should [return TotpScanQrPageState] with initial values', () {
      // Act
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState();

      expect(actualTotpScanQrPageCubit.progressNotifier.value, 0);
      expect(actualTotpScanQrExceptionType, null);
      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });

    test('Should [return TotpScanQrPageState] with decoded value', () {
      // Act
      actualTotpScanQrPageCubit.processQR('otpauth://totp/Example:user@example.com?secret=JBSW%20Y3DP%20EHPK3PXP&issuer=Example');
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState(secret: 'jbswy3dpehpk3pxp');

      expect(actualTotpScanQrPageCubit.progressNotifier.value, 0);
      expect(actualTotpScanQrExceptionType, null);
      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });

    test('Should [keep the first secret] if [another valid QR code arrives after success]', () {
      // Arrange
      actualTotpScanQrPageCubit.processQR('otpauth://totp/Example?secret=JBSWY3DPEHPK3PXP');

      // Act
      // ignore: cascade_invocations
      actualTotpScanQrPageCubit.processQR('otpauth://totp/Example?secret=MZXW6YTBOI');
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState(secret: 'jbswy3dpehpk3pxp');

      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });

    test('Should [clear the stored secret] if [reset after a valid QR scan]', () {
      // Arrange
      actualTotpScanQrPageCubit.processQR('otpauth://totp/Example?secret=JBSWY3DPEHPK3PXP');

      // Act
      // ignore: cascade_invocations
      actualTotpScanQrPageCubit.reset();
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState();

      expect(actualTotpScanQrPageCubit.progressNotifier.value, 0);
      expect(actualTotpScanQrExceptionType, null);
      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });
  });

  group('Test of TotpScanQrPageCubit process (scanning unsupported TOTP QR configuration)', () {
    setUpAll(() {
      actualTotpScanQrExceptionType = null;

      actualTotpScanQrPageCubit = TotpScanQrPageCubit(
        onError: (TotpScanQrExceptionType totpScanQrExceptionType) {
          actualTotpScanQrExceptionType = totpScanQrExceptionType;
        },
      );
    });

    test('Should [return TotpScanQrPageState] with initial values', () {
      // Act
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState();

      expect(actualTotpScanQrPageCubit.progressNotifier.value, 0);
      expect(actualTotpScanQrExceptionType, null);
      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });

    test('Should [return TotpScanQrPageState] with unsupported configuration error', () {
      // Act
      actualTotpScanQrPageCubit.processQR('otpauth://totp/Example:user@example.com?secret=JBSWY3DPEHPK3PXP&algorithm=SHA256');
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState();

      expect(actualTotpScanQrPageCubit.progressNotifier.value, 0);
      expect(actualTotpScanQrExceptionType, TotpScanQrExceptionType.unsupportedTotpConfiguration);
      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });

    test('Should [return TotpScanQrPageState] with reset values', () {
      // Act
      actualTotpScanQrPageCubit.reset();
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState();

      expect(actualTotpScanQrPageCubit.progressNotifier.value, 0);
      expect(actualTotpScanQrExceptionType, TotpScanQrExceptionType.unsupportedTotpConfiguration);
      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });
  });

  group('Test of TotpScanQrPageCubit process (scanning unsupported TOTP QR)', () {
    setUpAll(() {
      actualTotpScanQrExceptionType = null;

      actualTotpScanQrPageCubit = TotpScanQrPageCubit(
        onError: (TotpScanQrExceptionType totpScanQrExceptionType) {
          actualTotpScanQrExceptionType = totpScanQrExceptionType;
        },
      );
    });

    test('Should [return TotpScanQrPageState] with initial values', () {
      // Act
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState();

      expect(actualTotpScanQrPageCubit.progressNotifier.value, 0);
      expect(actualTotpScanQrExceptionType, null);
      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });

    test('Should [return TotpScanQrPageState] with unsupported QR error', () {
      // Act
      actualTotpScanQrPageCubit.processQR('https://totp/Example:user@example.com?secret=JBSWY3DPEHPK3PXP');
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState();

      expect(actualTotpScanQrPageCubit.progressNotifier.value, 0);
      expect(actualTotpScanQrExceptionType, TotpScanQrExceptionType.unsupportedQrCode);
      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });

    test('Should [return TotpScanQrPageState] with reset values', () {
      // Act
      actualTotpScanQrPageCubit.reset();
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState();

      expect(actualTotpScanQrPageCubit.progressNotifier.value, 0);
      expect(actualTotpScanQrExceptionType, TotpScanQrExceptionType.unsupportedQrCode);
      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });
  });

  group('Test of TotpScanQrPageCubit process (scanning supported TOTP QR with invalid secret)', () {
    setUpAll(() {
      actualTotpScanQrExceptionType = null;

      actualTotpScanQrPageCubit = TotpScanQrPageCubit(
        onError: (TotpScanQrExceptionType totpScanQrExceptionType) {
          actualTotpScanQrExceptionType = totpScanQrExceptionType;
        },
      );
    });

    test('Should [return TotpScanQrPageState] with initial values', () {
      // Act
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState();

      expect(actualTotpScanQrPageCubit.progressNotifier.value, 0);
      expect(actualTotpScanQrExceptionType, null);
      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });

    test('Should [return TotpScanQrPageState] with invalid secret', () {
      // Act
      actualTotpScanQrPageCubit.processQR('otpauth://totp/Example:user@example.com?secret=0000');
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState();

      expect(actualTotpScanQrPageCubit.progressNotifier.value, 0);
      expect(actualTotpScanQrExceptionType, TotpScanQrExceptionType.secretInvalid);
      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });

    test('Should [return TotpScanQrPageState] with reset values', () {
      // Act
      actualTotpScanQrPageCubit.reset();
      TotpScanQrPageState actualTotpScanQrPageState = actualTotpScanQrPageCubit.state;

      // Assert
      TotpScanQrPageState expectedTotpScanQrPageState = const TotpScanQrPageState();

      expect(actualTotpScanQrPageCubit.progressNotifier.value, 0);
      expect(actualTotpScanQrExceptionType, TotpScanQrExceptionType.secretInvalid);
      expect(actualTotpScanQrPageState, expectedTotpScanQrPageState);
    });
  });
}
