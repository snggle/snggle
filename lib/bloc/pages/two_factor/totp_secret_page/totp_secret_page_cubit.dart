import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snggle/bloc/pages/two_factor/totp_secret_page/totp_secret_page_state.dart';
import 'package:snggle/shared/utils/totp_secret_input_parser.dart';

class TotpSecretPageCubit extends Cubit<TotpSecretPageState> {
  final TextEditingController secretTextEditingController = TextEditingController();

  TotpSecretPageCubit() : super(const TotpSecretPageState()) {
    secretTextEditingController.addListener(_refreshSecretValidation);
  }

  @override
  Future<void> close() async {
    secretTextEditingController.dispose();
    await super.close();
  }

  String? confirm() {
    String totpSecret = TotpSecretInputParser.fromInput(secretTextEditingController.text);
    bool secretValidBool = _isSecretValid(totpSecret);
    if (secretValidBool) {
      return totpSecret;
    }

    emit(const TotpSecretPageState(secretInvalidBool: true));
    return null;
  }

  bool isSecretInputEmpty() {
    return secretTextEditingController.text.trim().isEmpty;
  }

  void _refreshSecretValidation() {
    String totpSecret = TotpSecretInputParser.fromInput(secretTextEditingController.text);
    bool secretValidBool = _isSecretValid(totpSecret);
    if (secretValidBool) {
      emit(const TotpSecretPageState());
      return;
    }

    emit(const TotpSecretPageState(secretInvalidBool: true));
  }

  bool _isSecretValid(String totpSecret) {
    bool secretValidBool = totpSecret.isEmpty || TotpSecretInputParser.isUsableSecret(totpSecret);
    if (secretValidBool) {
      return true;
    }

    return false;
  }
}
