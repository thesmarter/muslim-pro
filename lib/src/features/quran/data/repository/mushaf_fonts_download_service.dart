import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:muslim/src/core/extensions/localization_extension.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/core/functions/show_toast.dart';
import 'package:muslim/src/core/utils/pack_download_status.dart';
import 'package:muslim/src/core/utils/resumable_downloader.dart';
import 'package:muslim/src/features/settings/data/repository/app_settings_repo.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Downloads the Mushaf QCF4 page fonts (~65 MB, 604 pages) into the
/// `quran_library` font cache so the app bundle stays small.
///
/// `quran_library` is consumed with only its pubspec asset entry
/// removed on the shipping branch (fonts stay out of the bundle).
/// The library now loads page fonts from bundled assets by default,
/// so `QuranLibraryService` registers this seeded directory via
/// `QuranFontsService.externalFontCachePath`: the library then reads
/// decompressed fonts from `<documents>/quran_fonts_cache/page{N}.ttf`
/// first and never deletes the host-owned directory. This service
/// seeds that contract:
///
/// - directory `quran_fonts_cache` under the documents folder;
/// - `cache_version.txt` containing [_expectedCacheVersion] (kept as
///   seeding bookkeeping; the current library ignores the marker);
/// - decompressed `page{N}.ttf` files, written atomically (tmp +
///   rename) so the library never reads a partially written font.
///
/// Known limitation of the unmodified-library approach: if the user
/// turns to a page whose font is not seeded yet, the library fails
/// that page load for the rest of the session (it caches the failed
/// future). Seeding the pages around the opening page plus the
/// background full download keeps that window minimal.
class MushafFontsDownloadService {
  MushafFontsDownloadService({this.settingsRepo, this.finishedNotifier});

  final AppSettingsRepo? settingsRepo;

  /// Optional OS-notification hook for background completions.
  final PackFinishedNotifier? finishedNotifier;

  /// Live download/extract state (persisted to disk, see
  /// [loadPersistedStatus]) driving the Downloads screen UI.
  final ValueNotifier<PackDownloadStatus> statusNotifier = ValueNotifier<PackDownloadStatus>(
    const PackDownloadStatus.idle(),
  );

  static const String _statusFileName = 'fonts_download_status.json';

  /// At most this many missing pages are seeded per-page instead of
  /// re-downloading the whole ZIP (e.g. one failed entry at 603/604).
  static const int _perPageShortcutThreshold = 24;

  int _lastPersistMs = 0;

  /// Total Mushaf pages.
  static const int totalPages = 604;

  /// Library font-cache directory name (contract with quran_library).
  static const String cacheDirName = 'quran_fonts_cache';

  /// Library font-cache version file contents (contract — see class doc).
  static const String _expectedCacheVersion = '2';

  /// Full-pack ZIP mirrors (flat `QCF4###_COLOR-Regular.ttf.gz` entries).
  /// Produced by `tools/package_downloadable_assets.sh`.
  static const List<String> zipUrls = [
    'https://github.com/thesmarter/quran_library/releases/download/qcf4_fonts/qcf4_fonts.zip',
  ];

  /// Per-page raw file template (`{padded}` = page zero-padded to 3).
  static const String pageFontUrlTemplate =
      'https://raw.githubusercontent.com/alheekmahlib/quran_library/main/assets/fonts/quran_fonts_qfc4/QCF4{padded}_COLOR-Regular.ttf.gz';

  static const Duration _pageTimeout = Duration(seconds: 20);

  Future<void>? _downloadAllFuture;

  Future<Directory> _cacheDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, cacheDirName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Ensures the cache-version marker matches [_expectedCacheVersion];
  /// on mismatch the directory contents are cleared first so stale
  /// seeded files from another format never survive into a new seeding.
  /// (Bookkeeping only — the library ignores the marker.)
  Future<void> _ensureVersionFile(Directory dir) async {
    final versionFile = File(p.join(dir.path, 'cache_version.txt'));
    String? stored;
    try {
      if (await versionFile.exists()) {
        stored = (await versionFile.readAsString()).trim();
      }
    } catch (_) {
      stored = null;
    }
    if (stored == _expectedCacheVersion) return;

    await for (final entity in dir.list(followLinks: false)) {
      try {
        await entity.delete(recursive: true);
      } catch (_) {}
    }
    await versionFile.writeAsString(_expectedCacheVersion, flush: true);
  }

