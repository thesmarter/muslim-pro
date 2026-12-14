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
  final Widget widget;

  const AppComponent({
    required this.id,
    required this.title,
    this.shortTitle,
    required this.icon,
    required this.inactiveIcon,
    required this.widget,
  });
}
