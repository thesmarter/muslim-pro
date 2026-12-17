import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/functions/show_toast.dart';
import 'package:muslim/src/core/utils/pack_download_status.dart';
import 'package:muslim/src/features/quran/data/repository/mushaf_fonts_download_service.dart';
import 'package:muslim/src/features/quran/data/repository/quran_library_service.dart';
import 'package:muslim/src/features/quran/presentation/widgets/quran_library_gate.dart';
import 'package:muslim/src/features/zikr_audio_player/data/repository/azkar_sounds_download_service.dart';
import 'package:quran_library/quran_library.dart';

/// Download management for optional content:
/// Mushaf QCF4 page fonts (~65 MB, seeded into the library's cache),
/// tafsir/translation sources, word-info data (recitations, morphology,
/// grammar, meanings), ayah-level tajweed rulings, the offline
/// Tasmee' model, and azkar recitation audio. Everything here is
/// on-demand storage; the app itself only bundles one default Quran
/// font (the library's `hafs` face used outside the Mushaf layout).
class QuranDownloadsScreen extends StatefulWidget {
  const QuranDownloadsScreen({super.key});

  @override
  State<QuranDownloadsScreen> createState() => _QuranDownloadsScreenState();
}

class _QuranDownloadsScreenState extends State<QuranDownloadsScreen> {
  QuranLibraryService get _service => sl<QuranLibraryService>();
  MushafFontsDownloadService get _fonts => sl<MushafFontsDownloadService>();
  AzkarSoundsDownloadService get _azkarSounds => sl<AzkarSoundsDownloadService>();

  final Set<int> _busyTafsir = {};
  final Set<WordInfoKind> _busyWordInfo = {};
  bool _busyTajweed = false;
  bool _busyTasmee = false;
  double _tasmeeProgress = 0;
  bool? _tasmeeReady;
  bool _busyFonts = false;
  int? _seededFonts;
  bool _busyAzkarSounds = false;
  bool? _azkarSoundsReady;

  PackDownloadPhase? _lastFontsPhase;
  PackDownloadPhase? _lastAzkarPhase;

  @override
  void initState() {
    super.initState();
    _fonts.statusNotifier.addListener(_onPackStatusChanged);
    _azkarSounds.statusNotifier.addListener(_onPackStatusChanged);
    unawaited(_loadPersistedStatuses());
    _service
        .isTasmeeModelReady()
        .then((ready) {
          if (mounted) setState(() => _tasmeeReady = ready);
        })
        .catchError((_) {
          _tasmeeReady = false;
        });
    _refreshDownloadStates();
  }

  @override
  void dispose() {
    _fonts.statusNotifier.removeListener(_onPackStatusChanged);
    _azkarSounds.statusNotifier.removeListener(_onPackStatusChanged);
    super.dispose();
  }

  Future<void> _loadPersistedStatuses() async {
    try {
      await _fonts.loadPersistedStatus();
      await _azkarSounds.loadPersistedStatus();
    } catch (_) {}
  }

  /// Live pack-status updates (progress, phase changes, background
  /// completion): rebuild the tiles and refresh counts on `done`.
  void _onPackStatusChanged() {
    if (!mounted) return;
    setState(() {});
    final fontsPhase = _fonts.statusNotifier.value.phase;
    final azkarPhase = _azkarSounds.statusNotifier.value.phase;
    final becameDone =
        (fontsPhase == PackDownloadPhase.done && _lastFontsPhase != PackDownloadPhase.done) ||
        (azkarPhase == PackDownloadPhase.done && _lastAzkarPhase != PackDownloadPhase.done);
    _lastFontsPhase = fontsPhase;
    _lastAzkarPhase = azkarPhase;
    if (becameDone) unawaited(_refreshDownloadStates());
  }

  String _mb(int bytes) => (bytes / 1048576).toStringAsFixed(1);

