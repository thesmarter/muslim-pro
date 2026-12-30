import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/features/quran/data/models/quran_target.dart';
import 'package:muslim/src/features/quran/data/repository/mushaf_fonts_download_service.dart';
import 'package:muslim/src/features/settings/data/repository/app_settings_repo.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:quran_library/quran_library.dart';

/// Facade over the `quran_library` singleton.
///
/// Single entry point for everything the app needs from the package:
/// one-time initialisation (with word-by-word audio and the app's number
/// conventions), typed navigation, data/search passthroughs, downloadable
/// content state (tafsir, word-info, tajweed, Tasmee model) and bookmarks.
///
/// Keeping every `package:quran_library` call behind this class means a
/// future package upgrade only touches this file (plus the styles factory).
///
/// `ensureInitialized` is idempotent and joinable: the app-start background
/// init and the Quran-screen gate await the *same* future, and a failed
/// attempt clears the cache so the gate's retry button can try again.
/// Performs the actual package initialization. Injectable for tests.
typedef QuranLibraryInitializer = Future<void> Function({
  required bool hindiDigits,
});

class QuranLibraryService {
  QuranLibraryService({this.settingsRepo, this.initializer});

  final AppSettingsRepo? settingsRepo;
  final QuranLibraryInitializer? initializer;

  Future<void>? _initFuture;
  bool _initialized = false;

  /// Whether [ensureInitialized] has completed successfully.
  bool get isInitialized => _initialized;

  /// Initialises the library once (idempotent) and enables word audio.
  ///
  /// Safe to call concurrently from app start and from any Quran screen.
  Future<void> ensureInitialized() {
    if (_initialized) return Future.value();
    return _initFuture ??= _init().whenComplete(() {
      // Allow a later retry after a failure; keep the future on success
      // (it is already completed) so concurrent callers share one attempt.
      if (!_initialized) _initFuture = null;
    });
  }

  Future<void> _init() async {
    final hindiDigits = settingsRepo?.useHindiDigits ?? false;
    final init = initializer ?? _defaultInitializer;
    await init(hindiDigits: hindiDigits);
    _initialized = true;
    hisnPrint('QuranLibraryService: initialised');
  }

  static Future<void> _defaultInitializer({required bool hindiDigits}) async {
    await QuranLibrary.init(
      numberConverter: (text, {languageCode}) => convertNumbers(
        text,
        languageCode: languageCode,
        hindiDigits: hindiDigits,
      ),
    );
    // The updated library loads page fonts from bundled assets and no
    // longer reads the on-disk cache this app seeds — it even deletes
    // that folder as legacy. Point it at our seeded directory instead
    // (read-first there, never deleted by the library) so the
    // unbundled-fonts build keeps working. Web has no documents
    // directory and keeps loading from assets; a failure here leaves
    // the asset fallback in place.
    if (!kIsWeb) {
      try {
        final docs = await getApplicationDocumentsDirectory();
        QuranFontsService.externalFontCachePath = p.join(
          docs.path,
          MushafFontsDownloadService.cacheDirName,
        );
      } catch (e) {
        hisnPrint('QuranLibraryService: external font cache path failed: $e');
      }
    }
    // Word-by-word audio (public CDN, no auth) — must follow init().
    QuranLibrary.initWordAudio();
  }

  /// Converts Western digits in [text] to the digit set of [languageCode]
  /// (`ar`/`ur`/`bn`), honouring the app-wide Hindi-digits preference.
  ///
  /// Pure and unit-testable; used as the library's `numberConverter`.
  static String convertNumbers(
    String text, {
    String? languageCode,
    bool hindiDigits = false,
  }) {
    final String digits;
    if (hindiDigits || languageCode == 'ar') {
      digits = '٠١٢٣٤٥٦٧٨٩';
    } else if (languageCode == 'ur') {
      digits = '۰۱۲۳۴۵۶۷۸۹';
    } else if (languageCode == 'bn') {
      digits = '০১২৩৪৫৬৭৮৯';
    } else {
      return text;
    }
    return text.replaceAllMapped(
      RegExp('[0-9]'),
      (m) => digits[int.parse(m.group(0)!)],
    );
  }

  // ── Navigation ────────────────────────────────────────────────────────

  QuranLibrary get _library => QuranLibrary();

  /// Applies a typed [target] (page/surah/juz/hizb/ayah/bookmark).
  void jumpTo(QuranTarget target) => target.apply(_library);

  /// The page currently shown (1-based), or the last opened page.
  int get currentPageNumber => _library.currentPageNumber;

  // ── Data & search ─────────────────────────────────────────────────────

  /// Ayah-text (or page-number) search. Returns `[]` for blank queries.
  List<AyahModel> searchAyahs(String query) => _library.search(query);

  /// Surah search by name, number or page.
  List<SurahModel> searchSurahs(String query) => _library.surahSearch(query);

