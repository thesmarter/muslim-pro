import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/core/di/dependency_injection.dart';
import 'package:muslim/src/features/ui/data/repository/local_repo.dart';
import 'package:muslim/src/features/ui/presentation/components/windows_app_bar.dart';
import 'package:window_manager/window_manager.dart';

class DesktopWindowWrapper extends StatefulWidget {
  final Widget? child;
  const DesktopWindowWrapper({
    super.key,
    this.child,
  });

  @override
  State<DesktopWindowWrapper> createState() => _DesktopWindowWrapperState();
}

class _DesktopWindowWrapperState extends State<DesktopWindowWrapper> {
  Window? _window;
  ListenerId? _listenerId;

  @override
  void initState() {
    super.initState();
    // Native FFI is unavailable under `flutter test`; never crash the UI
    // just because the window listener could not be attached.
    try {
      _window = WindowManager.instance.getCurrent();
      _listenerId = _window?.addListener(_onWindowEvent);
    } catch (_) {
      _window = null;
      _listenerId = null;
    }
  }

  void _onWindowEvent(WindowEvent event) {
    if (event is WindowResizedEvent && mounted) {
      sl<UIRepo>().changeDesktopWindowSize(MediaQuery.of(context).size);
    }
  }

  @override
  void dispose() {
    final window = _window;
    final listenerId = _listenerId;
    if (window != null && listenerId != null) {
      try {
        window.removeListener(listenerId);
      } catch (_) {}
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
        body: Column(
          children: [
            const UIAppBar(),
            Expanded(
              child: Card(
                clipBehavior: Clip.hardEdge,
                child: widget.child ?? const SizedBox(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
