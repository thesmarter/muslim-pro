import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/features/quran/data/repository/mushaf_fonts_download_service.dart';
import 'package:muslim/src/features/quran/data/repository/quran_library_service.dart';
import 'package:muslim/src/features/quran/presentation/widgets/quran_library_gate.dart';

class _MockQuranLibraryService extends Mock implements QuranLibraryService {}

class _MockMushafFonts extends Mock implements MushafFontsDownloadService {}

Widget _gateApp() {
  return const MaterialApp(
    locale: Locale('en'),
    supportedLocales: S.supportedLocales,
    localizationsDelegates: S.localizationsDelegates,
    home: QuranLibraryGate(child: Text('READY')),
  );
}

Widget _app(Future<void> Function() initialization, {VoidCallback? onReady}) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: S.supportedLocales,
    localizationsDelegates: S.localizationsDelegates,
    home: QuranLibraryGate(
      initialization: initialization,
      onReady: onReady,
      child: const Text('READY'),
    ),
  );
}

void main() {
  testWidgets('shows child and calls onReady after successful init', (tester) async {
    var readyCalls = 0;
    await tester.pumpWidget(
      _app(() async {}, onReady: () => readyCalls++),
    );
    await tester.pumpAndSettle();

    expect(find.text('READY'), findsOneWidget);
    expect(readyCalls, 1);
  });

  testWidgets('shows loading state while init is pending', (tester) async {
    final completer = Completer<void>();
    await tester.pumpWidget(_app(() => completer.future));
    await tester.pump();

    // Loading branch (spinner + localized label) is shown, child is not.
    // Assert on the label: find.byType(CircularProgressIndicator) is
    // unreliable for this subtree in widget tests.
    expect(find.text('Loading the Mushaf…'), findsOneWidget);
    expect(find.text('READY'), findsNothing);

    completer.complete();
    await tester.pumpAndSettle();
    expect(find.text('READY'), findsOneWidget);
  });

  testWidgets('shows error state and retry re-runs initialization', (tester) async {
    var attempts = 0;
    Future<void> flaky() async {
      attempts++;
      if (attempts == 1) throw StateError('boom');
    }

    await tester.pumpWidget(_app(flaky));
    await tester.pumpAndSettle();

    expect(find.text('READY'), findsNothing);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('READY'), findsOneWidget);
  });

  group('font seeding fast path', () {
    late _MockQuranLibraryService service;
    late _MockMushafFonts fonts;

    setUp(() {
      service = _MockQuranLibraryService();
      fonts = _MockMushafFonts();
      when(() => service.ensureInitialized()).thenAnswer((_) async {});
      when(() => service.currentPageNumber).thenReturn(42);
      when(() => service.warmUpMushafFont(any())).thenAnswer((_) async {});
      sl.registerSingleton<QuranLibraryService>(service);
      sl.registerSingleton<MushafFontsDownloadService>(fonts);
    });

    tearDown(() async {
      await sl.unregister<QuranLibraryService>();
      await sl.unregister<MushafFontsDownloadService>();
    });

    testWidgets('complete window skips the blocking seed wait', (tester) async {
      when(() => fonts.isWindowSeeded(any())).thenAnswer((_) async => true);
      when(() => fonts.pageFontExists(any())).thenAnswer((_) async => true);

      await tester.pumpWidget(_gateApp());
      await tester.pumpAndSettle();

      expect(find.text('READY'), findsOneWidget);
      verify(() => fonts.isWindowSeeded(42)).called(1);
      verifyNever(
        () => fonts.seedAround(any(), onProgress: any(named: 'onProgress')),
      );
      verify(() => service.warmUpMushafFont(42)).called(1);
    });

    testWidgets('incomplete window still seeds before showing the page', (
      tester,
    ) async {
      when(() => fonts.isWindowSeeded(any())).thenAnswer((_) async => false);
      when(
        () => fonts.seedAround(
          any(),
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});
      when(() => fonts.pageFontExists(any())).thenAnswer((_) async => true);

      await tester.pumpWidget(_gateApp());
      await tester.pumpAndSettle();

      expect(find.text('READY'), findsOneWidget);
      verify(
        () => fonts.seedAround(
          any(),
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
    });
  });
}
