import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/values/constant.dart';
import 'package:muslim/src/features/about/presentation/screens/about_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';

Widget _app(Locale locale) {
  return MaterialApp(
    locale: locale,
    supportedLocales: S.supportedLocales,
    localizationsDelegates: S.localizationsDelegates,
    home: const AboutScreen(),
  );
}

void main() {
  setUp(() async {
    await GetIt.instance.reset();
    GetIt.instance.allowReassignment = true;
    GetIt.instance.registerFactory<PackageInfo>(
      () => PackageInfo(
        appName: 'Elmoslem Pro',
        packageName: 'com.detatech.Azkar',
        version: '3.4.1',
        buildNumber: '45',
      ),
    );
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('shows redesigned header, description, sources and privacy link (en)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(const Locale('en')));
    await tester.pump();

    // Header
    expect(find.text('Elmoslem Pro App'), findsWidgets);
    expect(find.textContaining('3.4.1'), findsWidgets);
    expect(find.text('Your Athkar, Quran & Prayers'), findsOneWidget);

    // Updated description
    expect(find.textContaining('free Islamic companion app'), findsOneWidget);

    // Updated sources
    expect(find.text('Sources & Credits'), findsOneWidget);
    expect(find.text('Quranic Universal Library (QUL)'), findsOneWidget);
    expect(find.textContaining('KFGQPC'), findsOneWidget);
    expect(find.textContaining('Aloka Network'), findsOneWidget);

    // Privacy policy link
    expect(find.text('Quick Links'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('How the app handles your data'), findsOneWidget);
    expect(find.byIcon(Icons.privacy_tip_outlined), findsOneWidget);

    // Privacy URL constant points at the published policy document.
    expect(
      kPrivacyPolicyUrl,
      'https://github.com/thesmarter/muslim-pro/blob/main/PRIVACY.md',
    );

    // Contact methods: Telegram bot and the updated official email.
    expect(find.text('Telegram Bot'), findsOneWidget);
    expect(find.text('@smart249_bot'), findsOneWidget);
    expect(find.text('mpro@smart.sd'), findsOneWidget);
    expect(kOrgEmail, 'mpro@smart.sd');
    expect(kTelegramBotUsername, '@smart249_bot');
    expect(kTelegramBotUrl, 'https://t.me/smart249_bot');
  });

  testWidgets('Arabic locale shows translated about content', (tester) async {
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(const Locale('ar')));
    await tester.pump();

    expect(find.text('سياسة الخصوصية'), findsOneWidget);
    expect(find.text('بوت تلغرام'), findsOneWidget);
    expect(find.text('@smart249_bot'), findsOneWidget);
    expect(find.text('المصادر والإحالات'), findsOneWidget);
    expect(find.text('روابط سريعة'), findsOneWidget);
    expect(find.textContaining('المسلم برو تطبيق إسلامي مجاني'), findsOneWidget);
    // Arabic sources are now properly localized (previously fell back to English).
    expect(find.text('فريق سمارت'), findsWidgets);
    expect(find.textContaining('شبكة الألوكة'), findsOneWidget);
  });

  testWidgets('no overflow on a small phone in Arabic and English', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final code in ['ar', 'en']) {
      await tester.pumpWidget(_app(Locale(code)));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'AboutScreen overflow in $code');
    }
  });
}
