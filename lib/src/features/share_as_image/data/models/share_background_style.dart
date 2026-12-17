import 'package:muslim/generated/lang/app_localizations.dart';

/// Decorative background treatments available for the shareable image card.
enum ShareBackgroundStyle {
  pattern('pattern', 'assets/images/share_bg_pattern.webp'),
  mosque('mosque', 'assets/images/share_bg_mosque.webp'),
  frame('frame', 'assets/images/share_bg_frame.webp'),
  plain('plain', null);

  ShareBackgroundStyle(this.storageKey, this.assetPath);

  final String storageKey;
  final String? assetPath;

  static ShareBackgroundStyle fromStorageKey(String? key) {
    for (final style in values) {
      if (style.storageKey == key) return style;
    }
    return ShareBackgroundStyle.pattern;
  }

  /// Opacity used when tinting [assetPath] with the card contrast colour.
  double get overlayOpacity => switch (this) {
    ShareBackgroundStyle.pattern => .10,
    ShareBackgroundStyle.mosque => .15,
    ShareBackgroundStyle.frame => .30,
    ShareBackgroundStyle.plain => 0,
  };

  String label(S s) => switch (this) {
    ShareBackgroundStyle.pattern => s.shareImageBackgroundPattern,
    ShareBackgroundStyle.mosque => s.shareImageBackgroundMosque,
    ShareBackgroundStyle.frame => s.shareImageBackgroundFrame,
    ShareBackgroundStyle.plain => s.shareImageBackgroundPlain,
  };
}
