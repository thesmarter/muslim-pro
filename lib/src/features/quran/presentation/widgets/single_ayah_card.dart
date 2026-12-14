import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/quran/presentation/widgets/quran_library_gate.dart';
import 'package:quran_library/quran_library.dart';

/// Renders a single ayah with the Mushaf (QPC v4) font anywhere in the app:
/// cards, lists, daily-ayah widgets, share sheets.
///
/// Wraps the library's `GetSingleAyah` so callers only pass surah/ayah
/// numbers; colours follow the app theme and initialization is gated.
class SingleAyahCard extends StatelessWidget {
  const SingleAyahCard({
    super.key,
    required this.surahNumber,
    required this.ayahNumber,
    this.fontSize,
    this.enableWordSelection = false,
    this.onWordTap,
    this.textAlign = TextAlign.center,
  });

  /// Surah number 1..114.
  final int surahNumber;

  /// Ayah number within the surah.
  final int ayahNumber;

  final double? fontSize;

  /// Makes words tappable (word-info sheet / [onWordTap]).
  final bool enableWordSelection;

  final void Function(WordRef ref)? onWordTap;

  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return QuranLibraryGate(
      child: GetSingleAyah(
        surahNumber: surahNumber.clamp(1, 114),
        ayahNumber: ayahNumber,
        fontSize: fontSize,
        textColor: scheme.onSurface,
        isDark: isDark,
        textAlign: textAlign,
        enableWordSelection: enableWordSelection,
        onWordTap: onWordTap,
      ),
    );
  }
}
