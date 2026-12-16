part of 'share_image_cubit.dart';

sealed class ShareImageState extends Equatable {
  const ShareImageState();

  @override
  List<Object> get props => [];
}

final class ShareImageLoadingState extends ShareImageState {}

class ShareImageLoadedState extends ShareImageState {
  final ShareableContent content;
  final ShareImageSettings shareImageSettings;
  final bool showLoadingIndicator;
  final List<TextRange> splittedMatn;

  final ShareableImageCardSettings settings;

  final int activeIndex;

  const ShareImageLoadedState({
    required this.content,
    required this.shareImageSettings,
    required this.showLoadingIndicator,
    required this.splittedMatn,
    required this.settings,
    required this.activeIndex,
  });

  double get dividerSize => 3;
  double get titleFactor => .8;
  double get fadlFactor => .8;
  double get sourceFactor => .7;

  String imageTitle(S s) {
    if (shareImageSettings.showZikrIndex && content.order != null) {
      return '${content.title} • ${s.shareImageZikrNumber(content.order!)}';
    }
    return content.title;
  }

  @override
  List<Object> get props => [
    content,
    shareImageSettings,
    showLoadingIndicator,
    splittedMatn,
    settings,
    activeIndex,
  ];

  ShareImageLoadedState copyWith({
    ShareableContent? content,
    ShareImageSettings? shareImageSettings,
    bool? showLoadingIndicator,
    List<TextRange>? splittedMatn,
    ShareableImageCardSettings? settings,
    int? activeIndex,
  }) {
    return ShareImageLoadedState(
      content: content ?? this.content,
      shareImageSettings: shareImageSettings ?? this.shareImageSettings,
      showLoadingIndicator: showLoadingIndicator ?? this.showLoadingIndicator,
      splittedMatn: splittedMatn ?? this.splittedMatn,
      settings: settings ?? this.settings,
      activeIndex: activeIndex ?? this.activeIndex,
    );
  }
}
