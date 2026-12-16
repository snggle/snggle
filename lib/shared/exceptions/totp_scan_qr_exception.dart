import 'package:equatable/equatable.dart';
import 'package:snggle/shared/exceptions/totp_scan_qr_exception_type.dart';

class TotpScanQrException extends Equatable implements Exception {
  final TotpScanQrExceptionType totpScanQrExceptionType;

  const TotpScanQrException(this.totpScanQrExceptionType);

  @override
  List<Object> get props => <Object>[totpScanQrExceptionType];
}
