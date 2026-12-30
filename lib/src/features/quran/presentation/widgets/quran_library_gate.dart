import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/features/quran/data/repository/mushaf_fonts_download_service.dart';
import 'package:muslim/src/features/quran/data/repository/quran_library_service.dart';

/// Gates a Quran-library subtree behind one-time initialization.
///
/// Awaits [QuranLibraryService.ensureInitialized] (the same future the
/// app-start background init uses), showing a localized loading state and,
/// on failure, an error state with a retry button. [initialization] can be
/// injected in tests; [onReady] runs once after a successful init (used by
/// the read screen to apply its navigation target).
class QuranLibraryGate extends StatefulWidget {
  const QuranLibraryGate({
    super.key,
    required this.child,
    this.initialization,
    this.onReady,
  });

  final Widget child;

  /// Overrides the initialization future (tests).
  final Future<void> Function()? initialization;

  /// Called once, after initialization succeeds.
  final VoidCallback? onReady;

  @override
  State<QuranLibraryGate> createState() => _QuranLibraryGateState();
}

class _QuranLibraryGateState extends State<QuranLibraryGate> {
  late Future<void> _future;
  bool _readyNotified = false;

  /// 0.0..1.0 progress of the page-font seeding shown in the loading
  /// state, so a slow network doesn't look like a hang.
  final ValueNotifier<double> _seedProgress = ValueNotifier<double>(0);

  @override
  void dispose() {
    _seedProgress.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    _seedProgress.value = 0;
    if (widget.initialization != null) {
      await widget.initialization!();
      return;
    }
    final service = sl<QuranLibraryService>();
    await service.ensureInitialized();

    // Seed the QCF4 fonts around the opening page BEFORE the subtree
    // builds its first page: the (unmodified) library reads page fonts
    // from its on-disk cache first and the bundled assets are gone.
    // Best-effort and time-boxed — a failure must not block the gate;
    // background seeding continues via the service's downloads.
    //
    // Fast path: once the whole ±10 window is already on disk (the
    // normal case after the first visit), waiting for seedAround here
    // only flashes the loading screen on every reader entry — the
    // checks below are plain file-existence tests. The blocking seed
    // is kept for cold/missing windows, where the first page build
    // must not race a missing font.
    try {
      final fonts = sl<MushafFontsDownloadService>();
      final page = service.currentPageNumber;
      if (!await fonts.isWindowSeeded(page)) {
        await fonts
            .seedAround(page, onProgress: (p) => _seedProgress.value = p)
            .timeout(const Duration(seconds: 25), onTimeout: () {});
      }

      // Warm the library's font cache with ONE call before the subtree
      // builds: concurrent first page builds can otherwise observe the
      // cache directory as uninitialized (null) and fail permanently
      // (assets are no longer bundled). Only when the font is on disk.
      if (await fonts.pageFontExists(page)) {
        await service.warmUpMushafFont(page);
      }
    } catch (e) {
      hisnPrint('QuranLibraryGate: page-font seeding failed: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _future = _run();
  }

  void _retry() {
    setState(() {
      _future = _run();
      _readyNotified = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Tolerate the brief window before localization delegates finish
    // loading (possible on cold start): fall back to empty labels rather
    // than throwing from `S.of` inside FutureBuilder branches.
    final l10n = Localizations.of<S>(context, S);
    return FutureBuilder<void>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(l10n?.loadingQuran ?? ''),
                const SizedBox(height: 12),
                SizedBox(
                  width: 220,
                  child: ValueListenableBuilder<double>(
                    valueListenable: _seedProgress,
                    builder: (_, value, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LinearProgressIndicator(
                          value: value == 0 ? null : value,
                        ),
                        if (value > 0) ...[
                          const SizedBox(height: 6),
                          Text('${(value * 100).round()}%'),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    l10n?.quranInitError ?? '',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _retry,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n?.retry ?? 'Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        if (!_readyNotified) {
          _readyNotified = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) widget.onReady?.call();
          });
        }
        return widget.child;
      },
    );
  }
}
