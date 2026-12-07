import 'package:equatable/equatable.dart';

class ScanTotpQRPageState extends Equatable {
  final String? secret;

  const ScanTotpQRPageState({
    this.secret,
  });

  ScanTotpQRPageState copyWith({
    String? secret,
  }) {
    return ScanTotpQRPageState(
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
