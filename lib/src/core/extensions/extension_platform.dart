import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// Platform checks that also work on the web (no `dart:io`, whose
/// members throw when accessed in a browser build).
///
/// Replaces the former `extension on Platform` (dart:io) implementation;
/// all call sites use the static members, e.g. `PlatformExtension.isDesktop`.
class PlatformExtension {
  static bool get isDesktop {
    return !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.macOS ||
            defaultTargetPlatform == TargetPlatform.linux);
  }

  static bool get isDesktopOrWeb {
    return isDesktop || kIsWeb;
  }

  static bool get isPhone {
    return !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
  }

  static bool get isAndroid {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  static bool get isIOS {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  }

  static bool get isWindows {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
  }

  static bool get isMacOS {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
  }

  static bool get isLinux {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;
  }

  static String? get languageCode {
    return ui.PlatformDispatcher.instance.locale.languageCode;
  }
}
