import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/features/localization/data/app_language.dart';
import 'package:muslim/src/features/localization/presentation/components/app_language_tile.dart';
import 'package:muslim/src/features/localization/presentation/screens/app_language_screen.dart';
import 'package:muslim/src/features/onboarding/presentation/screens/language_selection_screen.dart';
import 'package:muslim/src/features/settings/data/repository/app_settings_repo.dart';
import 'package:muslim/src/features/themes/data/models/app_theme_preset.dart';
import 'package:muslim/src/features/themes/data/models/theme_brightness_mode_enum.dart';
import 'package:muslim/src/features/themes/presentation/controller/cubit/theme_cubit.dart';

class _MockThemeCubit extends Mock implements ThemeCubit {}

class _MockAppSettingsRepo extends Mock implements AppSettingsRepo {}

ThemeState _themeState(Locale locale, {AppThemePreset? preset}) {
  return ThemeState(
    color: Colors.green,
    deviceBrightness: Brightness.light,
    useMaterial3: true,
    backgroundColor: Colors.white,
    overrideBackgroundColor: false,
    useOldTheme: false,
    fontFamily: 'Roboto',
    locale: locale,
    themeBrightnessMode: ThemeBrightnessModeEnum.system,
    themePresetId: preset?.id,
    themePreset: preset,
  );
}

Widget _localizedApp(Widget home, Locale locale) {
  return MaterialApp(
    locale: locale,
    supportedLocales: S.supportedLocales,
    localizationsDelegates: S.localizationsDelegates,
    home: home,
  );
}

