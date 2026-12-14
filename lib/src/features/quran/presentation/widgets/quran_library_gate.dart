import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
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

  Future<void> _run() => widget.initialization != null
      ? widget.initialization!()
      : sl<QuranLibraryService>().ensureInitialized();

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
