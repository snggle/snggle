import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:snggle/shared/controllers/bottom_navigation/entries_wrapper/entry_details_page/totp_controller.dart';

void main() {
  const String totpSecret = 'wxx5vbewifu4m4hljgilbewm';
  final DateTime timestamp = DateTime.fromMillisecondsSinceEpoch(1779174562000, isUtc: true);

  group('Tests of TotpController.start()', () {
    late DateTime actualTimestamp;
    late TotpController actualTotpController;
    late List<int?> actualUpdates;

    setUp(() {
      actualTimestamp = timestamp;
      actualTotpController = TotpController(currentTimeCallback: () => actualTimestamp);
      actualUpdates = <int?>[];
    });

    tearDown(() {
      actualTotpController.dispose();
    });

    test(
      'Should [format the code and report the remaining seconds] if [the secret is valid]',
      () {
        // Act
        actualTotpController.start(
          totpSecret: totpSecret,
          onUpdate: actualUpdates.add,
        );

        // Assert
        const List<int?> expectedUpdates = <int?>[8];

        expect(actualTotpController.totpCodeTextEditingController.text, '578294');
        expect(actualUpdates, expectedUpdates);
      },
    );

    test(
      'Should [report 30 remaining seconds] if [a TOTP period has just started]',
      () {
        // Arrange
        actualTimestamp = DateTime.fromMillisecondsSinceEpoch(
          1779174540000,
          isUtc: true,
        );

        // Act
        actualTotpController.start(
          totpSecret: totpSecret,
          onUpdate: actualUpdates.add,
        );

        // Assert
        const List<int?> expectedUpdates = <int?>[30];

        expect(actualTotpController.totpCodeTextEditingController.text, '578294');
        expect(actualUpdates, expectedUpdates);
      },
    );

    test(
      'Should [refresh the code and reset the countdown] if [the clock crosses a TOTP period boundary]',
      () async {
        // Arrange
        actualTimestamp = DateTime.fromMillisecondsSinceEpoch(1779174569000, isUtc: true);
        Completer<void> actualPeriodUpdateCompleter = Completer<void>();

        // Act
        actualTotpController.start(
          totpSecret: totpSecret,
          onUpdate: (int? remainingSeconds) {
            actualUpdates.add(remainingSeconds);
            bool newPeriodBool = remainingSeconds == 30;
            if (newPeriodBool) {
              actualPeriodUpdateCompleter.complete();
            }
          },
        );
        actualTimestamp = actualTimestamp.add(const Duration(seconds: 1));
        await actualPeriodUpdateCompleter.future.timeout(const Duration(seconds: 1));

        // Assert
        const String expectedTotpCode = '328407';
        const double expectedProgress = 1;
        const List<int?> expectedUpdates = <int?>[1, 30];

        expect(actualTotpController.totpCodeTextEditingController.text, expectedTotpCode);
        expect(actualTotpController.timerValueListenable.value, expectedProgress);
        expect(actualUpdates, expectedUpdates);
      },
    );

    test(
      'Should [report NULL and leave the code empty] if [the secret is invalid]',
      () {
        // Act
        actualTotpController.start(
          totpSecret: '0000',
          onUpdate: actualUpdates.add,
        );

        // Assert
        const List<int?> expectedUpdates = <int?>[null];

        expect(
          actualTotpController.totpCodeTextEditingController.text,
          isEmpty,
        );
        expect(actualUpdates, expectedUpdates);
      },
    );

    test(
      'Should [clear the code and stop periodic updates] if [restarted with an empty secret]',
      () async {
        // Arrange
        List<int?> actualPreviousUpdates = <int?>[];
        actualTotpController.start(
          totpSecret: totpSecret,
          onUpdate: actualPreviousUpdates.add,
        );

        // Act
        // ignore: cascade_invocations
        actualTotpController.start(
          totpSecret: '',
          onUpdate: actualUpdates.add,
        );
        actualTimestamp = actualTimestamp.add(const Duration(seconds: 1));
        await Future<void>.delayed(const Duration(milliseconds: 1100));

        // Assert
        const List<int?> expectedPreviousUpdates = <int?>[8];
        const List<int?> expectedUpdates = <int?>[null];

        expect(
          actualTotpController.totpCodeTextEditingController.text,
          isEmpty,
        );
        expect(actualPreviousUpdates, expectedPreviousUpdates);
        expect(actualUpdates, expectedUpdates);
      },
    );
  });
}
