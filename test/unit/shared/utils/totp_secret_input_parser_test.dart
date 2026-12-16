import 'package:flutter_test/flutter_test.dart';
import 'package:snggle/shared/exceptions/totp_scan_qr_exception.dart';
import 'package:snggle/shared/exceptions/totp_scan_qr_exception_type.dart';
import 'package:snggle/shared/utils/totp_secret_input_parser.dart';

void main() {
  group('Tests of TotpSecretInputParser.fromInput() for plain input', () {
    test('Should [return normalized secret] for plain input with spaces and uppercase characters', () {
      // Arrange
      String actualInput = '  JBSW Y3DP EH PK3PXP  ';

      // Act
      String actualSecret = TotpSecretInputParser.fromInput(actualInput);

      // Assert
      String expectedSecret = 'jbswy3dpehpk3pxp';

      expect(actualSecret, expectedSecret);
    });
  });

  group('Tests of TotpSecretInputParser.fromInput() for QR input', () {
    test('Should [return normalized secret] for supported otpauth URI', () {
      // Arrange
      String actualInput = 'otpauth://totp/Example:user@example.com?secret=JBSW%20Y3DP%20EHPK3PXP&issuer=Example';

      // Act
      String actualSecret = TotpSecretInputParser.fromInput(actualInput, inputFromQrBool: true);

      // Assert
      String expectedSecret = 'jbswy3dpehpk3pxp';

      expect(actualSecret, expectedSecret);
    });

    test('Should [return normalized secret] for supported otpauth URI with mixed-case query keys', () {
      // Arrange
      String actualInput = 'otpauth://totp/Example:user@example.com?SeCrEt=ABCD1234&AlGoRiThM=SHA1&DiGiTs=6&PeRiOd=30';

      // Act
      String actualSecret = TotpSecretInputParser.fromInput(actualInput, inputFromQrBool: true);

      // Assert
      String expectedSecret = 'abcd1234';

      expect(actualSecret, expectedSecret);
    });

    test('Should [throw TotpScanQrException with unsupportedQrCode] if URI scheme is not supported', () {
      // Arrange
      String actualInput = 'https://totp/Example:user@example.com?secret=JBSWY3DPEHPK3PXP';

      // Assert
      expect(
        () => TotpSecretInputParser.fromInput(actualInput, inputFromQrBool: true),
        throwsA(
          isA<TotpScanQrException>().having(
            (TotpScanQrException totpScanQrException) => totpScanQrException.totpScanQrExceptionType,
            'totpScanQrExceptionType',
            TotpScanQrExceptionType.unsupportedQrCode,
          ),
        ),
      );
    });

    test('Should [throw TotpScanQrException with unsupportedQrCode] if URI host is not supported', () {
      // Arrange
      String actualInput = 'otpauth://hotp/Example:user@example.com?secret=JBSWY3DPEHPK3PXP';

      // Assert
      expect(
        () => TotpSecretInputParser.fromInput(actualInput, inputFromQrBool: true),
        throwsA(
          isA<TotpScanQrException>().having(
            (TotpScanQrException totpScanQrException) => totpScanQrException.totpScanQrExceptionType,
            'totpScanQrExceptionType',
            TotpScanQrExceptionType.unsupportedQrCode,
          ),
        ),
      );
    });

    test('Should [throw TotpScanQrException with unsupportedTotpConfiguration] if algorithm is not supported', () {
      // Arrange
      String actualInput = 'otpauth://totp/Example:user@example.com?secret=JBSWY3DPEHPK3PXP&algorithm=SHA256';

      // Assert
      expect(
        () => TotpSecretInputParser.fromInput(actualInput, inputFromQrBool: true),
        throwsA(
          isA<TotpScanQrException>().having(
            (TotpScanQrException totpScanQrException) => totpScanQrException.totpScanQrExceptionType,
            'totpScanQrExceptionType',
            TotpScanQrExceptionType.unsupportedTotpConfiguration,
          ),
        ),
      );
    });

    test('Should [throw TotpScanQrException with unsupportedTotpConfiguration] if digits are not supported', () {
      // Arrange
      String actualInput = 'otpauth://totp/Example:user@example.com?secret=JBSWY3DPEHPK3PXP&digits=8';

      // Assert
      expect(
        () => TotpSecretInputParser.fromInput(actualInput, inputFromQrBool: true),
        throwsA(
          isA<TotpScanQrException>().having(
            (TotpScanQrException totpScanQrException) => totpScanQrException.totpScanQrExceptionType,
            'totpScanQrExceptionType',
            TotpScanQrExceptionType.unsupportedTotpConfiguration,
          ),
        ),
      );
    });

    test('Should [throw TotpScanQrException with unsupportedTotpConfiguration] if period is not supported', () {
      // Arrange
      String actualInput = 'otpauth://totp/Example:user@example.com?secret=JBSWY3DPEHPK3PXP&period=60';

      // Assert
      expect(
        () => TotpSecretInputParser.fromInput(actualInput, inputFromQrBool: true),
        throwsA(
          isA<TotpScanQrException>().having(
            (TotpScanQrException totpScanQrException) => totpScanQrException.totpScanQrExceptionType,
            'totpScanQrExceptionType',
            TotpScanQrExceptionType.unsupportedTotpConfiguration,
          ),
        ),
      );
    });

    test('Should [throw TotpScanQrException with secretNotFound] if secret parameter is missing', () {
      // Arrange
      String actualInput = 'otpauth://totp/Example:user@example.com?issuer=Example';

      // Assert
      expect(
        () => TotpSecretInputParser.fromInput(actualInput, inputFromQrBool: true),
        throwsA(
          isA<TotpScanQrException>().having(
            (TotpScanQrException totpScanQrException) => totpScanQrException.totpScanQrExceptionType,
            'totpScanQrExceptionType',
            TotpScanQrExceptionType.secretNotFound,
          ),
        ),
      );
    });

    test('Should [throw TotpScanQrException with secretNotFound] if secret parameter is empty after normalization', () {
      // Arrange
      String actualInput = 'otpauth://totp/Example:user@example.com?secret=%20%20%20';

      // Assert
      expect(
        () => TotpSecretInputParser.fromInput(actualInput, inputFromQrBool: true),
        throwsA(
          isA<TotpScanQrException>().having(
            (TotpScanQrException totpScanQrException) => totpScanQrException.totpScanQrExceptionType,
            'totpScanQrExceptionType',
            TotpScanQrExceptionType.secretNotFound,
          ),
        ),
      );
    });
  });

  group('Tests of TotpSecretInputParser.isUsableSecret()', () {
    test('Should [return TRUE] for a given [UPPERCASE Base32] [WITH padding]', () {
      // Arrange
      String actualTotpSecret = 'ONXGOZ3MMU======';

      // Act
      bool actualValidBool = TotpSecretInputParser.isUsableSecret(actualTotpSecret);

      // Assert
      bool expectedValidBool = true;

      expect(actualValidBool, expectedValidBool);
    });

    test('Should [return TRUE] for a given [LOWERCASE Base32] [WITHOUT padding]', () {
      // Arrange
      String actualTotpSecret = 'onxgoz3mmu';

      // Act
      bool actualValidBool = TotpSecretInputParser.isUsableSecret(actualTotpSecret);

      // Assert
      bool expectedValidBool = true;

      expect(actualValidBool, expectedValidBool);
    });

    test('Should [return FALSE] for a given [EMPTY Base32]', () {
      // Arrange
      String actualTotpSecret = '';

      // Act
      bool actualValidBool = TotpSecretInputParser.isUsableSecret(actualTotpSecret);

      // Assert
      bool expectedValidBool = false;

      expect(actualValidBool, expectedValidBool);
    });

    test('Should [return FALSE] for a given [Base32 with ILLEGAL CHARACTER]', () {
      // Arrange
      String actualTotpSecret = 'MZXW6YTBO1======';

      // Act
      bool actualValidBool = TotpSecretInputParser.isUsableSecret(actualTotpSecret);

      // Assert
      bool expectedValidBool = false;

      expect(actualValidBool, expectedValidBool);
    });

    test('Should [return FALSE] for a given [Base32 with INVALID PADDING]', () {
      // Arrange
      String actualTotpSecret = 'ONXGOZ3MMU=====A';

      // Act
      bool actualValidBool = TotpSecretInputParser.isUsableSecret(actualTotpSecret);

      // Assert
      bool expectedValidBool = false;

      expect(actualValidBool, expectedValidBool);
    });

    test('Should [return FALSE] if [non-ASCII character uppercases to a Base32 letter]', () {
      // Arrange
      String actualTotpSecret = '\u017FA======';

      // Act
      bool actualValidBool = TotpSecretInputParser.isUsableSecret(actualTotpSecret);

      // Assert
      bool expectedValidBool = false;

      expect(actualValidBool, expectedValidBool);
    });

    test('Should [return FALSE] if [padded data length is not a multiple of eight]', () {
      // Arrange
      String actualTotpSecret = 'MY=====';

      // Act
      bool actualValidBool = TotpSecretInputParser.isUsableSecret(actualTotpSecret);

      // Assert
      bool expectedValidBool = false;

      expect(actualValidBool, expectedValidBool);
    });

    test('Should [return FALSE] if [padding count is invalid for the data length]', () {
      // Arrange
      String actualTotpSecret = 'MZX=====';

      // Act
      bool actualValidBool = TotpSecretInputParser.isUsableSecret(actualTotpSecret);

      // Assert
      bool expectedValidBool = false;

      expect(actualValidBool, expectedValidBool);
    });
  });
}