  File _pageFile(Directory dir, int page) => File(p.join(dir.path, 'page$page.ttf'));

  bool _hasPage(Directory dir, int page) {
    final file = _pageFile(dir, page);
    return file.existsSync() && file.lengthSync() > 0;
  }

  /// Reads the persisted download status (survives app restarts so an
  /// interrupted download can resume) and seeds [statusNotifier].
  Future<PackDownloadStatus> loadPersistedStatus() async {
    // Web: quran_library loads page fonts itself (no on-disk cache to
    // seed), so the pack always reads as complete.
    if (kIsWeb) {
      statusNotifier.value = const PackDownloadStatus.done();
      return statusNotifier.value;
    }
    try {
      final file = await _statusFile();
      if (await file.exists()) {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is Map<String, dynamic>) {
          final loaded = PackDownloadStatus.fromJson(decoded);
          statusNotifier.value = loaded;
          return loaded;
        }
      }
    } catch (e) {
      hisnPrint('MushafFonts: failed to read persisted status: $e');
    }
    return statusNotifier.value;
  }

  Future<File> _statusFile() async {
    final docs = await getApplicationDocumentsDirectory();
    return File(p.join(docs.path, _statusFileName));
  }

  /// Updates [statusNotifier] and persists (throttled to ~1 write/sec
  /// unless [forcePersist]) so progress survives a kill mid-download.
  Future<void> _emitStatus(PackDownloadStatus status, {bool forcePersist = false}) async {
    statusNotifier.value = status;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!forcePersist && now - _lastPersistMs < 1000) return;
    _lastPersistMs = now;
    try {
      await (await _statusFile()).writeAsString(jsonEncode(status.toJson()), flush: true);
    } catch (_) {}
  }

  /// Pages (1..604) whose font file is not in the cache yet.
  Future<List<int>> _missingPages(Directory dir) async {
    final pageRe = RegExp(r'^page(\d+)\.ttf$');
    final present = <int>{};
    await for (final entity in dir.list(followLinks: false)) {
      final match = pageRe.firstMatch(p.basename(entity.path));
      final page = match != null ? int.tryParse(match.group(1) ?? '') : null;
      if (page != null && page >= 1 && page <= totalPages) present.add(page);
    }
    return [
      for (int i = 1; i <= totalPages; i++)
        if (!present.contains(i)) i,
    ];
  }

  /// Toast + (optional) OS notification for a finished background
  /// download. Manual downloads from the UI toast themselves.
  Future<void> _notifyFinished({required bool success}) async {
    final title = success ? SX.current.downloadCompleteTitle : SX.current.downloadFailedTitle;
    final body = success ? SX.current.mushafFontsReady : SX.current.downloadFailedText;
    try {
      await showToast(
        msg: body,
        type: success ? ToastType.success : ToastType.error,
      );
    } catch (_) {}
    try {
      await finishedNotifier?.call(title: title, body: body, success: success);
    } catch (_) {}
  }

  /// Whether [page]'s font is already seeded in the library cache.
  Future<bool> pageFontExists(int page) async {
    if (kIsWeb) return true;
    final dir = await _cacheDir();
    return _hasPage(dir, page.clamp(1, totalPages));
  }

  /// Whether [centerPage] ± [radius] are all seeded already (local file
  /// existence checks only — no network). The Quran gate uses this to
  /// skip its blocking seed wait on the common warm-cache path instead
  /// of flashing the loading screen on every reader entry.
  Future<bool> isWindowSeeded(int centerPage, {int radius = 10}) async {
    if (kIsWeb) return true;
    final dir = await _cacheDir();
    final start = (centerPage - radius).clamp(1, totalPages);
    final end = (centerPage + radius).clamp(1, totalPages);
    for (int p = start; p <= end; p++) {
      if (!_hasPage(dir, p)) return false;
    }
    return true;
  }

  /// Number of page fonts currently seeded in the library cache.
  Future<int> seededCount() async {
    if (kIsWeb) return totalPages;
    final dir = await _cacheDir();
    final pageRe = RegExp(r'^page(\d+)\.ttf$');
    var count = 0;
    await for (final entity in dir.list(followLinks: false)) {
      final name = p.basename(entity.path);
      final match = pageRe.firstMatch(name);
      final page = match != null ? int.tryParse(match.group(1) ?? '') : null;
      if (page != null && page >= 1 && page <= totalPages) count++;
    }
    return count;
  }

  /// Whether every page font is seeded.
  Future<bool> isFullySeeded() async => await seededCount() >= totalPages;

  /// Seeds the fonts for [pages] (1..604), downloading missing ones.
  /// Best-effort per page: failures are logged and skipped.
  /// [onProgress] receives 0.0..1.0 across the requested pages.
  Future<void> seedPages(
    Iterable<int> pages, {
    void Function(double progress)? onProgress,
  }) async {
    if (kIsWeb) {
      onProgress?.call(1);
      return;
    }
    final dir = await _cacheDir();
    await _ensureVersionFile(dir);

    final targets =
        pages
            .map((page) => page.clamp(1, totalPages))
            .toSet()
            .where((page) => !_hasPage(dir, page))
            .toList()
          ..sort();
    if (targets.isEmpty) {
      onProgress?.call(1.0);
      return;
    }

    var done = 0;
    for (final page in targets) {
      try {
        await _downloadAndSeedPage(dir, page);
      } catch (e) {
        hisnPrint('MushafFonts: failed to seed page $page: $e');
      }
      done++;
      onProgress?.call(done / targets.length);
    }
  }

  /// Seeds [centerPage] ± [radius] (the reading window).
  Future<void> seedAround(
    int centerPage, {
    int radius = 10,
    void Function(double progress)? onProgress,
  }) {
    final start = (centerPage - radius).clamp(1, totalPages);
    final end = (centerPage + radius).clamp(1, totalPages);
    return seedPages(
      [for (int p = start; p <= end; p++) p],
      onProgress: onProgress,
    );
  }

  /// Downloads the full font pack and seeds every missing page.
  /// Joinable: concurrent calls share one download.
  ///
  /// Flow: if only a few pages are missing they are seeded per-page;
  /// otherwise the ZIP pack is downloaded with resume
  /// ([ResumableDownloader]) and extracted, then any still-missing
  /// pages are topped up per-page. [onProgress] receives 0.0..1.0
  /// (download 0–0.8, extract 0.8–1.0). State is persisted via
  /// [statusNotifier] so an interrupted run resumes next launch.
  /// When [notifyOnComplete] is set (background runs), completion or
  /// failure is announced with a toast + system notification.
  Future<void> downloadAll({
    void Function(double progress)? onProgress,
    bool notifyOnComplete = false,
  }) {
    if (kIsWeb) {
      onProgress?.call(1);
      statusNotifier.value = const PackDownloadStatus.done();
      return Future<void>.value();
    }
    return _downloadAllFuture ??= _doDownloadAll(
      onProgress,
      notifyOnComplete,
    ).whenComplete(() => _downloadAllFuture = null);
  }

  Future<void> _doDownloadAll(
    void Function(double progress)? onProgress,
    bool notifyOnComplete,
  ) async {
    final dir = await _cacheDir();
    await _ensureVersionFile(dir);
    try {
      final zipFile = File(
        p.join((await getApplicationDocumentsDirectory()).path, 'qcf4_fonts.zip'),
      );
      final partialBytes = await zipFile.exists() ? await zipFile.length() : 0;
      await _emitStatus(
        PackDownloadStatus(
          phase: PackDownloadPhase.downloading,
          receivedBytes: partialBytes,
        ),
        forcePersist: true,
      );

      final missing = await _missingPages(dir);
      if (missing.isEmpty) {
        await _emitStatus(const PackDownloadStatus.done(), forcePersist: true);
        onProgress?.call(1.0);
        return;
      }

      if (missing.length <= _perPageShortcutThreshold && missing.length < totalPages) {
        // Almost complete (e.g. 603/604): top up per-page instead of
        // re-downloading the whole pack.
        final seededBefore = totalPages - missing.length;
        await seedPages(
          missing,
          onProgress: (p) {
            final fraction = (seededBefore + p * missing.length) / totalPages;
            onProgress?.call(fraction);
            _emitStatus(
              PackDownloadStatus(
                phase: PackDownloadPhase.downloading,
                fraction: fraction,
              ),
            );
          },
        );
      } else {
        var zipOk = false;
        try {
          zipOk = await _downloadZip(dir, onProgress: onProgress);
        } catch (e) {
          hisnPrint('MushafFonts: bulk ZIP failed, falling back to per-page: $e');
        }
        if (!zipOk) {
          await seedPages(
            await _missingPages(dir),
            onProgress: onProgress,
          );
        }
      }

      // Top up anything the ZIP extract missed (failed entries).
      final rest = await _missingPages(dir);
      if (rest.isNotEmpty) {
        await seedPages(rest, onProgress: onProgress);
      }

      if (!await isFullySeeded()) {
        throw StateError('Mushaf fonts incomplete after download');
      }
      await _emitStatus(const PackDownloadStatus.done(), forcePersist: true);
      onProgress?.call(1.0);
      if (notifyOnComplete) await _notifyFinished(success: true);
    } catch (e) {
      await _emitStatus(
        PackDownloadStatus(
          phase: PackDownloadPhase.failed,
          receivedBytes: statusNotifier.value.receivedBytes,
          totalBytes: statusNotifier.value.totalBytes,
          error: e.toString(),
        ),
        forcePersist: true,
      );
      if (notifyOnComplete) await _notifyFinished(success: false);
      rethrow;
    }
  }

  /// Downloads (resuming) the ZIP pack and seeds fonts from its
  /// entries, emitting downloading/extracting statuses.
  /// Returns false only when no mirror produced a usable archive.
  /// The partial ZIP is kept on failure so the next attempt resumes.
  Future<bool> _downloadZip(
    Directory dir, {
    void Function(double progress)? onProgress,
  }) async {
    final docs = await getApplicationDocumentsDirectory();
    final zipFile = File(p.join(docs.path, 'qcf4_fonts.zip'));

    for (final url in zipUrls) {
      try {
        await ResumableDownloader.download(
          url: url,
          target: zipFile,
          onProgress: (received, total) {
            _emitStatus(
              PackDownloadStatus(
                phase: PackDownloadPhase.downloading,
                receivedBytes: received,
                totalBytes: total,
              ),
            );
            onProgress?.call(total > 0 ? received / total * 0.8 : 0);
          },
        );

        final bytes = await zipFile.readAsBytes();
        if (bytes.length < 1024 * 1024) {
          hisnPrint('MushafFonts: ZIP too small (${bytes.length} bytes)');
          continue;
        }

        final archive = ZipDecoder().decodeBytes(bytes);
        final entryRe = RegExp(r'^QCF4(\d+)_COLOR-Regular\.ttf\.gz$');
        final entries = archive.files.where((f) => f.isFile).toList();
        await _emitStatus(
          PackDownloadStatus(
            phase: PackDownloadPhase.extracting,
            receivedBytes: bytes.length,
            totalBytes: bytes.length,
            totalEntries: entries.length,
          ),
          forcePersist: true,
        );
        var seeded = 0;
        for (var i = 0; i < entries.length; i++) {
          final entry = entries[i];
          final name = p.basename(entry.name);
          final match = entryRe.firstMatch(name);
          final page = match != null ? int.tryParse(match.group(1) ?? '') : null;
          if (page != null && page >= 1 && page <= totalPages) {
            try {
              final ttf = const GZipDecoder().decodeBytes(
                entry.content as List<int>,
              );
              await _writePageAtomically(dir, page, Uint8List.fromList(ttf));
              seeded++;
            } catch (e) {
              hisnPrint('MushafFonts: ZIP entry $name failed: $e');
            }
          }
          await _emitStatus(
            PackDownloadStatus(
              phase: PackDownloadPhase.extracting,
              receivedBytes: bytes.length,
              totalBytes: bytes.length,
              extractedEntries: i + 1,
              totalEntries: entries.length,
            ),
          );
          onProgress?.call(
            entries.isEmpty ? 1.0 : 0.8 + 0.2 * ((i + 1) / entries.length),
          );
        }
        await _safeDelete(zipFile);
        hisnPrint('MushafFonts: ZIP seeded $seeded/${entries.length} pages');
        return seeded > 0;
      } catch (e) {
        hisnPrint('MushafFonts: ZIP download failed ($url): $e');
      }
    }
    return false;
  }

  /// Downloads one page's `.ttf.gz`, decompresses and seeds it.
  Future<void> _downloadAndSeedPage(Directory dir, int page) async {
    final padded = page.toString().padLeft(3, '0');
    final url = pageFontUrlTemplate.replaceAll('{padded}', padded);
    final response = await http
        .get(
          Uri.parse(url),
          headers: const {
            'User-Agent': 'Flutter/MuslimApp',
            'Accept-Encoding': 'identity',
          },
        )
        .timeout(_pageTimeout);
    if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
      throw StateError('page $page -> HTTP ${response.statusCode}');
    }
    final ttf = const GZipDecoder().decodeBytes(response.bodyBytes);
    await _writePageAtomically(dir, page, Uint8List.fromList(ttf));
  }

  /// Writes via a `.tmp` sibling + rename so the library (which checks
  /// existence then reads) never sees a partially written font.
  Future<void> _writePageAtomically(
    Directory dir,
    int page,
    Uint8List bytes,
  ) async {
    final tmp = File(p.join(dir.path, 'page$page.ttf.tmp'));
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(_pageFile(dir, page).path);
  }

  /// Deletes all seeded page fonts (the version marker stays so the
  /// library keeps the directory). Fonts already registered in memory
  /// by the library remain usable until the app restarts.
  Future<void> deleteAll() async {
    if (kIsWeb) return;
    final dir = await _cacheDir();
    final pageRe = RegExp(r'^page\d+\.ttf$');
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is File && pageRe.hasMatch(p.basename(entity.path))) {
        await _safeDelete(entity);
      }
    }
    try {
      final docs = await getApplicationDocumentsDirectory();
      await _safeDelete(File(p.join(docs.path, 'qcf4_fonts.zip')));
      await _safeDelete(await _statusFile());
    } catch (_) {}
    await _emitStatus(const PackDownloadStatus.idle(), forcePersist: true);
  }

  /// Starts the background full download when the user previously
  /// consented to it ("download in background" dialog choice or a
  /// manual download from the Downloads screen).
  Future<void> maybeStartAutoDownload() async {
    if (kIsWeb) return;
    final persisted = await loadPersistedStatus();
    final interrupted =
        persisted.phase == PackDownloadPhase.downloading ||
        persisted.phase == PackDownloadPhase.extracting;
    if (!interrupted && !(settingsRepo?.mushafFontsAutoDownload ?? false)) {
      return;
    }
    if (await isFullySeeded()) {
      await _emitStatus(const PackDownloadStatus.done(), forcePersist: true);
      return;
    }
    hisnPrint(
      interrupted
          ? 'MushafFonts: resuming interrupted background download'
          : 'MushafFonts: starting consented background download',
    );
    try {
      await downloadAll(notifyOnComplete: true);
    } catch (e) {
      hisnPrint('MushafFonts: background download failed: $e');
    }
  }

  Future<void> _safeDelete(FileSystemEntity entity) async {
    try {
      await entity.delete();
    } catch (_) {}
  }
}
