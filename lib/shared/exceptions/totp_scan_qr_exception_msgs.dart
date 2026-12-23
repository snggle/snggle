import 'package:snggle/shared/exceptions/totp_scan_qr_exception_type.dart';

class TotpScanQrExceptionMsgs {
  static String getTitle(TotpScanQrExceptionType totpScanQrExceptionType) => switch (totpScanQrExceptionType) {
    TotpScanQrExceptionType.secretInvalid => 'Invalid TOTP Secret',
    TotpScanQrExceptionType.secretNotFound => 'Missing TOTP Secret',
    TotpScanQrExceptionType.unsupportedQrCode => 'Unsupported QR Code',
    TotpScanQrExceptionType.unsupportedTotpConfiguration => 'Unsupported TOTP Config',
  };

  static String getDescriptionForQR(TotpScanQrExceptionType totpScanQrExceptionType) => switch (totpScanQrExceptionType) {
    TotpScanQrExceptionType.secretInvalid =>
      'The scanned QR code does not contain a valid TOTP Secret. Please ensure you are using a valid QR code or try entering the TOTP secret manually.',
    TotpScanQrExceptionType.secretNotFound =>
      'The scanned QR code does not contains a TOTP Secret. Please ensure you are using a valid QR code or enter the TOTP secret manually.',
    TotpScanQrExceptionType.unsupportedQrCode => 'Scan a QR code with a valid TOTP configuration or enter the TOTP secret manually.',
    TotpScanQrExceptionType.unsupportedTotpConfiguration => 'The scanned QR code contains unsupported configuration of TOTP parameters.',
  };
}
