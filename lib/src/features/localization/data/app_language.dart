import 'package:flutter/widgets.dart';

/// Catalogue of the languages the app UI is translated into.
///
/// This is the single source of truth for language pickers (first-run
/// selection and Settings -> App Language): display names, flags and
/// directionality live here instead of being duplicated per screen.
/// The order matches the historical order of the original four languages,
/// with the newer ones appended.
class AppLanguage {
  /// BCP-47 language code, e.g. `ar`, `hi`, `ur`, `am`.
  final String code;

  /// The language's name in its own script, e.g. `العربية`, `हिन्दी`.
  final String nativeName;

  /// The language's name in English, e.g. `Arabic`, `Hindi`.
  final String englishName;

  /// Flag emoji shown next to the language names.
  final String flag;

  /// A greeting in the language itself, shown as a live preview on the
  /// first-run language selection screen.
  final String greeting;

  /// Whether this language was added recently (gets a "New" badge).
  final bool isNew;

  const AppLanguage({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.flag,
    required this.greeting,
    this.isNew = false,
  });

  /// Right-to-left languages: Arabic and Urdu.
  bool get isRtl => code == 'ar' || code == 'ur';

  TextDirection get textDirection => isRtl ? TextDirection.rtl : TextDirection.ltr;

  Locale get locale => Locale(code);

  static const AppLanguage arabic = AppLanguage(
    code: 'ar',
    nativeName: 'العربية',
    englishName: 'Arabic',
    flag: '🇸🇦',
    greeting: 'السلام عليكم',
  );

  static const AppLanguage english = AppLanguage(
    code: 'en',
    nativeName: 'English',
    englishName: 'English',
    flag: '🇬🇧',
    greeting: 'Hello',
  );

  static const AppLanguage french = AppLanguage(
    code: 'fr',
    nativeName: 'Français',
    englishName: 'French',
    flag: '🇫🇷',
    greeting: 'Bonjour',
  );

  static const AppLanguage turkish = AppLanguage(
    code: 'tr',
    nativeName: 'Türkçe',
    englishName: 'Turkish',
    flag: '🇹🇷',
    greeting: 'Merhaba',
  );

  static const AppLanguage hindi = AppLanguage(
    code: 'hi',
    nativeName: 'हिन्दी',
    englishName: 'Hindi',
    flag: '🇮🇳',
    greeting: 'नमस्ते',
    isNew: true,
  );

  static const AppLanguage urdu = AppLanguage(
    code: 'ur',
    nativeName: 'اردو',
    englishName: 'Urdu',
    flag: '🇵🇰',
    greeting: 'السلام علیکم',
    isNew: true,
  );

  static const AppLanguage amharic = AppLanguage(
    code: 'am',
    nativeName: 'አማርኛ',
    englishName: 'Amharic',
    flag: '🇪🇹',
    greeting: 'ሰላም',
    isNew: true,
  );

  /// Every supported UI language, in display order.
  static const List<AppLanguage> all = [
    arabic,
    english,
    french,
    turkish,
    hindi,
    urdu,
    amharic,
  ];

  /// The app's default/fallback language when the device language is not
  /// supported. Note this cannot rely on `S.supportedLocales.first`, whose
  /// order is generated alphabetically.
  static const AppLanguage fallback = arabic;

  static bool isSupported(String? code) {
    if (code == null || code.isEmpty) return false;
    return all.any((language) => language.code == code);
  }

  /// The supported language for [code], or null when unsupported.
  static AppLanguage? fromCode(String? code) {
    if (code == null || code.isEmpty) return null;
    for (final language in all) {
      if (language.code == code) return language;
    }
    return null;
  }

  /// The supported language for [code], falling back to [fallback].
  static AppLanguage fromCodeOrFallback(String? code) => fromCode(code) ?? fallback;

  /// Whether [query] matches this language by native name, English name or
  /// language code (used by the Settings language search field).
  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return code.toLowerCase().contains(normalized) ||
        nativeName.toLowerCase().contains(normalized) ||
        englishName.toLowerCase().contains(normalized);
  }
}
