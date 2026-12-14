import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/settings/data/models/app_component.dart';

/// Dua-hands icons (raised hands in supplication) from the MIT-licensed
/// islamic-icons library — see assets/icons/ISLAMIC_ICONS_LICENSE.txt.
const String kDuaHandsFillAsset = 'assets/icons/dua_hands_fill.svg';
const String kDuaHandsOutlineAsset = 'assets/icons/dua_hands_outline.svg';

/// Builds the navigation icon for a tab: the downloaded SVG artwork when
/// the component defines one (tinted with the scheme colors, mirroring
/// `MuslimBottomNavBar`'s selected/unselected colors so the icon always
/// contrasts with the bar surface), otherwise the Material [IconData].
Widget buildTabIcon(
  BuildContext context,
  AppComponent component, {
  required bool active,
}) {
  final asset = active
      ? component.svgIconAsset
      : component.svgInactiveIconAsset;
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
