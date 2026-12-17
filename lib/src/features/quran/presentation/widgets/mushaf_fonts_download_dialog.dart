import 'dart:async';

import 'package:material_ui/material_ui.dart' hide Axis;
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/core/functions/show_toast.dart';
import 'package:muslim/src/features/quran/data/repository/mushaf_fonts_download_service.dart';
import 'package:muslim/src/features/settings/data/repository/app_settings_repo.dart';

enum _FontsChoice { now, background, later }

bool _promptInFlight = false;

/// Asks the user (once per install) whether to download the Mushaf
/// page fonts (~65 MB) now, in the background on future app starts,
/// or later. Per-page seeding around the opening page always happens
/// before this prompt (see `QuranLibraryGate`), so declining only
/// defers the full offline pack — reading still works page by page.
Future<void> promptMushafFontsDownloadIfNeeded(BuildContext context) async {
  if (_promptInFlight) return;

  final AppSettingsRepo settings;
  final MushafFontsDownloadService fonts;
  try {
    settings = sl<AppSettingsRepo>();
    fonts = sl<MushafFontsDownloadService>();
  } catch (_) {
    return;
  }

  if (settings.mushafFontsAsked) return;
  if (await fonts.isFullySeeded()) {
    await settings.changeMushafFontsAsked(value: true);
    return;
  }
  if (!context.mounted) return;

  _promptInFlight = true;
  try {
    final l10n = S.of(context);
    final choice = await showDialog<_FontsChoice>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.mushafFontsTitle),
        content: Text(l10n.mushafFontsDownloadDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(_FontsChoice.later),
            child: Text(l10n.later),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(_FontsChoice.background),
            child: Text(l10n.fontsDownloadInBackground),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(_FontsChoice.now),
            child: Text(l10n.fontsDownloadNow),
          ),
        ],
      ),
    );
    if (choice == null) return;

    await settings.changeMushafFontsAsked(value: true);

    switch (choice) {
      case _FontsChoice.later:
        return;
      case _FontsChoice.background:
        await settings.changeMushafFontsAutoDownload(value: true);
        unawaited(
          fonts.downloadAll(notifyOnComplete: true).catchError((Object e) {
            hisnPrint('MushafFonts: background download failed: $e');
          }),
        );
        if (context.mounted) {
          showToast(
            msg: S.of(context).fontsDownloadingInBackground,
            type: ToastType.success,
          );
        }
        return;
      case _FontsChoice.now:
        await settings.changeMushafFontsAutoDownload(value: true);
        if (!context.mounted) return;
        await _downloadWithProgress(context, fonts);
        return;
    }
  } finally {
    _promptInFlight = false;
  }
}

Future<void> _downloadWithProgress(
  BuildContext context,
  MushafFontsDownloadService fonts,
) async {
  final l10n = S.of(context);
  final progress = ValueNotifier<double>(0);
  BuildContext? dialogCtx;

  final dialogFuture = showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      dialogCtx = ctx;
      return AlertDialog(
        title: Text(l10n.mushafFontsDownloading),
        content: ValueListenableBuilder<double>(
          valueListenable: progress,
          builder: (_, value, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(value: value == 0 ? null : value),
              const SizedBox(height: 12),
              Text(l10n.mushafFontsDownloadNote),
            ],
          ),
        ),
      );
    },
  );

  Object? error;
  try {
    await fonts.downloadAll(onProgress: (p) => progress.value = p);
  } catch (e) {
    error = e;
    hisnPrint('MushafFonts: download failed: $e');
  }

  final ctx = dialogCtx;
  if (ctx != null && ctx.mounted) {
    Navigator.of(ctx).pop();
  }
  await dialogFuture;
  progress.dispose();

  if (context.mounted) {
    showToast(
      msg: error == null ? l10n.downloaded : l10n.retry,
      type: error == null ? ToastType.success : ToastType.error,
    );
  }
}
