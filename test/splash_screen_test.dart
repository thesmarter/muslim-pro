import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/onboarding/presentation/components/splash_screen.dart';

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
}
