import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/settings/data/models/app_component.dart';

/// Dua-hands icons (raised hands in supplication) from the MIT-licensed
/// islamic-icons library — see assets/icons/ISLAMIC_ICONS_LICENSE.txt.
const String kDuaHandsFillAsset = 'assets/icons/dua_hands_fill.svg';
const String kDuaHandsOutlineAsset = 'assets/icons/dua_hands_outline.svg';

/// "Wudhu Ablution" icon from the same islamic-icons library (fill
/// artwork only — used in dark mode). The light-mode prayer icon is the
/// "Quran Holder Outline" artwork below; neither file is deleted, each
/// brightness uses its own artwork.
const String kWudhuAblutionFillAsset = 'assets/icons/wudhu_ablution_fill.svg';

/// "Quran Holder Outline" icon from the same islamic-icons library
/// (outline artwork only — used in light mode).
const String kQuranHolderOutlineAsset = 'assets/icons/quran_holder_outline.svg';

/// "Arabic Calligraphy 1" icons from the same islamic-icons library.
/// Same artwork in both files: fill for the active tab, and the light
/// stroke (outline) rendering for the inactive tab.
const String kArabicCalligraphy1FillAsset = 'assets/icons/arabic_calligraphy_1_fill.svg';
const String kArabicCalligraphy1OutlineAsset = 'assets/icons/arabic_calligraphy_1_outline.svg';

/// Builds the navigation icon for a tab: the downloaded SVG artwork when
/// the component defines one (tinted with the scheme colors, mirroring
/// `MuslimBottomNavBar`'s selected/unselected colors so the icon always
/// contrasts with the bar surface), otherwise the Material [IconData].
Widget buildTabIcon(
  BuildContext context,
  AppComponent component, {
  required bool active,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final brightnessAsset = isDark
      ? (active ? component.svgDarkIconAsset : component.svgDarkInactiveIconAsset)
      : (active ? component.svgLightIconAsset : component.svgLightInactiveIconAsset);
  final asset =
      brightnessAsset ?? (active ? component.svgIconAsset : component.svgInactiveIconAsset);
  if (asset == null) {
    return Icon(active ? component.icon : component.inactiveIcon);
  }

  final colorScheme = Theme.of(context).colorScheme;
  final color = active ? colorScheme.primary : colorScheme.onSurfaceVariant;
  return SvgPicture.asset(
    asset,
    width: 24,
    height: 24,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}
