import 'package:flutter_test/flutter_test.dart';
import 'package:snggle/bloc/pages/two_factor/totp_scan_qr_page/totp_scan_qr_page_state.dart';

void main() {
  group('Tests of TotpScanQrPageState.canReceiveQRCode()', () {
    test('Should [return TRUE] if [secret ABSENT]', () {
      // Arrange
      TotpScanQrPageState actualTotpScanQrPageState = const TotpScanQrPageState();

      // Act
      bool actualScanningEnabledBool = actualTotpScanQrPageState.canReceiveQRCode();

      // Assert
      expect(actualScanningEnabledBool, true);
    });

    test('Should [return FALSE] if [secret HAS VALUE]', () {
      // Arrange
      TotpScanQrPageState actualTotpScanQrPageState = const TotpScanQrPageState(secret: 'jbswy3dpehpk3pxp');

      // Act
      bool actualScanningEnabledBool = actualTotpScanQrPageState.canReceiveQRCode();

      // Assert
      expect(actualScanningEnabledBool, false);
    });
  });

  group('Tests of TotpScanQrPageState.shouldFinishScanning()', () {
    test('Should [return TRUE] if [secret HAS VALUE]', () {
      // Arrange
      TotpScanQrPageState actualTotpScanQrPageState = const TotpScanQrPageState(secret: 'jbswy3dpehpk3pxp');

      // Act
      bool actualFinishScanningBool = actualTotpScanQrPageState.shouldFinishScanning();

      // Assert
      expect(actualFinishScanningBool, true);
    });

    test('Should [return FALSE] if [secret ABSENT]', () {
      // Arrange
      TotpScanQrPageState actualTotpScanQrPageState = const TotpScanQrPageState();

      // Act
      bool actualFinishScanningBool = actualTotpScanQrPageState.shouldFinishScanning();

      // Assert
      expect(actualFinishScanningBool, false);
    });
  });
}
