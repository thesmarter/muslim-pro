import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/quran/presentation/theme/quran_library_styles.dart';
import 'package:quran_library/quran_library.dart';

void main() {
  group('QuranLibraryStyles.basmala', () {
    // Regression: a hand-built BasmalaStyle with null size fell back to a
    // raw 50px font in the library widget, blowing up mid-page basmalas
    // (e.g. Al-Kahf on p.293) and squeezing the remaining verses.
    testWidgets('uses the scaled library default size, not the 50px fallback', (tester) async {
      // Portrait surface: the library default is 20.sp in portrait
      // (60.sp only in landscape, which fills a wide page).
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      BasmalaStyle? captured;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              captured = QuranLibraryStyles.basmala(context, isDark: false);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(captured, isNotNull);
      expect(captured!.basmalaFontSize, isNotNull);
      expect(captured!.basmalaFontSize, inInclusiveRange(15, 30));
      expect(captured!.verticalPadding, 0);
      expect(captured!.basmalaColor, isNotNull);
    });
  });
}
