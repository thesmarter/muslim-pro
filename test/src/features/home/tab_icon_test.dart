import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/home/data/data_source/app_dashboard_tabs.dart';
import 'package:muslim/src/features/home/presentation/components/tab_icon.dart';

void main() {
  Future<Widget> captureIcon(WidgetTester tester, String tabId, bool active) async {
    late Widget captured;
    final component = appDashboardTabs.singleWhere((c) => c.id == tabId);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            captured = buildTabIcon(context, component, active: active);
            return const SizedBox();
          },
        ),
      ),
    );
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

  testWidgets('other tabs keep their Material icons', (tester) async {
    final icon = await captureIcon(tester, 'quran', true);
    expect(icon, isA<Icon>());
    expect((icon as Icon).icon, Icons.auto_stories_rounded);

    final inactiveIcon = await captureIcon(tester, 'prayer_times', false);
    expect(inactiveIcon, isA<Icon>());
    expect((inactiveIcon as Icon).icon, Icons.access_time_outlined);
  });
}
