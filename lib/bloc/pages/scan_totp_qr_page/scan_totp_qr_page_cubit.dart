import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/scan_totp_qr_page/scan_totp_qr_page_state.dart';
import 'package:snggle/shared/exceptions/read_totp_data_exception.dart';
import 'package:snggle/shared/exceptions/read_totp_data_exception_type.dart';
import 'package:snggle/shared/utils/logger/app_logger.dart';
import 'package:snggle/shared/utils/logger/log_level.dart';
import 'package:snggle/shared/utils/totp_secret_input_parser.dart';

class ScanTotpQRPageCubit extends Cubit<ScanTotpQRPageState> {
  final ValueNotifier<double> progressNotifier;
  final void Function(ReadTotpDataExceptionType type) _onError;

  ScanTotpQRPageCubit({
    required this._onError,
  }) : progressNotifier = ValueNotifier<double>(0),
       super(const ScanTotpQRPageState());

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
        throw const ReadTotpDataException(ReadTotpDataExceptionType.secretInvalid);
      }
    } on ReadTotpDataException catch (exception) {
      _onError(exception.readTotpDataExceptionType);
      return;
    } catch (_) {
      AppLogger().log(message: 'Camera received a QR code that could not be processed', logLevel: LogLevel.warning);
      return;
    }

    emit(ScanTotpQRPageState(secret: totpSecret));
  }

  void reset() {
    progressNotifier.value = 0;

    emit(const ScanTotpQRPageState());
  }
}
