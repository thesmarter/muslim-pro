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

/// On-demand storage for azkar recitation audio.
///
/// The ~60 bundled `assets/sounds/azkar/*.mp3` files are no longer
/// shipped in the app. This service downloads them into
/// `<documents>/azkar_sounds/` — either the whole pack (ZIP) from the
/// Downloads screen / background consent, or a single file the first
/// time its zikr is played ([downloadSingle]). The player falls back
/// to the bundled asset when a download is unavailable (older builds
/// and tests still bundle the files).
class AzkarSoundsDownloadService {
  AzkarSoundsDownloadService({this.settingsRepo, this.finishedNotifier});

  final AppSettingsRepo? settingsRepo;

  /// Optional OS-notification hook for background completions.
  final PackFinishedNotifier? finishedNotifier;

  /// Live pack download/extract state (persisted across restarts).
  final ValueNotifier<PackDownloadStatus> statusNotifier = ValueNotifier<PackDownloadStatus>(
    const PackDownloadStatus.idle(),
  );

  static const String _statusFileName = 'azkar_sounds_status.json';

  int _lastPersistMs = 0;

  /// Directory (under documents) holding downloaded azkar audio.
  static const String dirName = 'azkar_sounds';

  /// Marker written after a successful pack extraction.
  static const String _packMarker = '.pack_complete';

  /// Full-pack ZIP mirrors (flat `audio_*.mp3` entries, re-encoded at
  /// 24 kbps mono by `tools/package_downloadable_assets.sh`).
  static const List<String> packZipUrls = [
    'https://github.com/thesmarter/quran_library/releases/download/azkar_sounds/azkar_sounds.zip',
  ];

  /// Per-file release-asset URL template (`{file}` = e.g. `audio_4_1.mp3`).
  static const String fileUrlTemplate =
      'https://github.com/thesmarter/quran_library/releases/download/azkar_sounds/{file}';

  static const Duration _fileTimeout = Duration(seconds: 20);

  Future<void>? _packFuture;

