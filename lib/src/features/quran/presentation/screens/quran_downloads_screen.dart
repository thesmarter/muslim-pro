import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/functions/show_toast.dart';
import 'package:muslim/src/features/quran/data/repository/quran_library_service.dart';
import 'package:muslim/src/features/quran/presentation/widgets/quran_library_gate.dart';
import 'package:quran_library/quran_library.dart';

/// Download management for optional Mushaf content:
/// tafsir/translation sources, word-info data (recitations, morphology,
/// grammar, meanings), ayah-level tajweed rulings, and the offline
/// Tasmee' model. Everything here is on-demand storage — the Mushaf
/// itself (QPC v4 fonts) is bundled and works offline out of the box.
class QuranDownloadsScreen extends StatefulWidget {
  const QuranDownloadsScreen({super.key});

  @override
  State<QuranDownloadsScreen> createState() => _QuranDownloadsScreenState();
}

class _QuranDownloadsScreenState extends State<QuranDownloadsScreen> {
  QuranLibraryService get _service => sl<QuranLibraryService>();

  final Set<int> _busyTafsir = {};
  final Set<WordInfoKind> _busyWordInfo = {};
  bool _busyTajweed = false;
  bool _busyTasmee = false;
  double _tasmeeProgress = 0;
  bool? _tasmeeReady;

  @override
  void initState() {
    super.initState();
    _service
        .isTasmeeModelReady()
        .then((ready) {
          if (mounted) setState(() => _tasmeeReady = ready);
        })
        .catchError((_) {
          _tasmeeReady = false;
        });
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.quranDownloadsTitle)),
      body: QuranLibraryGate(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.quranDownloadsDesc),
            const SizedBox(height: 24),
            _SectionTitle(text: l10n.tafsir),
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
            const Divider(height: 32),
            _SectionTitle(text: l10n.wordInfoData),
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
            const Divider(height: 32),
            _SectionTitle(text: l10n.tajweedAyahData),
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
            const Divider(height: 32),
            _SectionTitle(text: l10n.tasmeeModelTitle),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
