import 'dart:async';

import 'package:cryptography_utils/cryptography_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:snggle/shared/utils/logger/app_logger.dart';

class TotpController {
  static const int periodSeconds = 30;
  static const int _periodMilliseconds = periodSeconds * Duration.millisecondsPerSecond;
  static const Duration _timerInterval = Duration(milliseconds: 16);

  final TextEditingController totpCodeTextEditingController = TextEditingController();

  final ValueNotifier<double> _timerValueNotifier = ValueNotifier<double>(0);
  Timer? _timer;

  ValueListenable<double> get timerValueListenable => _timerValueNotifier;

  void dispose() {
    _timer?.cancel();
    totpCodeTextEditingController.dispose();
    _timerValueNotifier.dispose();
  }

  void start({required String totpSecret, required void Function(int? remainingSeconds) onUpdate, DateTime? timestamp}) {
    _timer?.cancel();
    _timer = null;

    DateTime startTimestamp = DateTime.now();
    DateTime initialTimestamp = timestamp ?? startTimestamp;
    int? remainingSeconds = _refreshCode(totpSecret, initialTimestamp);
    _updateTimer(initialTimestamp, remainingSeconds);

    bool codeAvailableBool = remainingSeconds != null;
    if (codeAvailableBool) {
      int previousElapsedSeconds = startTimestamp.millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond;
      _timer = Timer.periodic(_timerInterval, (Timer timer) {
        DateTime wallClockTimestamp = DateTime.now();
        DateTime currentTimestamp = timestamp ?? wallClockTimestamp;
        int elapsedSeconds = wallClockTimestamp.millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond;
        bool elapsedSecondChangedBool = elapsedSeconds != previousElapsedSeconds;
        if (elapsedSecondChangedBool) {
          previousElapsedSeconds = elapsedSeconds;
          remainingSeconds = _refreshCode(totpSecret, currentTimestamp);
          bool codeUnavailableBool = remainingSeconds == null;
          if (codeUnavailableBool) {
            timer.cancel();
            _timer = null;
          }
        }

        _updateTimer(currentTimestamp, remainingSeconds);
        if (elapsedSecondChangedBool) {
          onUpdate(remainingSeconds);
        }
      });
    }
    onUpdate(remainingSeconds);
  }

  String _generateCode(String totpSecret, DateTime timestamp) {
    bool secretEmptyBool = totpSecret.isEmpty;
    if (secretEmptyBool) {
      return '';
    }

    try {
      return TOTP.generate(totpSecret, timestamp: timestamp);
    } catch (exception) {
      AppLogger().log(message: exception.toString());
      return '';
    }
  }

  int _getRemainingSeconds(DateTime timestamp) {
    int elapsedSeconds = timestamp.millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond;
    return periodSeconds - elapsedSeconds % periodSeconds;
  }

  int? _refreshCode(String totpSecret, DateTime timestamp) {
    String totpCode = _generateCode(totpSecret, timestamp);
    bool codeChangedBool = totpCodeTextEditingController.text != totpCode;
    if (codeChangedBool) {
      totpCodeTextEditingController.text = totpCode;
    }

    return totpCode.isEmpty ? null : _getRemainingSeconds(timestamp);
  }

  void _updateTimer(DateTime timestamp, int? remainingSeconds) {
    int elapsedMilliseconds = timestamp.millisecondsSinceEpoch % _periodMilliseconds;
    _timerValueNotifier.value = remainingSeconds == null ? 0 : 1 - elapsedMilliseconds / _periodMilliseconds;
  }
}
