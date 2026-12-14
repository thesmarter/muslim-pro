import 'package:material_ui/material_ui.dart';

extension ColorExtension on Color {
  Color get getContrastColor {
    final luminance = computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}
