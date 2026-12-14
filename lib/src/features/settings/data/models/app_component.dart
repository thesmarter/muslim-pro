import 'package:flutter/widgets.dart';

/// One dashboard tab. The [id] is the tab's stable identity across
/// reordering/migrations, so [icon]/[inactiveIcon]/[title] must always be
/// read from the component itself — never from the tab's position in the
/// arrangement list.
class AppComponent {
  final String id;
  final String Function(BuildContext context) title;

  /// Shorter label used by the bottom navigation bar (falls back to
  /// [title] when null).
  final String Function(BuildContext context)? shortTitle;

  final IconData icon;
  final IconData inactiveIcon;

  /// Optional SVG artwork overriding [icon]/[inactiveIcon] when present
  /// (e.g. the downloaded dua-hands icon for the duas tab). Rendered via
  /// `buildTabIcon`.
  final String? svgIconAsset;
  final String? svgInactiveIconAsset;

  /// Brightness-specific SVG artwork: when set for the current theme
  /// brightness it wins over [svgIconAsset]/[svgInactiveIconAsset]
  /// (light artwork in light mode, bright artwork in dark mode).
  final String? svgLightIconAsset;
  final String? svgLightInactiveIconAsset;
  final String? svgDarkIconAsset;
  final String? svgDarkInactiveIconAsset;

  final Widget widget;

  const AppComponent({
    required this.id,
    required this.title,
    this.shortTitle,
    required this.icon,
    required this.inactiveIcon,
    this.svgIconAsset,
    this.svgInactiveIconAsset,
    this.svgLightIconAsset,
    this.svgLightInactiveIconAsset,
    this.svgDarkIconAsset,
    this.svgDarkInactiveIconAsset,
    required this.widget,
  });
}
