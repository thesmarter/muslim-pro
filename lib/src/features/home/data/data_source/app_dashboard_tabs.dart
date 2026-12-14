import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/features/bookmark/presentation/screens/azkar_bookmarks_screen.dart';
import 'package:muslim/src/features/bookmark/presentation/screens/titles_bookmarks_screen.dart';
import 'package:muslim/src/features/duas/presentation/screens/duas_screen.dart';
import 'package:muslim/src/features/home/presentation/components/pages/titles_screen.dart';
import 'package:muslim/src/features/home/presentation/components/tab_icon.dart';
import 'package:muslim/src/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:muslim/src/features/quran/presentation/screens/quran_read_screen.dart';
import 'package:muslim/src/features/settings/data/models/app_component.dart';

/// All dashboard tabs. [id]s are stable and persisted in the saved
/// arrangement (`AppSettingsRepo.dashboardArrangementKey`) — never rename
/// them, and append new tabs instead of inserting in the middle so existing
/// arrangements upgrade cleanly (missing tabs are appended at the end, see
/// `AppSettingsRepo.getDashboardArrangement`).
final List<AppComponent> appDashboardTabs = [
  AppComponent(
    id: 'index',
    title: (context) => S.of(context).index,
    icon: Icons.menu_book_rounded,
    inactiveIcon: Icons.menu_book_outlined,
    widget: const TitlesScreen(),
  ),
  AppComponent(
    id: 'favorites_content',
    title: (context) => S.of(context).favoritesContent,
    icon: Icons.favorite_rounded,
    inactiveIcon: Icons.favorite_outline_rounded,
    widget: const TitlesBookmarksScreen(),
  ),
  AppComponent(
    id: 'favorites_zikr',
    title: (context) => S.of(context).favoritesZikr,
    shortTitle: (context) => S.of(context).shortFavoritesZikr,
    icon: Icons.star_rounded,
    inactiveIcon: Icons.star_outline_rounded,
    widget: const AzkarBookmarksScreen(),
  ),
  AppComponent(
    id: 'quran',
    title: (context) => S.of(context).sourceQuran,
    icon: Icons.auto_stories_rounded,
    inactiveIcon: Icons.auto_stories_outlined,
    // Arabic Calligraphy 1: light stroke artwork in light mode,
    // bright fill artwork in dark mode (same drawing, both files kept).
    svgLightIconAsset: kArabicCalligraphy1OutlineAsset,
    svgLightInactiveIconAsset: kArabicCalligraphy1OutlineAsset,
    svgDarkIconAsset: kArabicCalligraphy1FillAsset,
    svgDarkInactiveIconAsset: kArabicCalligraphy1FillAsset,
    widget: const QuranReadScreen(),
  ),
  AppComponent(
    id: 'prayer_times',
    title: (context) => S.of(context).prayerTimes,
    shortTitle: (context) => S.of(context).shortPrayerTimes,
    icon: Icons.access_time_rounded,
    inactiveIcon: Icons.access_time_outlined,
    // Prayer: Quran Holder Outline (light stroke) in light mode,
    // Wudhu Ablution (bright fill) in dark mode — both kept.
    svgLightIconAsset: kQuranHolderOutlineAsset,
    svgLightInactiveIconAsset: kQuranHolderOutlineAsset,
    svgDarkIconAsset: kWudhuAblutionFillAsset,
    svgDarkInactiveIconAsset: kWudhuAblutionFillAsset,
    widget: const PrayerTimesScreen(),
  ),
  AppComponent(
    id: 'duas',
    title: (context) => S.of(context).duas,
    // Fallback Material icons; the downloaded dua-hands SVG artwork wins.
    icon: Icons.front_hand,
    inactiveIcon: Icons.front_hand_outlined,
    svgIconAsset: kDuaHandsFillAsset,
    svgInactiveIconAsset: kDuaHandsOutlineAsset,
    widget: const DuasScreen(),
  ),
];
