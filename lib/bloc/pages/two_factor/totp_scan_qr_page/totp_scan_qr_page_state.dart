import 'package:equatable/equatable.dart';

class TotpScanQrPageState extends Equatable {
  final String? secret;

  const TotpScanQrPageState({
    this.secret,
  });

  TotpScanQrPageState copyWith({
    String? secret,
  }) {
    return TotpScanQrPageState(
      secret: secret ?? this.secret,
    );
  }

  bool canReceiveQRCode() {
    return secret == null;
  }

  bool shouldFinishScanning() {
    return secret != null;
  }

  @override
  List<Object?> get props => <Object?>[secret];
}