  /// Ayahs of a Mushaf page (1..604).
  List<AyahModel> pageAyahs(int pageNumber) =>
      _library.getPageAyahsByPageNumber(pageNumber: pageNumber);

  /// Static surah metadata (throws [RangeError] outside 1..114).
  SurahNamesModel surahInfo(int surahNumber) => _library.getSurahInfo(surahNumber: surahNumber);

  /// Shows the library's surah-info bottom sheet.
  void showSurahInfoBottomSheet(
    BuildContext context, {
    required int surahNumber,
    required bool isDark,
  }) => _library.getSurahInfoBottomSheet(
    context: context,
    surahNumber: surahNumber,
    isDark: isDark,
  );

  /// All juz' names (`الجزء 1` … `الجزء 30`).
  static List<String> get allJuzNames => QuranLibrary.allJoz;

  /// All hizb names (`الحزب 1` … `الحزب 60`).
  static List<String> get allHizbNames => QuranLibrary.allHizb;

  /// All surah names; Arabic unless [isArabic] is false.
  static List<String> allSurahNames({bool isArabic = true}) =>
      QuranLibrary.getAllSurahs(isArabic: isArabic);

  /// Clears the library's in-memory search/name caches.
  void clearCache([String? key]) => _library.clearCache(key);

  // ── Tafsir & translations ─────────────────────────────────────────────

  /// Every downloadable tafsir/translation source.
  List<TafsirNameModel> get tafsirSources => _library.tafsirAndTraslationsCollection;

  /// Index of the currently selected source.
  int get selectedTafsirIndex => _library.selectedTafsirIndex;

  bool isTafsirSourceDownloaded(int index) => _library.getTafsirDownloaded(index);

  /// Downloads source [index] (`GitHub` with `GitLab` fallback inside pkg).
  Future<void> downloadTafsirSource(int index) => _library.tafsirDownload(index);

  /// Selects source [index] as current (optionally refreshing [pageNumber]).
  void selectTafsirSource(int index, {int? pageNumber}) =>
      _library.changeTafsirSwitch(index, pageNumber: pageNumber);

  /// Deletes a downloaded source, freeing its storage.
  Future<bool> deleteTafsirSource(int index) =>
      TafsirCtrl.instance.deleteTafsirOrTranslation(itemIndex: index);

  // ── Word info (recitations / morphology / grammar / meanings) ─────────

  bool isWordInfoDownloaded(WordInfoKind kind) => _library.isWordInfoKindDownloaded(kind);

  Future<void> downloadWordInfo(WordInfoKind kind) => _library.downloadWordInfoKind(kind: kind);

  /// 0.0..1.0 progress of the word-info download in flight, if any.
  double get wordInfoDownloadProgress => _library.wordInfoDownloadProgress;
  bool get isDownloadingWordInfo => _library.isDownloadingWordInfo;

  // ── Tajweed ───────────────────────────────────────────────────────────

  /// Whether Mushaf tajweed colours are enabled (persisted by the library).
  bool get isTajweedEnabled => _library.isTajweedEnabled;

  void setTajweedEnabled(bool enabled) => _library.setTajweedEnabled(enabled);

  /// Whether ayah-level tajweed rulings data is on disk.
  bool get isTajweedAyahDownloaded => _library.isTajweedAyahDownloaded;

  Future<void> downloadTajweedAyah() => _library.downloadTajweedAyah();

  double get tajweedAyahDownloadProgress => _library.tajweedAyahDownloadProgress;

  // ── Mushaf page fonts (host-seeded cache) ─────────────────────────────

  /// Single-caller warm-up of the library's font cache for [page].
  ///
  /// The library initializes its font-cache directory lazily behind a
  /// flag that concurrent first callers can observe as "not ready"
  /// (they then fall back to the bundled assets). With the assets
  /// removed, those callers fail permanently for the session. Awaiting
  /// one warm-up call *after* the host seeded the font files (gate)
  /// completes the initialization first, so every later page build
  /// resolves the real cache directory.
  Future<void> warmUpMushafFont(int page) => QuranFontsService.ensurePagesLoaded(page, radius: 0);

  // ── Word audio ────────────────────────────────────────────────────────

  /// Stops word-by-word playback (ayah/surah recitation is unaffected).
  Future<void> stopWordAudio() => _library.stopWordAudio();

  // ── Tasmee (AI recitation checking) ───────────────────────────────────

  /// Whether the offline Tasmee model (73 MB) is downloaded and valid.
  Future<bool> isTasmeeModelReady() => TasmeeModelService().isModelReady();

  /// Downloads the offline Tasmee model with 0.0..1.0 progress callbacks.
  Future<void> downloadTasmeeModel({void Function(double)? onProgress}) =>
      TasmeeModelService().downloadModel(onProgress: onProgress);

  // ── Bookmarks (for backup/restore) ────────────────────────────────────

  /// All placed bookmarks (used ones first-class for backup export).
  List<BookmarkModel> get allBookmarks => _initialized ? _library.allBookmarks : const [];
}
