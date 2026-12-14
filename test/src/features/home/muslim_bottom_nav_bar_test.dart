import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/home/presentation/components/muslim_bottom_nav_bar.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

void main() {
  const primary = Color(0xFF00695C);
  const onSurfaceVariant = Color(0xFF37474F);

  Color iconThemeColor(WidgetTester tester, IconData icon) {
    final finder = find.ancestor(
      of: find.byIcon(icon),
      matching: find.byType(IconTheme),
    );
    final widget = tester.widget<IconTheme>(finder.first);
    return widget.data.color!;
  }

  testWidgets(
    'inactive icons/labels stay visible even when the theme '
    'bottomNavigationBarTheme paints them with the surface color',
    (tester) async {
      // Reproduces the Alheek light-theme bug: unselectedItemColor there is
      // near-white on a near-white surface, which made inactive icons
      // invisible. The bar must derive colors from the color scheme.
      final theme = ThemeData(
        colorScheme: const ColorScheme.light(
          primary: primary,
          onSurfaceVariant: onSurfaceVariant,
          surface: Colors.white,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          // Hostile values: same color as the surface.
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white,
          backgroundColor: Colors.white,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            bottomNavigationBar: MuslimBottomNavBar(
              navBarConfig: NavBarConfig(
                selectedIndex: 0,
                onItemSelected: (_) {},
                items: [
                  ItemConfig(
                    icon: const Icon(Icons.menu_book_rounded),
                    inactiveIcon: const Icon(Icons.menu_book_outlined),
                    title: 'Selected',
                  ),
                  ItemConfig(
                    icon: const Icon(Icons.star_rounded),
                    inactiveIcon: const Icon(Icons.star_outline_rounded),
                    title: 'Other',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Selected icon uses the scheme primary, inactive uses
      // onSurfaceVariant — both contrast with the white surface.
      expect(iconThemeColor(tester, Icons.menu_book_rounded), primary);
      expect(
        iconThemeColor(tester, Icons.star_outline_rounded),
        onSurfaceVariant,
      );

      // Inactive label is painted with the same visible color.
      final otherLabel = tester.widget<Text>(find.text('Other'));
      expect(otherLabel.style?.color, onSurfaceVariant);
    },
  );
}
