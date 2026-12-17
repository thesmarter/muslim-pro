import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/extensions/extension_platform.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/core/utils/app_audio_coordinator.dart';
import 'package:muslim/src/features/quran/data/models/quran_target.dart';
import 'package:muslim/src/features/quran/data/repository/mushaf_fonts_download_service.dart';
import 'package:muslim/src/features/quran/data/repository/quran_library_service.dart';
import 'package:muslim/src/features/quran/presentation/theme/quran_library_styles.dart';
import 'package:muslim/src/features/quran/presentation/widgets/mushaf_fonts_download_dialog.dart';
import 'package:muslim/src/features/quran/presentation/widgets/quran_library_gate.dart';
import 'package:muslim/src/features/settings/data/repository/app_settings_repo.dart';
import 'package:quran_library/quran_library.dart';

/// Full Mushaf reader (tab or pushed route).
///
/// Navigation is expressed as a typed [QuranTarget] (`page`/`surah`/`juz`/
/// `hizb`/`ayah`/`bookmark`); the legacy `startPage` still works and is
/// treated as a page target. The library is awaited through
/// [QuranLibraryGate] before the Mushaf is built, and the target is applied
/// once initialization completes.
class QuranReadScreen extends StatefulWidget {
  final QuranTarget? target;

  /// Legacy page shortcut (1..604) — prefer [target].
  final int? startPage;

  /// Display mode used when this instance opens (not persisted by the
  /// library; the user's in-screen switching still works afterwards).
  final QuranDisplayMode? initialDisplayMode;

  const QuranReadScreen({
    super.key,
    this.target,
    this.startPage,
    this.initialDisplayMode,
  });

  /// Convenience for the common page deep-links.
  QuranReadScreen.atPage(int page, {super.key})
    : target = QuranTarget.page(page),
      startPage = null,
      initialDisplayMode = null;

  QuranReadScreen.atSurah(int surahNumber, {super.key})
    : target = QuranTarget.surah(surahNumber),
      startPage = null,
      initialDisplayMode = null;

  @override
  State<QuranReadScreen> createState() => _QuranReadScreenState();
}

class _QuranReadScreenState extends State<QuranReadScreen> {
  bool _targetApplied = false;

  QuranTarget? get _effectiveTarget =>
      widget.target ?? (widget.startPage != null ? QuranTarget.page(widget.startPage!) : null);

  @override
  void initState() {
    super.initState();
    // Media buttons control recitation only while this screen is open.
    try {
      sl<AppAudioCoordinator>().setQuranScreenVisible(true);
    } catch (_) {}
    _allowLandscapeIfEnabled();
  }

  void _allowLandscapeIfEnabled() {
    // The app locks portrait globally at startup; dual-page / side-tafsir
    // modes need landscape. Unlock only while this screen is visible and
    // only on phones (desktop/tablet layouts are already unrestricted).
    try {
      if (!PlatformExtension.isPhone) return;
      if (!sl<AppSettingsRepo>().quranAllowLandscape) return;
      SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } catch (_) {}
  }

  void _restorePortraitLock() {
    try {
      if (!PlatformExtension.isPhone) return;
      SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } catch (_) {}
  }

  @override
  void dispose() {
    try {
      sl<AppAudioCoordinator>().setQuranScreenVisible(false);
      // Word-by-word playback must not leak past the reading screen;
      // ayah/surah recitation intentionally keeps playing in background.
      sl<AppAudioCoordinator>().stopWordAudio();
    } catch (_) {}
    _restorePortraitLock();
    super.dispose();
  }

  void _applyTargetOnce() {
    if (_targetApplied) return;
    _targetApplied = true;
    unawaited(_applyTarget(_effectiveTarget));
  }

