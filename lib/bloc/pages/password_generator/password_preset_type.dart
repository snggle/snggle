enum PasswordPresetType {
  good(minimumGoodEntropy),
  excellent(128),
  magnificent(256),
  custom(null);

  static const int minimumGoodEntropy = 112;

  final int? entropyTarget;

  const PasswordPresetType(this.entropyTarget);

  String get displayName => '${name[0].toUpperCase()}${name.substring(1)}';
}
