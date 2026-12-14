import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:quran_library/quran_library.dart';

/// Builds every `quran_library` `*Style` from the app theme + localizations.
///
/// Single place where library style classes are customized: each method
/// starts from `Style.defaults(isDark:, context:)` (derived from the app
/// `ThemeData`) and applies only text overrides from [S], so colours,
/// radii and typography always follow the app theme (light/dark) while
/// every user-visible string is localized in ar/en/fr/tr.
abstract final class QuranLibraryStyles {
  static QuranTopBarStyle topBar(
    BuildContext context, {
    required bool isDark,
    required bool showTasmeeButton,
  }) {
    final s = S.of(context);
    return QuranTopBarStyle.defaults(isDark: isDark, context: context).copyWith(
      showBackButton: true,
      showAudioButton: true,
      showFontsButton: true,
      showTasmeeButton: showTasmeeButton,
      tabBookmarksLabel: s.favoritesContent,
      tabSearchLabel: s.search,
      tabIndexLabel: s.index,
      tabSurahsLabel: s.surahs,
      tabJozzLabel: s.juzz,
      quranTabText: s.sourceQuran,
      tenRecitationsTabText: s.wordInfoRecitations,
      fontsDialogTitle: s.fontsDialogTitle,
      fontsDialogNotes: s.fontsDialogNotes,
      fontsDialogDownloadingText: s.fontsDownloading,
    );
  }

  static IndexTabStyle indexTab(BuildContext context, {required bool isDark}) {
    final s = S.of(context);
    return IndexTabStyle.defaults(isDark: isDark, context: context).copyWith(
      tabSurahsLabel: s.surahs,
      tabJozzLabel: s.juzz,
    );
  }

  static SearchTabStyle searchTab(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return SearchTabStyle.defaults(isDark: isDark, context: context).copyWith(
      searchHintText: s.search,
    );
  }

  static BookmarksTabStyle bookmarksTab(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return BookmarksTabStyle.defaults(isDark: isDark, context: context).copyWith(
      emptyStateText: s.noBookmarksYet,
      greenGroupText: s.greenBookmark,
      yellowGroupText: s.yellowBookmark,
      redGroupText: s.redBookmark,
    );
  }

  static SurahInfoStyle surahInfo(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return SurahInfoStyle.defaults(isDark: isDark, context: context).copyWith(
      ayahCount: s.ayaCount,
      firstTabText: s.surahNames,
      secondTabText: s.aboutSurah,
    );
  }

  static AyahAudioStyle ayahAudio(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return AyahAudioStyle.defaults(isDark: isDark, context: context).copyWith(
      readersTabText: s.readers,
      dialogHeaderTitle: s.changeReciter,
      downloadedSurahsTabText: s.downloadedSurahs,
      noInternetConnectionText: s.noInternetConnection,
    );
  }

  static SurahAudioStyle surahAudio(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return SurahAudioStyle.defaults(isDark: isDark, context: context).copyWith(
      dialogHeaderTitle: s.changeReciter,
      ayahSingularText: s.ayahSingular,
      ayahPluralText: s.ayahPlural,
      lastListenText: s.lastListen,
      noInternetConnectionText: s.noInternetConnection,
    );
  }

  static AyahDownloadManagerStyle ayahDownloadManager(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return AyahDownloadManagerStyle.defaults(isDark: isDark, context: context).copyWith(
      titleText: s.ayahDownloadManagerTitle,
      redownloadText: s.redownload,
    );
  }

  static TafsirStyle tafsir(BuildContext context, {required bool isDark}) {
    final s = S.of(context);
    return TafsirStyle.defaults(isDark: isDark, context: context).copyWith(
      tafsirName: s.tafsir,
      translateName: s.translate,
      tafsirIsEmptyNote: s.tafsirIsEmptyNote,
      footnotesName: s.footnotes,
      dialogHeaderTitle: s.tafsirChangeTitle,
      tajweedSurahNumberErrorText: s.tajweedLoadErrorText,
      tajweedUnavailableText: s.tajweedUnavailableText,
      tajweedDownloadText: s.tajweedDownloadText,
      tajweedDownloadingText: s.downloading,
      tajweedLoadErrorText: s.tajweedLoadErrorText,
      tajweedNoDataText: s.tajweedNoDataText,
    );
  }

  static TajweedMenuStyle tajweedMenu(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return TajweedMenuStyle.defaults(
      isDark: isDark,
      context: context,
    ).copyWith(headerTitle: s.tajweedRules);
  }

  static WordInfoBottomSheetStyle wordInfo(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return WordInfoBottomSheetStyle.defaults(isDark: isDark, context: context).copyWith(
      titleText: s.wordInfoTitle,
      tabRecitationsText: s.wordInfoRecitations,
      tabTasreefText: s.wordInfoTasreef,
      tabEerabText: s.wordInfoEerab,
      tabMeaningText: s.wordInfoMeaning,
      // Keep the library's `{kind}` placeholder for its own substitution.
      unavailableDataTemplate: s.wordInfoUnavailable('{kind}'),
      downloadText: s.download,
      downloadingText: s.downloading,
      loadErrorText: s.wordInfoLoadError,
      noDataText: s.wordInfoNoData,
      playWordTooltip: s.playWord,
      playAyahWordsTooltip: s.playAyahWords,
    );
  }

