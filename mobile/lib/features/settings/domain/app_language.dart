/// The languages the app speaks.
enum AppLanguage {
  spanish('es', 'Español'),
  english('en', 'English');

  AppLanguage(this.code, this.nativeName);

  /// ISO 639-1, as stored and as Flutter's `Locale` takes it.
  final String code;

  /// In its own language, so anyone can find theirs in the list.
  final String nativeName;

  /// Null for a code this version doesn't know (the app then follows the
  /// phone).
  static AppLanguage? fromCode(String? code) =>
      values.where((language) => language.code == code).firstOrNull;
}