  Future<Directory> _dir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, dirName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Reads the persisted pack status and seeds [statusNotifier].
  Future<PackDownloadStatus> loadPersistedStatus() async {
    // Web: audio is streamed from the release URLs on demand (no
    // on-disk pack), so there is no persisted status to restore.
    if (kIsWeb) return statusNotifier.value;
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
      hisnPrint('AzkarSounds: failed to read persisted status: $e');
    }
    return statusNotifier.value;
  }

  Future<File> _statusFile() async {
    final docs = await getApplicationDocumentsDirectory();
    return File(p.join(docs.path, _statusFileName));
  }

  Future<void> _emitStatus(PackDownloadStatus status, {bool forcePersist = false}) async {
    statusNotifier.value = status;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!forcePersist && now - _lastPersistMs < 1000) return;
    _lastPersistMs = now;
    try {
      await (await _statusFile()).writeAsString(jsonEncode(status.toJson()), flush: true);
    } catch (_) {}
  }

  Future<void> _notifyFinished({required bool success}) async {
    final title = success ? SX.current.downloadCompleteTitle : SX.current.downloadFailedTitle;
    final body = success ? SX.current.azkarSoundsReady : SX.current.downloadFailedText;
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

  /// Local downloaded path for [fileName], or null when not downloaded.
  Future<String?> localPathFor(String fileName) async {
    if (kIsWeb) return null;
    final dir = await _dir();
    final file = File(p.join(dir.path, fileName));
    return await file.exists() && await file.length() > 0 ? file.path : null;
  }

  /// Whether the full pack was downloaded and extracted successfully.
  Future<bool> isPackDownloaded() async {
    if (kIsWeb) return false;
    final dir = await _dir();
    return File(p.join(dir.path, _packMarker)).existsSync();
  }

  /// Downloads a single audio file (first-play path). Returns its
  /// local path, or null when the download failed.
  Future<String?> downloadSingle(String fileName) async {
    if (kIsWeb) return null;
    final existing = await localPathFor(fileName);
    if (existing != null) return existing;

    final url = fileUrlTemplate.replaceAll('{file}', fileName);
    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: const {
              'User-Agent': 'Flutter/MuslimApp',
              'Accept-Encoding': 'identity',
            },
          )
          .timeout(_fileTimeout);
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        hisnPrint('AzkarSounds: $fileName -> HTTP ${response.statusCode}');
        return null;
      }
      final dir = await _dir();
      final tmp = File(p.join(dir.path, '$fileName.tmp'));
      await tmp.writeAsBytes(response.bodyBytes, flush: true);
      final target = File(p.join(dir.path, fileName));
      await tmp.rename(target.path);
      return target.path;
    } catch (e) {
      hisnPrint('AzkarSounds: downloadSingle($fileName) failed: $e');
      return null;
    }
  }

  /// Downloads (resuming) and extracts the whole pack. Joinable.
  /// [onProgress] receives 0.0..1.0 (download 0–0.8, extract 0.8–1.0).
  /// When [notifyOnComplete] is set (background runs), completion or
  /// failure is announced with a toast + system notification.
  Future<void> downloadPack({
    void Function(double progress)? onProgress,
    bool notifyOnComplete = false,
  }) {
    if (kIsWeb) {
      onProgress?.call(1);
      statusNotifier.value = const PackDownloadStatus.done();
      return Future<void>.value();
    }
    return _packFuture ??= _doDownloadPack(
      onProgress,
      notifyOnComplete,
    ).whenComplete(() => _packFuture = null);
  }

  Future<void> _doDownloadPack(
    void Function(double progress)? onProgress,
    bool notifyOnComplete,
  ) async {
    final dir = await _dir();
    final docs = await getApplicationDocumentsDirectory();
    final zipFile = File(p.join(docs.path, 'azkar_sounds.zip'));
    try {
      await _emitStatus(
        PackDownloadStatus(
          phase: PackDownloadPhase.downloading,
          receivedBytes: await zipFile.exists() ? await zipFile.length() : 0,
        ),
        forcePersist: true,
      );

      for (final url in packZipUrls) {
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
          final archive = ZipDecoder().decodeBytes(bytes);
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
          var written = 0;
          for (var i = 0; i < entries.length; i++) {
            final entry = entries[i];
            final name = p.basename(entry.name);
            if (name.endsWith('.mp3')) {
              try {
                final tmp = File(p.join(dir.path, '$name.tmp'));
                await tmp.writeAsBytes(entry.content as List<int>, flush: true);
                await tmp.rename(p.join(dir.path, name));
                written++;
              } catch (e) {
                hisnPrint('AzkarSounds: entry $name failed: $e');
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

          if (written > 0) {
            await File(p.join(dir.path, _packMarker)).writeAsString('ok', flush: true);
            await _safeDelete(zipFile);
            final settings = settingsRepo;
            if (settings != null) {
              await settings.changeAzkarSoundsAsked(value: true);
              await settings.changeAzkarSoundsAutoDownload(value: true);
            }
            await _emitStatus(
              const PackDownloadStatus.done(),
              forcePersist: true,
            );
            onProgress?.call(1.0);
            if (notifyOnComplete) await _notifyFinished(success: true);
            return;
          }
        } catch (e) {
          hisnPrint('AzkarSounds: pack download failed ($url): $e');
        }
      }
      throw StateError('AzkarSounds: all pack mirrors failed');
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

  /// Deletes the downloaded pack (used from the Downloads screen).
  Future<void> deletePack() async {
    if (kIsWeb) return;
    final dir = await _dir();
    await for (final entity in dir.list(followLinks: false)) {
      await _safeDelete(entity);
    }
    try {
      final docs = await getApplicationDocumentsDirectory();
      await _safeDelete(File(p.join(docs.path, 'azkar_sounds.zip')));
      await _safeDelete(await _statusFile());
    } catch (_) {}
    await _emitStatus(const PackDownloadStatus.idle(), forcePersist: true);
  }

  /// Starts the background pack download when the user previously
  /// consented to it.
  Future<void> maybeStartAutoDownload() async {
    if (kIsWeb) return;
    final persisted = await loadPersistedStatus();
    final interrupted =
        persisted.phase == PackDownloadPhase.downloading ||
        persisted.phase == PackDownloadPhase.extracting;
    if (!interrupted && !(settingsRepo?.azkarSoundsAutoDownload ?? false)) {
      return;
    }
    if (await isPackDownloaded()) {
      await _emitStatus(const PackDownloadStatus.done(), forcePersist: true);
      return;
    }
    hisnPrint(
      interrupted
          ? 'AzkarSounds: resuming interrupted background download'
          : 'AzkarSounds: starting consented background download',
    );
    try {
      await downloadPack(notifyOnComplete: true);
    } catch (e) {
      hisnPrint('AzkarSounds: background download failed: $e');
    }
  }

  Future<void> _safeDelete(FileSystemEntity entity) async {
    try {
      await entity.delete();
    } catch (_) {}
  }
}