  static AutoScrollStyle autoScroll(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return AutoScrollStyle.defaults(isDark: isDark, context: context).copyWith(
      settingsTitleText: s.autoScrollTitle,
      stopConditionLabelText: s.autoScrollStopAt,
      pageCountLabelText: s.autoScrollPageCount,
      speedLabelText: s.autoScrollSpeed,
      slowLabelText: s.autoScrollSlow,
      fastLabelText: s.autoScrollFast,
      notesLabelText: s.autoScrollNotesText,
      stopConditionLabels: {
        AutoScrollStopCondition.nextHizb: s.autoScrollNextHizb,
        AutoScrollStopCondition.nextJuz: s.autoScrollNextJuz,
        AutoScrollStopCondition.pageCount: s.autoScrollPageCountCond,
        AutoScrollStopCondition.manual: s.autoScrollManual,
      },
    );
  }

  static DisplayModeBarStyle displayModeBar(
    BuildContext context, {
    required bool isDark,
  }) => DisplayModeBarStyle.defaults(isDark: isDark, context: context);

  static QuranTafsirSideStyle quranTafsirSide(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return QuranTafsirSideStyle.defaults(isDark: isDark, context: context).copyWith(
      readMoreText: s.displayModeReadMore,
      readLessText: s.displayModeReadLess,
    );
  }

  static AyahTafsirInlineStyle ayahTafsirInline(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return AyahTafsirInlineStyle.defaults(isDark: isDark, context: context).copyWith(
      readMoreText: s.displayModeReadMore,
      readLessText: s.displayModeReadLess,
    );
  }

  static BannerStyle banner({required bool isDark}) => BannerStyle.defaults(isDark: isDark);

  /// Basmala style must go through the library's own factory: passing a
  /// hand-built `BasmalaStyle` with a null `basmalaFontSize` bypasses the
  /// library's scaled defaults in `page_build` and falls back to a raw
  /// 50px font (plus 24px vertical padding) in `bsmallah_widget`, which
  /// blows up mid-page basmalas (e.g. Al-Kahf on p.293) and squeezes the
  /// remaining verses. `downloadFonts` gives 20.sp portrait / 60.sp
  /// landscape with 0 padding and a theme-aware colour.
  static BasmalaStyle basmala(BuildContext context, {required bool isDark}) =>
      BasmalaStyle.downloadFonts(isDark: isDark, context: context);

  static TopBottomQuranStyle topBottom(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return TopBottomQuranStyle.defaults(isDark: isDark, context: context).copyWith(
      hizbName: s.hizb,
      juzName: s.juz,
      sajdaName: s.sajda,
      surahName: s.surahs,
    );
  }

  static SnackBarStyle snackBar(BuildContext context, {required bool isDark}) =>
      SnackBarStyle.defaults(isDark: isDark, context: context);

  static DownloadFontsDialogStyle downloadFontsDialog(
    BuildContext context, {
    required bool isDark,
  }) {
    final s = S.of(context);
    return DownloadFontsDialogStyle.defaults(isDark, context).copyWith(
      headerTitle: s.fontsDialogTitle,
      notes: s.fontsDialogNotes,
      downloadingText: s.fontsDownloading,
      defaultFontText: s.fontsDefaultText,
      downloadedFontsText: s.fontsDownloadedText,
      tajweedOptionNames: s.fontsWithTajweed,
    );
  }

  static AyahMenuStyle ayahMenu(BuildContext context, {required bool isDark}) {
    final s = S.of(context);
    return AyahMenuStyle.defaults(isDark: isDark, context: context).copyWith(
      copySuccessMessage: s.ayahCopied,
      showPlayAllButton: true,
    );
  }

  /// Tasmee' styling: app theme colours + every label localized.
  ///
  /// [TasmeeStyle] has no `copyWith`, so it is built directly; the hidden
  /// word colour matches the Mushaf page background (`scheme.surface`,
  /// which the screen passes as `backgroundColor`).
  static TasmeeStyle tasmee(BuildContext context, {required bool isDark}) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    return TasmeeStyle(
      backgroundColor: scheme.surface,
      hiddenWordColor: scheme.surface,
      textColor: scheme.onSurface,
      accentColor: scheme.primary,
      correctColor: Colors.green.shade600,
      incorrectColor: scheme.error,
      tajweedErrorColor: Colors.purple,
      normalErrorColor: scheme.error,
      tashkeelErrorColor: Colors.orange,
      startRecordingLabel: s.tasmeeStartRecording,
      stopRecordingLabel: s.tasmeeStopRecording,
      processingLabel: s.tasmeeProcessing,
      recordingLabel: s.tasmeeRecording,
      settingsLabel: s.tasmeeSettings,
      retryLabel: s.tasmeeRetry,
      exitLabel: s.tasmeeExit,
      showWordsLabel: s.tasmeeShowWords,
      hideWordsLabel: s.tasmeeHideWords,
      resultsToggleLabel: s.tasmeeResultsToggle,
      resultsTitle: s.tasmeeResultsTitle,
      noErrorsLabel: s.tasmeeNoErrors,
      totalErrorsLabel: s.tasmeeTotalErrors,
      tajweedErrorsLabel: s.tasmeeTajweedErrors,
      normalErrorsLabel: s.tasmeeNormalErrors,
      tashkeelErrorsLabel: s.tasmeeTashkeelErrors,
      expectedLabel: s.tasmeeExpected,
      actualLabel: s.tasmeeActual,
      engineLocalLabel: s.tasmeeEngineLocal,
      engineServerLabel: s.tasmeeEngineServer,
      serverUrlLabel: s.tasmeeServerUrl,
      checkServerLabel: s.tasmeeCheckServer,
      modelDownloadTitle: s.tasmeeModelDownloadTitle,
      modelDownloadNote: s.tasmeeModelDownloadNote,
      disclaimer: s.tasmeeDisclaimerShort,
    );
  }
}