  /// Subtitle for a pack tile: live progress while downloading /
  /// extracting, the failure hint after an error, otherwise [idle].
  Widget _packSubtitle(PackDownloadStatus status, Widget idle) {
    final l10n = S.of(context);
    return switch (status.phase) {
      PackDownloadPhase.downloading => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(
            value: status.progress == 0 ? null : status.progress,
          ),
          const SizedBox(height: 4),
          Text(
            status.totalBytes > 0
                ? l10n.downloadProgressText(
                    _mb(status.receivedBytes),
                    _mb(status.totalBytes),
                    (status.progress * 100).round(),
                  )
                : l10n.downloadProgressUnknown(_mb(status.receivedBytes)),
          ),
        ],
      ),
      PackDownloadPhase.extracting => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(
            value: status.progress == 0 ? null : status.progress,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.extractProgressText(
              status.extractedEntries,
              status.totalEntries,
            ),
          ),
        ],
      ),
      PackDownloadPhase.failed => Text(l10n.downloadFailedText),
      _ => idle,
    };
  }

  Future<void> _refreshDownloadStates() async {
    try {
      final seeded = await _fonts.seededCount();
      final azkarReady = await _azkarSounds.isPackDownloaded();
      if (mounted) {
        setState(() {
          _seededFonts = seeded;
          _azkarSoundsReady = azkarReady;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _seededFonts = 0;
          _azkarSoundsReady = false;
        });
      }
    }
  }

  Future<void> _downloadTafsir(int index) async {
    setState(() => _busyTafsir.add(index));
    try {
      await _service.downloadTafsirSource(index);
      if (mounted) {
        showToast(msg: S.of(context).downloaded, type: ToastType.success);
      }
    } catch (_) {
      if (mounted) {
        showToast(msg: S.of(context).retry, type: ToastType.error);
      }
    } finally {
      if (mounted) setState(() => _busyTafsir.remove(index));
    }
  }

  Future<void> _deleteTafsir(int index) async {
    setState(() => _busyTafsir.add(index));
    try {
      await _service.deleteTafsirSource(index);
    } catch (_) {
      // Best effort: refresh the row state below regardless.
    } finally {
      if (mounted) setState(() => _busyTafsir.remove(index));
    }
  }

  Future<void> _downloadWordInfo(WordInfoKind kind) async {
    setState(() => _busyWordInfo.add(kind));
    try {
      await _service.downloadWordInfo(kind);
      if (mounted) {
        showToast(msg: S.of(context).downloaded, type: ToastType.success);
      }
    } catch (_) {
      if (mounted) {
        showToast(msg: S.of(context).wordInfoLoadError, type: ToastType.error);
      }
    } finally {
      if (mounted) setState(() => _busyWordInfo.remove(kind));
    }
  }

  Future<void> _downloadTajweed() async {
    setState(() => _busyTajweed = true);
    try {
      await _service.downloadTajweedAyah();
      if (mounted) {
        showToast(msg: S.of(context).downloaded, type: ToastType.success);
      }
    } catch (_) {
      if (mounted) {
        showToast(
          msg: S.of(context).tajweedLoadErrorText,
          type: ToastType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busyTajweed = false);
    }
  }

  Future<void> _downloadTasmeeModel() async {
    setState(() {
      _busyTasmee = true;
      _tasmeeProgress = 0;
    });
    try {
      await _service.downloadTasmeeModel(
        onProgress: (p) {
          if (mounted) setState(() => _tasmeeProgress = p);
        },
      );
      if (mounted) {
        setState(() => _tasmeeReady = true);
        showToast(msg: S.of(context).downloaded, type: ToastType.success);
      }
    } catch (_) {
      if (mounted) {
        showToast(msg: S.of(context).retry, type: ToastType.error);
      }
    } finally {
      if (mounted) setState(() => _busyTasmee = false);
    }
  }

  Future<void> _downloadFonts() async {
    setState(() => _busyFonts = true);
    try {
      await _fonts.downloadAll();
      if (mounted) {
        showToast(msg: S.of(context).downloaded, type: ToastType.success);
      }
    } catch (_) {
      if (mounted) {
        showToast(msg: S.of(context).retry, type: ToastType.error);
      }
    } finally {
      if (mounted) setState(() => _busyFonts = false);
      await _refreshDownloadStates();
    }
  }

  Future<void> _deleteFonts() async {
    setState(() => _busyFonts = true);
    try {
      await _fonts.deleteAll();
    } catch (_) {
      // Best effort: refresh the row state below regardless.
    } finally {
      if (mounted) setState(() => _busyFonts = false);
      await _refreshDownloadStates();
    }
  }

  Future<void> _downloadAzkarSounds() async {
    setState(() => _busyAzkarSounds = true);
    try {
      await _azkarSounds.downloadPack();
      if (mounted) {
        showToast(msg: S.of(context).downloaded, type: ToastType.success);
      }
    } catch (_) {
      if (mounted) {
        showToast(msg: S.of(context).retry, type: ToastType.error);
      }
    } finally {
      if (mounted) setState(() => _busyAzkarSounds = false);
      await _refreshDownloadStates();
    }
  }

  Future<void> _deleteAzkarSounds() async {
    setState(() => _busyAzkarSounds = true);
    try {
      await _azkarSounds.deletePack();
    } catch (_) {
      // Best effort: refresh the row state below regardless.
    } finally {
      if (mounted) setState(() => _busyAzkarSounds = false);
      await _refreshDownloadStates();
    }
  }

  String _wordInfoLabel(BuildContext context, WordInfoKind kind) {
    final s = S.of(context);
    return switch (kind) {
      WordInfoKind.recitations => s.wordInfoRecitations,
      WordInfoKind.tasreef => s.wordInfoTasreef,
      WordInfoKind.eerab => s.wordInfoEerab,
      WordInfoKind.meaning => s.wordInfoMeaning,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final fontsStatus = _fonts.statusNotifier.value;
    final fontsBusy = _busyFonts || fontsStatus.isActive;
    final fontsReady =
        fontsStatus.phase == PackDownloadPhase.done ||
        (_seededFonts != null && _seededFonts! >= MushafFontsDownloadService.totalPages);
    final azkarStatus = _azkarSounds.statusNotifier.value;
    final azkarBusy = _busyAzkarSounds || azkarStatus.isActive;
    final azkarReady = azkarStatus.phase == PackDownloadPhase.done || _azkarSoundsReady == true;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.quranDownloadsTitle)),
      body: QuranLibraryGate(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.quranDownloadsDesc),
            const SizedBox(height: 24),
            ExpansionTile(
              title: Text(l10n.tafsir),
              children: [
                ..._service.tafsirSources.asMap().entries.map((entry) {
                  final index = entry.key;
                  final source = entry.value;
                  final downloaded = _service.isTafsirSourceDownloaded(index);
                  final isCurrent = _service.selectedTafsirIndex == index;
                  final busy = _busyTafsir.contains(index);
                  return ListTile(
                    key: ValueKey('tafsir-$index'),
                    title: Text(source.name),
                    subtitle: Text(
                      isCurrent
                          ? l10n.currentSource
                          : (source.isTranslation ? l10n.translate : l10n.tafsir),
                    ),
                    trailing: busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : downloaded
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: l10n.selectSource,
                                icon: const Icon(Icons.check_circle_outline),
                                onPressed: () => setState(() => _service.selectTafsirSource(index)),
                              ),
                              IconButton(
                                tooltip: l10n.delete,
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _deleteTafsir(index),
                              ),
                            ],
                          )
                        : IconButton(
                            tooltip: l10n.download,
                            icon: const Icon(Icons.download_outlined),
                            onPressed: () => _downloadTafsir(index),
                          ),
                  );
                }),
              ],
            ),
            ExpansionTile(
              title: Text(l10n.wordInfoData),
              children: [
                for (final kind in WordInfoKind.values)
                  ListTile(
                    title: Text(_wordInfoLabel(context, kind)),
                    subtitle: Text(
                      _service.isWordInfoDownloaded(kind) ? l10n.downloaded : l10n.download,
                    ),
                    trailing: _busyWordInfo.contains(kind)
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : _service.isWordInfoDownloaded(kind)
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : IconButton(
                            tooltip: l10n.download,
                            icon: const Icon(Icons.download_outlined),
                            onPressed: () => _downloadWordInfo(kind),
                          ),
                  ),
              ],
            ),
            ExpansionTile(
              title: Text(l10n.tajweedAyahData),
              children: [
                ListTile(
                  title: Text(l10n.tajweedDownloadText),
                  subtitle: Text(
                    _service.isTajweedAyahDownloaded ? l10n.downloaded : l10n.download,
                  ),
                  trailing: _busyTajweed
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : _service.isTajweedAyahDownloaded
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : IconButton(
                          tooltip: l10n.download,
                          icon: const Icon(Icons.download_outlined),
                          onPressed: _downloadTajweed,
                        ),
                ),
              ],
            ),
            ExpansionTile(
              title: Text(l10n.tasmeeModelTitle),
              children: [
                ListTile(
                  title: Text(
                    _tasmeeReady == true ? l10n.tasmeeModelReady : l10n.tasmeeModelDownload,
                  ),
                  subtitle: _busyTasmee
                      ? LinearProgressIndicator(value: _tasmeeProgress)
                      : Text(l10n.tasmeeDisclaimerShort),
                  trailing: _busyTasmee
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : _tasmeeReady == true
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : IconButton(
                          tooltip: l10n.download,
                          icon: const Icon(Icons.download_outlined),
                          onPressed: _downloadTasmeeModel,
                        ),
                ),
              ],
            ),
            ExpansionTile(
              title: Text(l10n.mushafFontsTitle),
              children: [
                ListTile(
                  title: Text(l10n.mushafFontsDownload),
                  subtitle: _packSubtitle(
                    fontsStatus,
                    Text(
                      fontsReady
                          ? l10n.mushafFontsReady
                          : '${l10n.mushafFontsDownloadNote} '
                                '(${l10n.mushafFontsSeededPages(_seededFonts ?? 0)})',
                    ),
                  ),
                  trailing: fontsBusy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : fontsReady
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green),
                            IconButton(
                              tooltip: l10n.delete,
                              icon: const Icon(Icons.delete_outline),
                              onPressed: _deleteFonts,
                            ),
                          ],
                        )
                      : IconButton(
                          tooltip: l10n.download,
                          icon: const Icon(Icons.download_outlined),
                          onPressed: _downloadFonts,
                        ),
                ),
              ],
            ),
            ExpansionTile(
              title: Text(l10n.azkarSoundsTitle),
              children: [
                ListTile(
                  title: Text(l10n.azkarSoundsDownload),
                  subtitle: _packSubtitle(
                    azkarStatus,
                    Text(
                      azkarReady ? l10n.azkarSoundsReady : l10n.azkarSoundsDownloadNote,
                    ),
                  ),
                  trailing: azkarBusy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : azkarReady
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green),
                            IconButton(
                              tooltip: l10n.delete,
                              icon: const Icon(Icons.delete_outline),
                              onPressed: _deleteAzkarSounds,
                            ),
                          ],
                        )
                      : IconButton(
                          tooltip: l10n.download,
                          icon: const Icon(Icons.download_outlined),
                          onPressed: _downloadAzkarSounds,
                        ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              l10n.quranSourcesAttribution,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
