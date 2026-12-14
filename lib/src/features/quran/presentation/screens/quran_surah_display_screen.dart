import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/quran/presentation/theme/quran_library_styles.dart';
import 'package:muslim/src/features/quran/presentation/widgets/quran_library_gate.dart';
import 'package:quran_library/quran_library.dart';

/// Single-surah reading view with its own pagination
/// (`SurahDisplayScreen` from `quran_library`), themed like the Mushaf.
class QuranSurahDisplayScreen extends StatelessWidget {
  const QuranSurahDisplayScreen({super.key, required this.surahNumber});

  /// Surah number 1..114.
  final int surahNumber;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return QuranLibraryGate(
      child: SurahDisplayScreen(
        parentContext: context,
        surahNumber: surahNumber.clamp(1, 114),
        isDark: isDark,
        appLanguageCode: Localizations.localeOf(context).languageCode,
        backgroundColor: scheme.surface,
        ayahSelectedBackgroundColor: scheme.primary.withValues(alpha: 0.2),
        ayahIconColor: scheme.primary,
        appIconUrlForPlayAudioInBackground: 'assets/images/app_icon.png',
        bannerStyle: QuranLibraryStyles.banner(isDark: isDark),
        basmalaStyle: QuranLibraryStyles.basmala(context, isDark: isDark),
        surahInfoStyle: QuranLibraryStyles.surahInfo(context, isDark: isDark),
        ayahStyle: QuranLibraryStyles.ayahAudio(context, isDark: isDark),
        surahStyle: QuranLibraryStyles.surahAudio(context, isDark: isDark),
        ayahDownloadManagerStyle: QuranLibraryStyles.ayahDownloadManager(context, isDark: isDark),
        tafsirStyle: QuranLibraryStyles.tafsir(context, isDark: isDark),
        tajweedMenuStyle: QuranLibraryStyles.tajweedMenu(context, isDark: isDark),
        wordInfoBottomSheetStyle: QuranLibraryStyles.wordInfo(context, isDark: isDark),
        ayahMenuStyle: QuranLibraryStyles.ayahMenu(context, isDark: isDark),
        topBottomQuranStyle: QuranLibraryStyles.topBottom(context, isDark: isDark),
        snackBarStyle: QuranLibraryStyles.snackBar(context, isDark: isDark),
        downloadFontsDialogStyle: QuranLibraryStyles.downloadFontsDialog(context, isDark: isDark),
      ),
    );
  }
}
