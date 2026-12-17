part of 'theme_cubit.dart';

class ThemeState extends Equatable {
  final Color color;
  final Brightness deviceBrightness;
  final bool useMaterial3;
  final Color backgroundColor;
  final bool overrideBackgroundColor;
  final bool useOldTheme;
  final String fontFamily;
  final Locale? locale;
  final ThemeBrightnessModeEnum themeBrightnessMode;
  final String? themePresetId;
  final AppThemePreset? themePreset;
  const ThemeState({
    required this.color,
    required this.deviceBrightness,
    required this.useMaterial3,
    required this.backgroundColor,
    required this.overrideBackgroundColor,
    required this.useOldTheme,
    required this.fontFamily,
    required this.locale,
    required this.themeBrightnessMode,
    this.themePresetId,
    this.themePreset,
  });

  Brightness get appBrightness {
    switch (themeBrightnessMode) {
      case ThemeBrightnessModeEnum.system:
        return deviceBrightness;

      case ThemeBrightnessModeEnum.dark:
        return Brightness.dark;

      case ThemeBrightnessModeEnum.light:
        return Brightness.light;
    }
  }

  ThemeData get theme {
    final brightness = appBrightness;
    // Bundled per-script fallbacks for the active locale (Hindi ->
    // NotoSansDevanagari, Urdu -> NotoNastaliqUrdu, Amharic ->
    // NotoSansEthiopic, Latin -> NotoSans, then every other script).
    // The user's chosen UI font (and the presets' fixed Arabic fonts)
    // stay primary; the fallback only supplies glyphs they lack, so
    // switching language never shows tofu boxes. See AppLanguage.
    final fontFallbacks = AppLanguage.fontFallbacksForLocale(
      locale?.languageCode,
    );
    final isUrdu = locale?.languageCode == 'ur';

    if (themePreset != null) {
      final customTheme = themePreset!.themeFor(brightness);
      if (customTheme != null) {
        return _themeWithFontFallback(customTheme, fontFallbacks, isUrdu);
      }
      final scheme = themePreset!.schemeFor(brightness);
      return ThemeData(
        colorScheme: scheme,
        useMaterial3: useMaterial3,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallbacks,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        appBarTheme: appBarTheme(),
        scaffoldBackgroundColor: scheme.surface,
        actionIconTheme: ActionIconThemeData(
          backButtonIconBuilder: (context) => const AppBackButton(),
        ),
      );
    }

    if (useOldTheme && !useMaterial3) {
      return ThemeData(
        useMaterial3: false,
        brightness: brightness,
        colorSchemeSeed: color,
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallbacks,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        appBarTheme: appBarTheme(),
        actionIconTheme: ActionIconThemeData(
          backButtonIconBuilder: (context) => const AppBackButton(),
        ),
      );
    }
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: color,
        brightness: brightness,
        surface: overrideBackgroundColor ? backgroundColor : null,
      ),
      appBarTheme: appBarTheme(),
      useMaterial3: useMaterial3,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFallbacks,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (context) => const AppBackButton(),
      ),
    );
  }

  /// Applies [fontFallbacks] to a preset theme whose component text
  /// styles pin an Arabic display font with `inherit: false` (Rawh ->
  /// Cairo/JannaLT, AlHeek -> Amiri, Dawaa -> Tajawal, Eman -> ...).
  /// Without this, Hindi/Amharic/Latin text in preset buttons, tabs,
  /// dialogs and chips would fall back to platform fonts only.
  static ThemeData _themeWithFontFallback(
    ThemeData theme,
    List<String> fontFallbacks,
    bool isUrdu,
  ) {
    TextStyle? withFallback(TextStyle? style) {
      if (style == null) return null;
      final existing = style.fontFamilyFallback ?? const <String>[];
      final merged = <String>[
        ...existing,
        for (final family in fontFallbacks)
          if (!existing.contains(family)) family,
      ];
      return style.copyWith(
        fontFamilyFallback: merged,
        // Nastaliq glyphs overflow the default line box; give Urdu
        // text the tall leading its fontFamily uses in the pickers.
        height: isUrdu && style.height == null ? 1.9 : style.height,
      );
    }

    ButtonStyle? buttonWithFallback(ButtonStyle? style) {
      final textStyle = style?.textStyle?.resolve(const <WidgetState>{});
      if (style == null || textStyle == null) return style;
      return style.copyWith(
        textStyle: WidgetStatePropertyAll(withFallback(textStyle)),
      );
    }

    // Material's default textTheme heights already exceed 1.9 for some
    // styles once scaled; a 1.5x factor lifts every style (including
    // null-height ones, which become 1.5) clear of Nastaliq clipping
    // without touching non-Urdu locales.
    final textTheme = theme.textTheme.apply(
      fontFamilyFallback: fontFallbacks,
      heightFactor: isUrdu ? 1.5 : 1.0,
    );
    final primaryTextTheme = theme.primaryTextTheme.apply(
      fontFamilyFallback: fontFallbacks,
      heightFactor: isUrdu ? 1.5 : 1.0,
    );

    // Note: ThemeData.copyWith has no fontFamilyFallback parameter in
    // this Flutter version, so the presets' own (null) value stays; the
    // fallbacks are carried by every text style below instead, which is
    // what Text resolution actually consults after merging.
    return theme.copyWith(
      textTheme: textTheme,
      primaryTextTheme: primaryTextTheme,
      appBarTheme: theme.appBarTheme.copyWith(
        titleTextStyle: withFallback(theme.appBarTheme.titleTextStyle),
        toolbarTextStyle: withFallback(theme.appBarTheme.toolbarTextStyle),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: buttonWithFallback(theme.elevatedButtonTheme.style),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: buttonWithFallback(theme.outlinedButtonTheme.style),
      ),
      textButtonTheme: TextButtonThemeData(
        style: buttonWithFallback(theme.textButtonTheme.style),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: buttonWithFallback(theme.filledButtonTheme.style),
      ),
      listTileTheme: theme.listTileTheme.copyWith(
        titleTextStyle: withFallback(theme.listTileTheme.titleTextStyle),
        subtitleTextStyle: withFallback(
          theme.listTileTheme.subtitleTextStyle,
        ),
        leadingAndTrailingTextStyle: withFallback(
          theme.listTileTheme.leadingAndTrailingTextStyle,
        ),
      ),
      tabBarTheme: theme.tabBarTheme.copyWith(
        labelStyle: withFallback(theme.tabBarTheme.labelStyle),
        unselectedLabelStyle: withFallback(
          theme.tabBarTheme.unselectedLabelStyle,
        ),
      ),
      bottomNavigationBarTheme: theme.bottomNavigationBarTheme.copyWith(
        selectedLabelStyle: withFallback(
          theme.bottomNavigationBarTheme.selectedLabelStyle,
        ),
        unselectedLabelStyle: withFallback(
          theme.bottomNavigationBarTheme.unselectedLabelStyle,
        ),
      ),
      dialogTheme: theme.dialogTheme.copyWith(
        titleTextStyle: withFallback(theme.dialogTheme.titleTextStyle),
        contentTextStyle: withFallback(theme.dialogTheme.contentTextStyle),
      ),
      snackBarTheme: theme.snackBarTheme.copyWith(
        contentTextStyle: withFallback(theme.snackBarTheme.contentTextStyle),
      ),
      chipTheme: theme.chipTheme.copyWith(
        labelStyle: withFallback(theme.chipTheme.labelStyle),
        secondaryLabelStyle: withFallback(
          theme.chipTheme.secondaryLabelStyle,
        ),
      ),
    );
  }

  AppBarTheme appBarTheme() {
    return const AppBarTheme(
      scrolledUnderElevation: 10,
      elevation: 0,
      centerTitle: true,
    );
  }

  ThemeState copyWith({
    Color? color,
    Brightness? deviceBrightness,
    bool? useMaterial3,
    Color? backgroundColor,
    bool? overrideBackgroundColor,
    bool? useOldTheme,
    String? fontFamily,
    Locale? locale,
    ThemeBrightnessModeEnum? themeBrightnessMode,
    String? themePresetId,
    AppThemePreset? themePreset,
  }) {
    return ThemeState(
      color: color ?? this.color,
      deviceBrightness: deviceBrightness ?? this.deviceBrightness,
      useMaterial3: useMaterial3 ?? this.useMaterial3,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      overrideBackgroundColor: overrideBackgroundColor ?? this.overrideBackgroundColor,
      useOldTheme: useOldTheme ?? this.useOldTheme,
      fontFamily: fontFamily ?? this.fontFamily,
      locale: locale ?? this.locale,
      themeBrightnessMode: themeBrightnessMode ?? this.themeBrightnessMode,
      themePresetId: themePresetId ?? this.themePresetId,
      themePreset: themePreset ?? this.themePreset,
    );
  }

  @override
  List<Object?> get props {
    return [
      color,
      deviceBrightness,
      useMaterial3,
      backgroundColor,
      overrideBackgroundColor,
      useOldTheme,
      fontFamily,
      locale,
      themeBrightnessMode,
      themePresetId,
      themePreset,
    ];
  }
}
