import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

/// Custom bottom navigation bar.
///
/// Design rules (M3-aligned, built for up to 6 tabs):
/// - Every item gets an equal share of the width (`Expanded`), so selecting
///   a tab never pushes its neighbours around.
/// - Icon + label are always visible (11sp, one line); the selected item is
///   highlighted with an animated pill, its icon and a bold label.
/// - Items are real buttons: ripple feedback, tooltip, accessibility
///   semantics (`button` + `selected` + label) and a light haptic tick.
class MuslimBottomNavBar extends StatelessWidget {
  const MuslimBottomNavBar({
    required this.navBarConfig,
    this.navBarDecoration = const NavBarDecoration(),
    this.itemAnimationProperties = const ItemAnimation(),
    this.itemWrapper,
    this.height = 72,
    super.key,
  });

  final NavBarConfig navBarConfig;
  final NavBarDecoration navBarDecoration;
  final ItemAnimation itemAnimationProperties;

  /// Optional wrapper around each nav item, e.g. to attach a showcase tour
  /// target to one tab. [index] is the item's position in the current
  /// arrangement, so callers must resolve the tab identity from their own
  /// arrangement list.
  final Widget Function(BuildContext context, int index, Widget child)? itemWrapper;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final brightness = theme.brightness;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final surfaceAlpha = brightness == Brightness.dark ? 0.85 : 0.92;
    // Derive both colors from the color scheme, which is contrast-paired
    // with `surface` in every design system. The legacy
    // BottomNavigationBarTheme colors are NOT safe here: e.g. Alheek's
    // light theme sets unselectedItemColor to onPrimary at 60% opacity
    // (near-white) on a near-white surface, making inactive icons vanish.
    final selectedColor = colorScheme.primary;
    final unselectedColor = colorScheme.onSurfaceVariant;

    return DecoratedNavBar(
      decoration: NavBarDecoration(
        // DecoratedNavBar adds its own padding (default 5) which would
        // squeeze the icon+label column inside the fixed bar height.
        padding: EdgeInsets.zero,
        color: colorScheme.surface.withValues(alpha: surfaceAlpha),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: brightness == Brightness.dark ? 0.25 : 0.06,
            ),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      ),
      // Keep a constant content height and grow for the gesture-bar inset.
      height: height + bottomInset,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: List.generate(navBarConfig.items.length, (index) {
              final isSelected = navBarConfig.selectedIndex == index;
              final item = _NavBarItem(
                item: navBarConfig.items[index],
                isSelected: isSelected,
                selectedColor: selectedColor,
                unselectedColor: unselectedColor,
                animationProperties: itemAnimationProperties,
                onTap: () {
                  HapticFeedback.selectionClick();
                  navBarConfig.onItemSelected(index);
                },
              );
              return Expanded(
                child: itemWrapper?.call(context, index, item) ?? item,
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.item,
    required this.isSelected,
    required this.selectedColor,
    required this.unselectedColor,
    required this.animationProperties,
    required this.onTap,
  });

  final ItemConfig item;
  final bool isSelected;
  final Color selectedColor;
  final Color unselectedColor;
  final ItemAnimation animationProperties;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = item.title;
    final labelColor = isSelected ? selectedColor : unselectedColor;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Tooltip(
        message: title ?? '',
        child: Semantics(
          button: true,
          selected: isSelected,
          label: title,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: animationProperties.duration,
              curve: animationProperties.curve,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? selectedColor.withValues(alpha: 0.14) : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: IconTheme(
                      key: ValueKey<bool>(isSelected),
                      data: IconThemeData(
                        // Same size for both states (M3): smaller inactive
                        // outline icons fade into the surface.
                        size: 24,
                        color: labelColor,
                      ),
                      child: isSelected ? item.icon : item.inactiveIcon,
                    ),
                  ),
                  if (title != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: item.textStyle.copyWith(
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: labelColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
