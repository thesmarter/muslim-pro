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

  /// Bundled font family that fully covers this language's script:
  /// Latin (en/fr/tr) -> `NotoSans`, Hindi -> `NotoSansDevanagari`,
  /// Urdu -> `NotoNastaliqUrdu`, Amharic -> `NotoSansEthiopic`,
  /// Arabic -> `Cairo`. Registered in `pubspec.yaml` under `fonts:`.
  ///
  /// Used as the first entry of [fontFamilyFallback] for the locale, and
  /// explicitly for this language's own name/greeting in the language
  /// pickers, so each language is always previewed in its own script's
  /// typeface regardless of the UI font currently selected.
  final String fontFamily;

  const AppLanguage({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.flag,
    required this.greeting,
    required this.fontFamily,
    this.isNew = false,
  });

  /// Right-to-left languages: Arabic and Urdu.
  bool get isRtl => code == 'ar' || code == 'ur';

  TextDirection get textDirection => isRtl ? TextDirection.rtl : TextDirection.ltr;

  Locale get locale => Locale(code);

  /// `fontFamilyFallback` chain for text written in this language: this
  /// language's own font first, then the other bundled script fonts, so
  /// glyphs the selected UI/preset font lacks (e.g. Devanagari under an
  /// Arabic display font) are supplied by a bundled font instead of
  /// depending on platform fallback. `Cairo` is last because it also
  /// covers Arabic ligatures/symbols (e.g. ﷺ) and Latin.
  List<String> get fontFamilyFallback => fontFallbacksForLocale(code);

  /// Line-height multiplier for this language's font. Nastaliq's tall
  /// ascent/descent needs a larger line height (~1.9x) to avoid glyphs
  /// clipping into neighbouring lines; other scripts use the theme's
  /// default leading (`null`).
  double? get lineHeight => code == 'ur' ? 1.9 : null;

  static const AppLanguage arabic = AppLanguage(
    code: 'ar',
    nativeName: 'العربية',
    englishName: 'Arabic',
    flag: '🇸🇦',
    greeting: 'السلام عليكم',
    fontFamily: 'Cairo',
  );

  static const AppLanguage english = AppLanguage(
    code: 'en',
    nativeName: 'English',
    englishName: 'English',
    flag: '🇬🇧',
    greeting: 'Hello',
    fontFamily: 'NotoSans',
  );

  static const AppLanguage french = AppLanguage(
    code: 'fr',
    nativeName: 'Français',
    englishName: 'French',
    flag: '🇫🇷',
    greeting: 'Bonjour',
    fontFamily: 'NotoSans',
  );

  static const AppLanguage turkish = AppLanguage(
    code: 'tr',
    nativeName: 'Türkçe',
    englishName: 'Turkish',
    flag: '🇹🇷',
    greeting: 'Merhaba',
    fontFamily: 'NotoSans',
  );

  static const AppLanguage hindi = AppLanguage(
    code: 'hi',
    nativeName: 'हिन्दी',
    englishName: 'Hindi',
    flag: '🇮🇳',
    greeting: 'नमस्ते',
    fontFamily: 'NotoSansDevanagari',
    isNew: true,
  );

  static const AppLanguage urdu = AppLanguage(
    code: 'ur',
    nativeName: 'اردو',
    englishName: 'Urdu',
    flag: '🇵🇰',
    greeting: 'السلام علیکم',
    fontFamily: 'NotoNastaliqUrdu',
    isNew: true,
  );

  static const AppLanguage amharic = AppLanguage(
    code: 'am',
    nativeName: 'አማርኛ',
    englishName: 'Amharic',
    flag: '🇪🇹',
    greeting: 'ሰላም',
    fontFamily: 'NotoSansEthiopic',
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

  /// Bundled script fonts covering every supported UI script, ordered so
  /// each script's own font comes before the general Latin/Arabic fonts:
  /// glyph resolution picks the first font in the chain that has the
  /// glyph, so mixed-script screens (the language pickers list every
  /// native name on one screen) render correctly in any UI locale.
  static const List<String> scriptFontFallbacks = [
    'NotoSansDevanagari',
    'NotoSansEthiopic',
    'NotoNastaliqUrdu',
    'NotoSans',
    'Cairo',
  ];

  /// `fontFamilyFallback` for the UI when [code] is the active locale:
  /// the locale's own script font first, then [scriptFontFallbacks].
  ///
  /// This is what the app theme (see `ThemeState.theme`) applies for
  /// every locale, including the theme presets whose fixed Arabic fonts
  /// (Cairo/Amiri/Tajawal) have no Devanagari or Ethiopic glyphs.
  static List<String> fontFallbacksForLocale(String? code) {
    final primary = fromCode(code)?.fontFamily;
    return [
      ?primary,
      for (final family in scriptFontFallbacks)
        if (family != primary) family,
    ];
  }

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
