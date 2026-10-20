/// Light or dark, or as the phone is set.
enum AppAppearance {
  system('system'),
  light('light'),
  dark('dark');

  AppAppearance(this.code);

  /// As stored.
  final String code;

  /// [system] for none, or for a code this version doesn't know.
  static AppAppearance fromCode(String? code) =>
      values.where((appearance) => appearance.code == code).firstOrNull ??
      system;
}
