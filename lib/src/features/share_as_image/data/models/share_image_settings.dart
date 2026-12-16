import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/src/features/share_as_image/data/models/share_background_style.dart';
import 'package:muslim/src/features/share_as_image/data/repository/share_as_image_const.dart';

class ShareImageSettings extends Equatable {
  final Color titleTextColor;
  final Color bodyTextColor;
  final Color additionalTextColor;
  final Color backgroundColor;
  final double fontSize;
  final bool showFadl;
  final bool showSource;
  final bool showZikrIndex;
  final bool removeDiacritics;
  final int imageWidth;
  final double imageQuality;
  final ShareBackgroundStyle backgroundStyle;
  final String bodyFontFamily;
  final String titleFontFamily;

  const ShareImageSettings({
    required this.titleTextColor,
    required this.bodyTextColor,
    required this.additionalTextColor,
    required this.backgroundColor,
    required this.fontSize,
    required this.showFadl,
    required this.showSource,
    required this.showZikrIndex,
    required this.removeDiacritics,
    required this.imageWidth,
    required this.imageQuality,
    this.backgroundStyle = ShareBackgroundStyle.pattern,
    this.bodyFontFamily = kShareImageDefaultBodyFont,
    this.titleFontFamily = kShareImageDefaultTitleFont,
  });

  ShareImageSettings copyWith({
    Color? titleTextColor,
    Color? bodyTextColor,
    Color? additionalTextColor,
    Color? backgroundColor,
    double? fontSize,
    bool? showFadl,
    bool? showSource,
    bool? showZikrIndex,
    bool? removeDiacritics,
    int? imageWidth,
    double? imageQuality,
    ShareBackgroundStyle? backgroundStyle,
    String? bodyFontFamily,
    String? titleFontFamily,
  }) {
    return ShareImageSettings(
      titleTextColor: titleTextColor ?? this.titleTextColor,
      bodyTextColor: bodyTextColor ?? this.bodyTextColor,
      additionalTextColor: additionalTextColor ?? this.additionalTextColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      fontSize: fontSize ?? this.fontSize,
      showFadl: showFadl ?? this.showFadl,
      showSource: showSource ?? this.showSource,
      showZikrIndex: showZikrIndex ?? this.showZikrIndex,
      removeDiacritics: removeDiacritics ?? this.removeDiacritics,
      imageWidth: imageWidth ?? this.imageWidth,
      imageQuality: imageQuality ?? this.imageQuality,
      backgroundStyle: backgroundStyle ?? this.backgroundStyle,
      bodyFontFamily: bodyFontFamily ?? this.bodyFontFamily,
      titleFontFamily: titleFontFamily ?? this.titleFontFamily,
    );
  }

  @override
  List<Object> get props {
    return [
      titleTextColor,
      bodyTextColor,
      additionalTextColor,
      backgroundColor,
      fontSize,
      showFadl,
      showSource,
      showZikrIndex,
      removeDiacritics,
      imageWidth,
      imageQuality,
      backgroundStyle,
      bodyFontFamily,
      titleFontFamily,
    ];
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'titleTextColor': titleTextColor.toARGB32(),
      'bodyTextColor': bodyTextColor.toARGB32(),
      'additionalTextColor': additionalTextColor.toARGB32(),
      'backgroundColor': backgroundColor.toARGB32(),
      'fontSize': fontSize,
      'showFadl': showFadl,
      'showSource': showSource,
      'showZikrIndex': showZikrIndex,
      'removeDiacritics': removeDiacritics,
      'imageWidth': imageWidth,
      'imageQuality': imageQuality,
      'backgroundStyle': backgroundStyle.storageKey,
      'bodyFontFamily': bodyFontFamily,
      'titleFontFamily': titleFontFamily,
    };
  }

  /// Tolerant parser so settings saved by older app versions (missing the
  /// newer background/font fields) keep loading with sensible defaults.
  factory ShareImageSettings.fromMap(Map<String, dynamic> map) {
    int readColor(String key, Color fallback) => (map[key] as int?) ?? fallback.toARGB32();

    return ShareImageSettings(
      titleTextColor: Color(readColor('titleTextColor', kShareImageTitleTextColor)),
      bodyTextColor: Color(readColor('bodyTextColor', kShareImageBodyTextColor)),
      additionalTextColor: Color(
        readColor('additionalTextColor', kShareImageAdditionalTextColor),
      ),
      backgroundColor: Color(readColor('backgroundColor', kShareImageBackgroundColor)),
      fontSize: (map['fontSize'] as num?)?.toDouble() ?? 25,
      showFadl: map['showFadl'] as bool? ?? true,
      showSource: map['showSource'] as bool? ?? true,
      showZikrIndex: map['showZikrIndex'] as bool? ?? false,
      removeDiacritics: map['removeDiacritics'] as bool? ?? false,
      imageWidth: map['imageWidth'] as int? ?? 600,
      imageQuality: (map['imageQuality'] as num?)?.toDouble() ?? 2,
      backgroundStyle: ShareBackgroundStyle.fromStorageKey(
        map['backgroundStyle'] as String?,
      ),
      bodyFontFamily: map['bodyFontFamily'] as String? ?? kShareImageDefaultBodyFont,
      titleFontFamily: map['titleFontFamily'] as String? ?? kShareImageDefaultTitleFont,
    );
  }

  String toJson() => json.encode(toMap());

  factory ShareImageSettings.fromJson(String source) =>
      ShareImageSettings.fromMap(json.decode(source) as Map<String, dynamic>);
}
