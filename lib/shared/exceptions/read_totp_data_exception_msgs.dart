import 'package:snggle/shared/exceptions/read_totp_data_exception_type.dart';

class ReadTotpDataExceptionMsgs {
  static String getTitle(ReadTotpDataExceptionType type) => switch (type) {
    ReadTotpDataExceptionType.secretInvalid => 'Invalid TOTP Secret',
    ReadTotpDataExceptionType.secretNotFound => 'Missing TOTP Secret',
    ReadTotpDataExceptionType.unsupported => 'Unsupported QR Code',
    ReadTotpDataExceptionType.unsupportedTotpConfiguration => 'Unsupported TOTP Config',
  };

  static String getDescriptionForQR(ReadTotpDataExceptionType type) => switch (type) {
    ReadTotpDataExceptionType.secretInvalid =>
      'The scanned QR code does not contain a valid TOTP Secret. Please ensure you are using a valid QR code or try entering the TOTP secret manually.',
    ReadTotpDataExceptionType.secretNotFound =>
      'The scanned QR code does not contains a TOTP Secret. Please ensure you are using a valid QR code or enter the TOTP secret manually.',
    ReadTotpDataExceptionType.unsupported => 'Scan a QR code with a valid TOTP configuration or enter the TOTP secret manually.',
    ReadTotpDataExceptionType.unsupportedTotpConfiguration => 'The scanned QR code contains unsupported configuration of TOTP parameters.',
  };
}
