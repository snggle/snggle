enum TotpScanQrExceptionType {
  secretInvalid,
  secretNotFound,
  unsupportedQrCode,

  /// TOTP configuration defines algorithm, period and number of digits. We only support the default configuration: SHA-1, 30 seconds, 6 digits, as defined in cryptography_utils.
  unsupportedTotpConfiguration,
}
