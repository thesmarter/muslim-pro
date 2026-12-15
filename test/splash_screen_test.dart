import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/onboarding/presentation/components/splash_screen.dart';

const _loadingBarKey = ValueKey<String>('splashLoadingBar');
const _dotsKey = ValueKey<String>('splashDots');

/// Left edge of the sweeping segment inside the splash loading bar.
double _loadingSegmentLeft(WidgetTester tester) {
  final segment = tester
      .widgetList<Positioned>(
        find.descendant(of: find.byKey(_loadingBarKey), matching: find.byType(Positioned)),
      )
      .firstWhere((positioned) => positioned.width != null);
  return segment.left ?? double.nan;
}

/// Centre of the first of the three bouncing "..." dots.
Offset _firstDotCentre(WidgetTester tester) {
  return tester.getCenter(
    find.descendant(of: find.byKey(_dotsKey), matching: find.byType(Container)).first,
  );
}

void main() {
  group('resolveSplashVariant', () {
    DateTime at(int hour) => DateTime(2026, 12, 14, hour);

    test('explicit light always picks the light splash (B)', () {
      expect(resolveSplashVariant(SplashBrightnessMode.light, at(10)), SplashVariant.light);
      expect(resolveSplashVariant(SplashBrightnessMode.light, at(23)), SplashVariant.light);
    });

    test('explicit dark always picks the night splash (A)', () {
      expect(resolveSplashVariant(SplashBrightnessMode.dark, at(10)), SplashVariant.night);
      expect(resolveSplashVariant(SplashBrightnessMode.dark, at(23)), SplashVariant.night);
    });

    test('system follows the opening time: day = B, night = A', () {
      expect(resolveSplashVariant(SplashBrightnessMode.system, at(10)), SplashVariant.light);
      expect(resolveSplashVariant(SplashBrightnessMode.system, at(15)), SplashVariant.light);
      expect(resolveSplashVariant(SplashBrightnessMode.system, at(0)), SplashVariant.night);
      expect(resolveSplashVariant(SplashBrightnessMode.system, at(22)), SplashVariant.night);
    });

    test('day window boundaries: 06:00 light, 18:00 night', () {
      expect(resolveSplashVariant(SplashBrightnessMode.system, at(5)), SplashVariant.night);
      expect(resolveSplashVariant(SplashBrightnessMode.system, at(6)), SplashVariant.light);
      expect(resolveSplashVariant(SplashBrightnessMode.system, at(17)), SplashVariant.light);
      expect(resolveSplashVariant(SplashBrightnessMode.system, at(18)), SplashVariant.night);
    });
  });

  testWidgets('every splash variant paints without errors', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final variant in SplashVariant.values) {
      await tester.pumpWidget(MaterialApp(home: SplashScreen(variant: variant)));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();

      expect(tester.takeException(), isNull, reason: '${variant.name} threw');
      expect(find.byType(SplashScreen), findsOneWidget);
    }
  });

  testWidgets('splash variants lay out without overflow on small screens', (tester) async {
    addTearDown(tester.view.reset);

    for (final size in [const Size(320, 568), const Size(360, 640), const Size(800, 1280)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      for (final variant in SplashVariant.values) {
        await tester.pumpWidget(MaterialApp(home: SplashScreen(variant: variant)));
        await tester.pump();

        expect(
          tester.takeException(),
          isNull,
          reason: '${variant.name} overflowed at $size',
        );
      }
    }
  });

  testWidgets('AutoSplashScreen resolves by mode and clock', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Future<SplashVariant> pumpedVariant(SplashBrightnessMode mode, int hour) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AutoSplashScreen(
            brightnessMode: mode,
            now: DateTime(2026, 12, 14, hour),
            appTitle: 'Title',
            tagline: 'Tagline',
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Title'), findsOneWidget);
      return tester.widget<SplashScreen>(find.byType(SplashScreen)).variant;
    }

    expect(await pumpedVariant(SplashBrightnessMode.dark, 10), SplashVariant.night);
    expect(await pumpedVariant(SplashBrightnessMode.light, 23), SplashVariant.light);
    expect(await pumpedVariant(SplashBrightnessMode.system, 9), SplashVariant.light);
    expect(await pumpedVariant(SplashBrightnessMode.system, 21), SplashVariant.night);
  });

  testWidgets('every variant shows a loading bar; A/B also show the three dots', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final variant in SplashVariant.values) {
      await tester.pumpWidget(MaterialApp(home: SplashScreen(variant: variant)));
      await tester.pump();

      expect(
        find.byKey(_loadingBarKey),
        findsOneWidget,
        reason: '${variant.name} has no loading bar',
      );
      if (variant == SplashVariant.goldLine) {
        expect(find.byKey(_dotsKey), findsNothing, reason: 'gold-line has no dots by design');
      } else {
        expect(find.byKey(_dotsKey), findsOneWidget, reason: '${variant.name} has no dots');
      }
      expect(tester.takeException(), isNull, reason: '${variant.name} threw');
    }
  });

  testWidgets('loading bar segment and dots actually move over time', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: SplashScreen(variant: SplashVariant.night)),
    );
    // Let the one-shot entrance finish so only the idle loop is measured.
    await tester.pump(const Duration(milliseconds: 1200));

    final segmentLefts = <double>{};
    final dotYs = <double>{};
    for (var i = 0; i < 12; i++) {
      segmentLefts.add(_loadingSegmentLeft(tester));
      dotYs.add(_firstDotCentre(tester).dy);
      await tester.pump(const Duration(milliseconds: 220));
    }

    expect(tester.takeException(), isNull);
    final leftRange =
        segmentLefts.reduce((a, b) => a > b ? a : b) - segmentLefts.reduce((a, b) => a < b ? a : b);
    final dotRange = dotYs.reduce((a, b) => a > b ? a : b) - dotYs.reduce((a, b) => a < b ? a : b);
    expect(leftRange, greaterThan(20), reason: 'loading segment never swept the track');
    expect(dotRange, greaterThan(1.5), reason: 'first dot never bounced');
  });

  testWidgets('night sky animates through a full cycle without errors', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: SplashScreen(variant: SplashVariant.night)),
    );
    // Step past one whole idle loop so the sparkles and the shooting star
    // (window at phase 0.38-0.54) are all painted.
    for (var i = 0; i < 34; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('disableAnimations freezes the dots and the loading bar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const SplashScreen(variant: SplashVariant.night),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));

    final segmentLefts = <double>{};
    final dotYs = <double>{};
    for (var i = 0; i < 6; i++) {
      segmentLefts.add(_loadingSegmentLeft(tester));
      dotYs.add(_firstDotCentre(tester).dy);
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(tester.takeException(), isNull);
    expect(segmentLefts.length, 1, reason: 'loading segment moved despite reduce-motion');
    expect(dotYs.length, 1, reason: 'dot bounced despite reduce-motion');
  });
}