void main() {
  group('AppLanguage catalogue', () {
    test('contains the original four languages plus Hindi, Urdu, Amharic', () {
      expect(
        AppLanguage.all.map((language) => language.code),
        ['ar', 'en', 'fr', 'tr', 'hi', 'ur', 'am'],
      );
    });

    test('generated supportedLocales match the catalogue', () {
      final localeCodes = S.supportedLocales.map((locale) => locale.languageCode).toSet();
      final catalogueCodes = AppLanguage.all.map((language) => language.code).toSet();
      expect(localeCodes, catalogueCodes);
    });

    test('fallback is Arabic, not the alphabetically-first locale', () {
      expect(AppLanguage.fallback.code, 'ar');
      expect(AppLanguage.fromCodeOrFallback('de').code, 'ar');
      expect(AppLanguage.fromCodeOrFallback(null).code, 'ar');
      // The generated list starts with Amharic alphabetically.
      expect(S.supportedLocales.first.languageCode, 'am');
    });

    test('lookup and support checks', () {
      expect(AppLanguage.fromCode('hi')?.englishName, 'Hindi');
      expect(AppLanguage.fromCode('ur')?.englishName, 'Urdu');
      expect(AppLanguage.fromCode('am')?.englishName, 'Amharic');
      expect(AppLanguage.fromCode('xx'), isNull);
      expect(AppLanguage.isSupported('hi'), isTrue);
      expect(AppLanguage.isSupported('ur'), isTrue);
      expect(AppLanguage.isSupported('am'), isTrue);
      expect(AppLanguage.isSupported('de'), isFalse);
      expect(AppLanguage.isSupported(null), isFalse);
    });

    test('Arabic and Urdu are RTL, the rest are LTR', () {
      expect(AppLanguage.arabic.isRtl, isTrue);
      expect(AppLanguage.urdu.isRtl, isTrue);
      expect(AppLanguage.hindi.isRtl, isFalse);
      expect(AppLanguage.amharic.isRtl, isFalse);
      expect(AppLanguage.english.isRtl, isFalse);
    });

    test('new languages are flagged, old ones are not', () {
      expect(AppLanguage.hindi.isNew, isTrue);
      expect(AppLanguage.urdu.isNew, isTrue);
      expect(AppLanguage.amharic.isNew, isTrue);
      expect(AppLanguage.arabic.isNew, isFalse);
      expect(AppLanguage.english.isNew, isFalse);
    });

    test('every language is linked to a bundled font for its script', () {
      final expectedFont = {
        'ar': 'Cairo',
        'en': 'NotoSans',
        'fr': 'NotoSans',
        'tr': 'NotoSans',
        'hi': 'NotoSansDevanagari',
        'ur': 'NotoNastaliqUrdu',
        'am': 'NotoSansEthiopic',
      };
      for (final language in AppLanguage.all) {
        expect(language.fontFamily, expectedFont[language.code], reason: language.code);
        // The locale fallback chain leads with the language's own font
        // and still covers every other supported script.
        expect(language.fontFamilyFallback.first, language.fontFamily);
        expect(
          language.fontFamilyFallback,
          containsAll(AppLanguage.scriptFontFallbacks),
        );
        expect(
          AppLanguage.fontFallbacksForLocale(language.code),
          language.fontFamilyFallback,
        );
      }
      // Nastaliq needs tall leading; the other script fonts do not.
      expect(AppLanguage.urdu.lineHeight, isNotNull);
      expect(AppLanguage.hindi.lineHeight, isNull);
      expect(AppLanguage.french.lineHeight, isNull);
      expect(AppLanguage.turkish.lineHeight, isNull);
    });

    test('theme carries the locale font fallback chain', () {
      final expectedFirst = {
        'hi': 'NotoSansDevanagari',
        'ur': 'NotoNastaliqUrdu',
        'am': 'NotoSansEthiopic',
        'fr': 'NotoSans',
        'tr': 'NotoSans',
      };
      for (final entry in expectedFirst.entries) {
        final theme = _themeState(Locale(entry.key)).theme;
        // ThemeData applies fontFamilyFallback to its default textTheme
        // instead of storing it, so assert on the resulting body style.
        final fallback = theme.textTheme.bodyMedium!.fontFamilyFallback;
        expect(fallback, isNotNull, reason: entry.key);
        expect(fallback!.first, entry.value, reason: entry.key);
      }
    });

    test('preset themes inherit script fallbacks on pinned text styles', () {
      // Rawh pins Cairo/JannaLT with inherit:false on buttons, tabs,
      // chips and dialogs; Hindi glyphs are absent from both fonts.
      final theme = _themeState(
        const Locale('hi'),
        preset: AppThemePreset.findById('rawh'),
      ).theme;

      expect(
        theme.textTheme.bodyMedium!.fontFamilyFallback,
        contains('NotoSansDevanagari'),
      );
      final buttonText = theme.elevatedButtonTheme.style!.textStyle!.resolve(const <WidgetState>{});
      expect(buttonText!.fontFamilyFallback, contains('NotoSansDevanagari'));
      expect(
        theme.chipTheme.labelStyle!.fontFamilyFallback,
        contains('NotoSansDevanagari'),
      );
      expect(
        theme.tabBarTheme.labelStyle!.fontFamilyFallback,
        contains('NotoSansDevanagari'),
      );
      expect(
        theme.dialogTheme.titleTextStyle!.fontFamilyFallback,
        contains('NotoSansDevanagari'),
      );
    });

    test('search matches native name, English name and code', () {
      expect(AppLanguage.hindi.matchesQuery('hindi'), isTrue);
      expect(AppLanguage.hindi.matchesQuery('हिन्दी'), isTrue);
      expect(AppLanguage.hindi.matchesQuery('HI'), isTrue);
      expect(AppLanguage.amharic.matchesQuery('አማርኛ'), isTrue);
      expect(AppLanguage.urdu.matchesQuery('urdu'), isTrue);
      expect(AppLanguage.english.matchesQuery('hindi'), isFalse);
      expect(AppLanguage.english.matchesQuery(''), isTrue);
    });
  });

  group('generated localizations', () {
    for (final (code, appLanguage) in [
      ('hi', 'ऐप भाषा'),
      ('ur', 'ایپ کی زبان'),
      ('am', 'የመተግበሪያ ቋንቋ'),
    ]) {
      testWidgets('$code locale resolves its translations', (tester) async {
        await tester.pumpWidget(
          _localizedApp(
            Builder(
              builder: (context) => Text(S.of(context).appLanguage),
            ),
            Locale(code),
          ),
        );
        await tester.pump();
        expect(find.text(appLanguage), findsOneWidget);
      });
    }
  });

  group('generated localizations (fr)', () {
    testWidgets('fr getValue is translated, not the English fallback', (tester) async {
      String? sunrise;
      String? makkah;
      await tester.pumpWidget(
        _localizedApp(
          Builder(
            builder: (context) {
              sunrise = S.of(context).getValue('sunrise');
              makkah = S.of(context).getValue('makkah_haram');
              return const SizedBox();
            },
          ),
          const Locale('fr'),
        ),
      );
      await tester.pump();
      expect(sunrise, 'Lever du soleil');
      expect(makkah, 'Adhan du Haram de La Mecque');
    });
  });

  group('AppLanguageTile', () {
    testWidgets('native name uses the language’s own script font', (tester) async {
      for (final language in [
        AppLanguage.hindi,
        AppLanguage.urdu,
        AppLanguage.amharic,
        AppLanguage.french,
        AppLanguage.turkish,
      ]) {
        await tester.pumpWidget(
          _localizedApp(
            Scaffold(
              body: AppLanguageTile(language: language, selected: false, onTap: () {}),
            ),
            const Locale('en'),
          ),
        );
        await tester.pump();
        final text = tester.widget<Text>(find.text(language.nativeName));
        expect(text.style!.fontFamily, language.fontFamily, reason: language.code);
        expect(
          text.style!.fontFamilyFallback,
          contains(language.fontFamily),
          reason: language.code,
        );
      }
    });
    testWidgets('shows native name, English name and selected check', (tester) async {
      await tester.pumpWidget(
        _localizedApp(
          Scaffold(
            body: AppLanguageTile(
              language: AppLanguage.hindi,
              selected: true,
              onTap: () {},
            ),
          ),
          const Locale('en'),
        ),
      );
      await tester.pump();

      expect(find.text('हिन्दी'), findsOneWidget);
      expect(find.text('Hindi'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      // Hindi is new, so the localized "New" badge is shown.
      expect(find.text('New'), findsOneWidget);
    });
  });

  group('AppLanguageScreen', () {
    late _MockThemeCubit mockThemeCubit;

    setUp(() {
      mockThemeCubit = _MockThemeCubit();
      when(() => mockThemeCubit.state).thenReturn(_themeState(const Locale('en')));
      when(() => mockThemeCubit.stream).thenAnswer((_) => const Stream.empty());
      when(
        () => mockThemeCubit.changeAppLocale(any()),
      ).thenAnswer((_) async {});
    });

    Future<void> pumpSettings(WidgetTester tester) async {
      // Tall surface so the lazily-built ListView builds every tile.
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _localizedApp(
          BlocProvider<ThemeCubit>.value(
            value: mockThemeCubit,
            child: const AppLanguageScreen(),
          ),
          const Locale('en'),
        ),
      );
      await tester.pump();
    }

    testWidgets('lists all seven languages including the new ones', (tester) async {
      await pumpSettings(tester);

      expect(find.text('हिन्दी'), findsOneWidget);
      expect(find.text('اردو'), findsOneWidget);
      expect(find.text('አማርኛ'), findsOneWidget);
      expect(find.text('العربية'), findsWidgets);
    });

    testWidgets('renders without overflow in every supported locale', (tester) async {
      for (final language in AppLanguage.all) {
        when(() => mockThemeCubit.state).thenReturn(_themeState(Locale(language.code)));
        await pumpSettings(tester);
        await tester.pumpWidget(const SizedBox());
        expect(tester.takeException(), isNull, reason: language.code);
      }
    });

    testWidgets('tapping a language applies it immediately', (tester) async {
      await pumpSettings(tester);

      await tester.tap(find.text('اردو'));
      await tester.pump();

      verify(() => mockThemeCubit.changeAppLocale('ur')).called(1);
    });

    testWidgets('search filters the language list', (tester) async {
      await pumpSettings(tester);

      await tester.enterText(find.byType(TextField), 'hindi');
      await tester.pump();

      expect(find.text('हिन्दी'), findsOneWidget);
      expect(find.text('اردو'), findsNothing);
      expect(find.text('አማርኛ'), findsNothing);
    });
  });

  group('LanguageSelectionScreen (first run)', () {
    late _MockThemeCubit mockThemeCubit;

    setUp(() async {
      await GetIt.instance.reset();
      GetIt.instance.allowReassignment = true;

      mockThemeCubit = _MockThemeCubit();
      when(() => mockThemeCubit.state).thenReturn(_themeState(const Locale('en')));
      when(() => mockThemeCubit.stream).thenAnswer((_) => const Stream.empty());

      final mockSettingsRepo = _MockAppSettingsRepo();
      when(() => mockSettingsRepo.currentVersion).thenReturn('1.0.0');
      when(
        () => mockSettingsRepo.changeLanguageChosen(value: any(named: 'value')),
      ).thenAnswer((_) async {});

      GetIt.instance.registerLazySingleton<ThemeCubit>(() => mockThemeCubit);
      GetIt.instance.registerLazySingleton<AppSettingsRepo>(() => mockSettingsRepo);
      // PackageInfo is only read when Continue is tapped, which this test
      // does not do (navigation to Home would need the full app graph).
    });

    tearDown(() async {
      await GetIt.instance.reset();
    });

    testWidgets('preselects device language and previews its greeting', (tester) async {
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _localizedApp(const LanguageSelectionScreen(), const Locale('en')),
      );
      await tester.pump();

      // English is preselected, so its greeting is previewed.
      expect(find.text('Choose Your Language'), findsOneWidget);
      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      // All languages are offered, including the new ones.
      expect(find.text('हिन्दी'), findsOneWidget);
      expect(find.text('አማርኛ'), findsOneWidget);

      // Selecting Hindi updates the greeting preview.
      await tester.tap(find.text('हिन्दी'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('नमस्ते'), findsOneWidget);
    });

    testWidgets('greeting preview uses the selected language’s font', (tester) async {
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _localizedApp(const LanguageSelectionScreen(), const Locale('en')),
      );
      await tester.pump();

      for (final (name, greeting, font) in [
        ('اردو', 'السلام علیکم', 'NotoNastaliqUrdu'),
        ('Français', 'Bonjour', 'NotoSans'),
        ('Türkçe', 'Merhaba', 'NotoSans'),
        ('አማርኛ', 'ሰላም', 'NotoSansEthiopic'),
      ]) {
        await tester.tap(find.text(name));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        final text = tester.widget<Text>(find.text(greeting));
        expect(text.style!.fontFamily, font, reason: greeting);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _localizedApp(const LanguageSelectionScreen(), const Locale('en')),
        );
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
    });
  });
}
