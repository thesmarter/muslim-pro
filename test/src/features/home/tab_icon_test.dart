import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/home/data/data_source/app_dashboard_tabs.dart';
import 'package:muslim/src/features/home/presentation/components/tab_icon.dart';

void main() {
  Future<Widget> captureIcon(
    WidgetTester tester,
    String tabId,
    bool active, {
    Brightness brightness = Brightness.light,
  }) async {
    late Widget captured;
    final component = appDashboardTabs.singleWhere((c) => c.id == tabId);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Builder(
          builder: (context) {
            captured = buildTabIcon(context, component, active: active);
            return const SizedBox();
          },
        ),
      ),
    );
    // Let the animated theme transition finish so `captured` reflects the
    // requested brightness (not the previous capture's theme).
    await tester.pump(const Duration(milliseconds: 400));
    return captured;
  }

  testWidgets('duas tab uses downloaded dua-hands SVG artwork', (tester) async {
    final activeIcon = await captureIcon(tester, 'duas', true);
    expect(activeIcon, isA<SvgPicture>());
    final activeLoader = (activeIcon as SvgPicture).bytesLoader;
    expect(activeLoader, isA<SvgAssetLoader>());
    expect(
      (activeLoader as SvgAssetLoader).assetName,
      kDuaHandsFillAsset,
    );

    final inactiveIcon = await captureIcon(tester, 'duas', false);
    expect(inactiveIcon, isA<SvgPicture>());
    final inactiveLoader = (inactiveIcon as SvgPicture).bytesLoader;
    expect(
      (inactiveLoader as SvgAssetLoader).assetName,
      kDuaHandsOutlineAsset,
    );
  });

  testWidgets('quran tab: calligraphy outline in light, fill in dark', (tester) async {
    final lightIcon = await captureIcon(tester, 'quran', true);
    expect(lightIcon, isA<SvgPicture>());
    expect(
      ((lightIcon as SvgPicture).bytesLoader as SvgAssetLoader).assetName,
      kArabicCalligraphy1OutlineAsset,
    );

    final darkIcon = await captureIcon(
      tester,
      'quran',
      true,
      brightness: Brightness.dark,
    );
    expect(darkIcon, isA<SvgPicture>());
    expect(
      ((darkIcon as SvgPicture).bytesLoader as SvgAssetLoader).assetName,
      kArabicCalligraphy1FillAsset,
    );
  });

  testWidgets('prayer tab: holder outline in light, wudhu fill in dark', (tester) async {
    final lightIcon = await captureIcon(tester, 'prayer_times', true);
    expect(lightIcon, isA<SvgPicture>());
    expect(
      ((lightIcon as SvgPicture).bytesLoader as SvgAssetLoader).assetName,
      kQuranHolderOutlineAsset,
    );

    final darkIcon = await captureIcon(
      tester,
      'prayer_times',
      false,
      brightness: Brightness.dark,
    );
    expect(darkIcon, isA<SvgPicture>());
    expect(
      ((darkIcon as SvgPicture).bytesLoader as SvgAssetLoader).assetName,
      kWudhuAblutionFillAsset,
    );
  });

  testWidgets('other tabs keep their Material icons', (tester) async {
    final icon = await captureIcon(tester, 'index', true);
    expect(icon, isA<Icon>());
    expect((icon as Icon).icon, Icons.menu_book_rounded);
  });
}
