import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/quran/data/models/quran_target.dart';
import 'package:muslim/src/features/quran/presentation/theme/quran_library_styles.dart';
import 'package:muslim/src/features/quran/presentation/widgets/quran_library_gate.dart';
import 'package:quran_library/quran_library.dart';

/// One Mushaf page or an inclusive page range (`QuranPagesScreen`),
/// with optional programmatic ayah highlighting.
///
/// Pass exactly one of [page] or `startPage`..`endPage`. Highlighting can
/// be given as unique ayah numbers, surah→ayahs maps, records, or texts
/// like `"2:30-2:35"` (see [QuranTarget.parseRange] for the text format).
class QuranPageRangeScreen extends StatelessWidget {
  const QuranPageRangeScreen({
    super.key,
    this.page,
    this.startPage,
    this.endPage,
    this.highlightedAyahs = const [],
    this.highlightedAyahNumbersBySurah = const {},
    this.highlightedRangesText = const [],
    this.enableMultiSelect = false,
  }) : assert(
         (page != null && startPage == null && endPage == null) ||
             (page == null && (startPage != null || endPage != null)),
         'Pass either page, or startPage/endPage',
       );

  final int? page;
  final int? startPage;
  final int? endPage;
  final List<int> highlightedAyahs;
  final Map<int, List<int>> highlightedAyahNumbersBySurah;
  final List<String> highlightedRangesText;
  final bool enableMultiSelect;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return QuranLibraryGate(
      child: QuranPagesScreen(
        parentContext: context,
        page: page?.clamp(1, 604),
        startPage: startPage?.clamp(1, 604),
        endPage: endPage?.clamp(1, 604),
        highlightedAyahs: highlightedAyahs,
        highlightedAyahNumbersBySurah: highlightedAyahNumbersBySurah,
        highlightedRangesText: highlightedRangesText,
        enableMultiSelect: enableMultiSelect,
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
