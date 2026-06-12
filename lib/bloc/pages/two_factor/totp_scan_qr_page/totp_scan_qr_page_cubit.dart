import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/two_factor/totp_scan_qr_page/totp_scan_qr_page_state.dart';
import 'package:snggle/shared/exceptions/totp_scan_qr_exception.dart';
import 'package:snggle/shared/exceptions/totp_scan_qr_exception_type.dart';
import 'package:snggle/shared/utils/logger/app_logger.dart';
import 'package:snggle/shared/utils/logger/log_level.dart';
import 'package:snggle/shared/utils/totp_secret_input_parser.dart';

class TotpScanQrPageCubit extends Cubit<TotpScanQrPageState> {
  final ValueNotifier<double> progressNotifier;
  final void Function(TotpScanQrExceptionType totpScanQrExceptionType) _onError;

  TotpScanQrPageCubit({
    required this._onError,
  }) : progressNotifier = ValueNotifier<double>(0),
       super(const TotpScanQrPageState());

  @override
  Future<void> close() {
    progressNotifier.dispose();
    return super.close();
  }

  void processQR(String data) {
    if (state.canReceiveQRCode() == false) {
      return;
    }

    String totpSecret;
    try {
      totpSecret = TotpSecretInputParser.fromInput(data, inputFromQrBool: true);
      bool secretInvalidBool = TotpSecretInputParser.isUsableSecret(totpSecret) == false;
      if (secretInvalidBool) {
        throw const TotpScanQrException(TotpScanQrExceptionType.secretInvalid);
      }
    } on TotpScanQrException catch (totpScanQrException) {
      _onError(totpScanQrException.totpScanQrExceptionType);
      return;
    } catch (_) {
      AppLogger().log(message: 'Camera received a QR code that could not be processed', logLevel: LogLevel.warning);
      return;
    }

    emit(TotpScanQrPageState(secret: totpSecret));
  }

  void reset() {
    progressNotifier.value = 0;

    emit(const TotpScanQrPageState());
  }
}