  /// Seeds the target page's font (when known) before jumping, so the
  /// library finds it in its cache, then offers the full-fonts
  /// background download prompt (once per install).
  Future<void> _applyTarget(QuranTarget? target) async {
    try {
      final page = _targetPage(target);
      if (page != null) {
        await sl<MushafFontsDownloadService>()
            .seedAround(page)
            .timeout(const Duration(seconds: 25), onTimeout: () {});
      }
    } catch (e) {
      hisnPrint('QuranReadScreen: target page-font seeding failed: $e');
    }

    if (target != null) {
      try {
        sl<QuranLibraryService>().jumpTo(target);
      } catch (e) {
        hisnPrint('QuranReadScreen: failed to apply target $target: $e');
      }
    }

    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) promptMushafFontsDownloadIfNeeded(context);
      });
    }
  }

  /// The Mushaf page a [QuranTarget] lands on, when statically known.
  int? _targetPage(QuranTarget? target) => switch (target) {
        QuranPageTarget(:final clampedPage) => clampedPage,
        QuranAyahTarget(:final clampedPage) => clampedPage,
        QuranBookmarkTarget(:final bookmark) => bookmark.page.clamp(1, 604),
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tasmeeEnabled = sl<AppSettingsRepo>().quranTasmeeEnabled;

    final screen = QuranLibraryScreen(
      parentContext: context,
      isDark: isDark,
      appLanguageCode: Localizations.localeOf(context).languageCode,
      initialDisplayMode: widget.initialDisplayMode,
      backgroundColor: Theme.of(context).colorScheme.surface,
      ayahSelectedBackgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
      ayahIconColor: Theme.of(context).colorScheme.primary,
      appIconPathForPlayAudioInBackground: 'assets/images/app_icon.png',
      topBarStyle: QuranLibraryStyles.topBar(
        context,
        isDark: isDark,
        showTasmeeButton: tasmeeEnabled,
      ),
      indexTabStyle: QuranLibraryStyles.indexTab(context, isDark: isDark),
      searchTabStyle: QuranLibraryStyles.searchTab(context, isDark: isDark),
      bookmarksTabStyle: QuranLibraryStyles.bookmarksTab(context, isDark: isDark),
      surahInfoStyle: QuranLibraryStyles.surahInfo(context, isDark: isDark),
      ayahStyle: QuranLibraryStyles.ayahAudio(context, isDark: isDark),
      surahStyle: QuranLibraryStyles.surahAudio(context, isDark: isDark),
      ayahDownloadManagerStyle: QuranLibraryStyles.ayahDownloadManager(context, isDark: isDark),
      ayahMenuStyle: QuranLibraryStyles.ayahMenu(context, isDark: isDark),
      tafsirStyle: QuranLibraryStyles.tafsir(context, isDark: isDark),
      tajweedMenuStyle: QuranLibraryStyles.tajweedMenu(context, isDark: isDark),
      wordInfoBottomSheetStyle: QuranLibraryStyles.wordInfo(context, isDark: isDark),
      autoScrollStyle: QuranLibraryStyles.autoScroll(context, isDark: isDark),
      displayModeBarStyle: QuranLibraryStyles.displayModeBar(context, isDark: isDark),
      quranTafsirSideStyle: QuranLibraryStyles.quranTafsirSide(context, isDark: isDark),
      ayahTafsirInlineStyle: QuranLibraryStyles.ayahTafsirInline(context, isDark: isDark),
      topBottomQuranStyle: QuranLibraryStyles.topBottom(context, isDark: isDark),
      bannerStyle: QuranLibraryStyles.banner(isDark: isDark),
      basmalaStyle: QuranLibraryStyles.basmala(context, isDark: isDark),
      snackBarStyle: QuranLibraryStyles.snackBar(context, isDark: isDark),
      downloadFontsDialogStyle: QuranLibraryStyles.downloadFontsDialog(context, isDark: isDark),
    );

    return QuranLibraryGate(
      onReady: _applyTargetOnce,
      child: Theme(
        data: ThemeData(
          brightness: Theme.of(context).brightness,
          colorScheme: Theme.of(context).colorScheme,
          useMaterial3: false,
        ),
        child: tasmeeEnabled
            ? TasmeeTheme(
                style: QuranLibraryStyles.tasmee(context, isDark: isDark),
                child: screen,
              )
            : screen,
      ),
    );
  }
}
