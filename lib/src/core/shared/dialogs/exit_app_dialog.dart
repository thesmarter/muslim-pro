import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';

bool _exitDialogShowing = false;

/// Asks the user to confirm closing the app.
///
/// Returns `true` only when the user taps the close button. Pressing the
/// system back button while the dialog is open dismisses it and returns
/// `false`. Concurrent calls (e.g. rapid hardware-back presses) are ignored
/// so dialogs never stack.
Future<bool> showExitConfirmationDialog(BuildContext context) async {
  if (_exitDialogShowing) return false;
  _exitDialogShowing = true;
  try {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const ExitAppDialog(),
    );
    return confirmed ?? false;
  } finally {
    _exitDialogShowing = false;
  }
}

/// Shows the exit confirmation dialog and closes the app if confirmed.
Future<void> confirmAppExit(BuildContext context) async {
  // Web has no "exit app" concept: the browser back button must
  // never be trapped behind an exit confirmation dialog.
  if (kIsWeb) return;
  if (await showExitConfirmationDialog(context)) {
    await SystemNavigator.pop();
  }
}

/// Confirmation dialog shown before exiting the app from a root screen.
class ExitAppDialog extends StatelessWidget {
  const ExitAppDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    return AlertDialog(
      title: Text(l10n.confirmExitAppTitle),
      content: Text(l10n.confirmExitAppMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop<bool>(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop<bool>(context, true),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}

/// Blocks pops for a root screen that has nowhere to go back to and asks
/// for confirmation before closing the app instead.
///
/// Use only on screens that are single-route roots (splash, first-run
/// onboarding); screens with internal navigation handle back themselves
/// and call [confirmAppExit] once there is nothing left to pop.
class ExitConfirmPopScope extends StatelessWidget {
  final Widget child;

  const ExitConfirmPopScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return child;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        unawaited(confirmAppExit(context));
      },
      child: child,
    );
  }
}
