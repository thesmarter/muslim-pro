import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/quran/presentation/theme/quran_library_styles.dart';
import 'package:muslim/src/features/quran/presentation/widgets/quran_library_gate.dart';
import 'package:quran_library/quran_library.dart';

/// Standalone full-surah audio player (reciter picker, downloads,
/// repeat, last-listened position) provided by `quran_library`.
class QuranSurahAudioScreen extends StatelessWidget {
  const QuranSurahAudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return QuranLibraryGate(
      child: SurahAudioScreen(
        isDark: isDark,
        languageCode: Localizations.localeOf(context).languageCode,
        style: QuranLibraryStyles.surahAudio(context, isDark: isDark),
      ),
    );
  }
}
