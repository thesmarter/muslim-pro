import 'dart:math' as math;

import 'package:auto_size_text/auto_size_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/core/extensions/extension_color.dart';
import 'package:muslim/src/core/extensions/string_extension.dart';
import 'package:muslim/src/features/share_as_image/data/models/share_image_settings.dart';
import 'package:muslim/src/features/share_as_image/data/models/shareable_content.dart';
import 'package:muslim/src/features/share_as_image/data/models/shareable_image_card_settings.dart';
import 'package:muslim/src/features/share_as_image/presentation/components/dot_bar.dart';

class ShareableImageCard extends StatelessWidget {
  final ShareableContent content;
  final ShareableImageCardSettings settings;
  final TextRange? matnRange;
  final int splittedLength;
  final int splittedIndex;

  final ShareImageSettings shareImageSettings;

  const ShareableImageCard({
    super.key,
    required this.content,
    required this.settings,
    this.matnRange,
    this.splittedLength = 0,
    this.splittedIndex = 0,
    required this.shareImageSettings,
  });

  String get mainText {
    const String separator = '…';
    String mainText = matnRange != null
        ? content.text.substring(matnRange!.start, matnRange!.end)
        : content.text;

    if (splittedLength > 1) {
      if (splittedIndex == 0) {
        mainText += separator;
      } else if (splittedIndex == splittedLength - 1) {
        mainText = '$separator$mainText';
      } else {
        mainText = '$separator$mainText$separator';
      }
    }

    return mainText;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final backgroundColor = shareImageSettings.backgroundColor;
    final contrastColor = backgroundColor.getContrastColor;
    final titleColor = shareImageSettings.titleTextColor;
    final bodyColor = shareImageSettings.bodyTextColor;
    final additionalColor = shareImageSettings.additionalTextColor;
    final backgroundStyle = shareImageSettings.backgroundStyle;

    final titleText = shareImageSettings.showZikrIndex && content.order != null
        ? '${content.title} • ${s.shareImageZikrNumber(content.order!)}'
        : content.title;

    final whetherShowCount = content.count > 1;
    final whetherShowFadl = shareImageSettings.showFadl && content.fadl.isNotEmpty;
    final whetherShowSource = shareImageSettings.showSource && content.source.isNotEmpty;
    final whetherShowGrade = content.isDua && content.grade.isNotEmpty;
    final whetherShowReference = content.isDua && content.reference.isNotEmpty;
    final hasInfo =
        whetherShowCount ||
        whetherShowFadl ||
        whetherShowSource ||
        whetherShowGrade ||
        whetherShowReference;

    final currentText = shareImageSettings.removeDiacritics ? mainText.removeDiacritics : mainText;

    final infoStyle = TextStyle(
      fontFamily: shareImageSettings.titleFontFamily,
      fontSize: 27,
      height: 1.55,
      color: additionalColor,
      fontWeight: FontWeight.w500,
    );

    final infoWidgets = <Widget>[
      if (whetherShowCount)
        Text(
          s.shareImageCount(content.count),
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: infoStyle.copyWith(color: titleColor, fontWeight: FontWeight.w700),
        ),
      if (whetherShowFadl)
        AutoSizeText(
          content.isFakeHadith ? content.fadl : s.shareImageFadl(content.fadl),
          minFontSize: 16,
          maxLines: 4,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: infoStyle,
        ),
      if (whetherShowSource)
        AutoSizeText(
          s.shareImageSource(content.source),
          minFontSize: 16,
          maxLines: 3,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: infoStyle,
        ),
      if (whetherShowGrade)
        AutoSizeText(
          '${s.duaHadithGrade}: ${content.grade}',
          minFontSize: 16,
          maxLines: 2,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: infoStyle,
        ),
      if (whetherShowReference)
        AutoSizeText(
          '${s.duaReferenceNumber}: ${content.reference}',
          minFontSize: 16,
          maxLines: 2,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: infoStyle,
        ),
    ];

    return Container(
      color: backgroundColor,
      width: settings.imageSize.width,
      height: settings.imageSize.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (backgroundStyle.assetPath != null)
            Image.asset(
              backgroundStyle.assetPath!,
              fit: BoxFit.cover,
              color: contrastColor.withValues(alpha: backgroundStyle.overlayOpacity),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  backgroundColor.withValues(alpha: 0),
                  backgroundColor.withValues(alpha: .34),
                ],
                radius: .95,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(26),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(48),
                border: Border.all(
                  color: contrastColor.withValues(alpha: .20),
                  width: 2.5,
                ),
              ),
              padding: const EdgeInsets.all(8),
              child: Container(
                padding: const EdgeInsets.fromLTRB(34, 28, 34, 22),
                decoration: BoxDecoration(
                  color: contrastColor.withValues(alpha: .045),
                  borderRadius: BorderRadius.circular(38),
                  border: Border.all(
                    color: contrastColor.withValues(alpha: .10),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    /// Top ornament
                    _OrnamentDivider(color: titleColor.withValues(alpha: .75)),
                    const SizedBox(height: 10),

                    /// Title
                    AutoSizeText(
                      titleText,
                      minFontSize: 24,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: shareImageSettings.titleFontFamily,
                        fontSize: 44,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _OrnamentDivider(
                      color: contrastColor.withValues(alpha: .20),
                      small: true,
                    ),
                    const SizedBox(height: 12),

                    /// Main text
                    Expanded(
                      child: Center(
                        child: AutoSizeText(
                          currentText,
                          minFontSize: 18,
                          maxLines: 16,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontSize: shareImageSettings.fontSize * 2.4,
                            fontFamily: shareImageSettings.bodyFontFamily,
                            color: bodyColor,
                            height: 1.8,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),

                    /// Count / fadl / source / dua metadata
                    if (hasInfo) ...[
                      const SizedBox(height: 14),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 220),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: 880,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: contrastColor.withValues(alpha: .055),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: contrastColor.withValues(alpha: .10),
                                  width: 1.4,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < infoWidgets.length; i++) ...[
                                    if (i != 0) const SizedBox(height: 6),
                                    infoWidgets[i],
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],

                    /// Page dots for multi-page content
                    if (splittedLength > 1)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: DotBar(
                          activeIndex: splittedIndex,
                          length: splittedLength,
                          dotColor: titleColor,
                        ),
                      ),

                    const SizedBox(height: 12),

                    /// Footer branding
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/images/app_icon.png',
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Flexible(
                          child: Text(
                            s.shareImageBrand,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: shareImageSettings.titleFontFamily,
                              fontSize: 26,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              color: titleColor.withValues(alpha: .92),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrnamentDivider extends StatelessWidget {
  final Color color;
  final bool small;

  const _OrnamentDivider({required this.color, this.small = false});

  @override
  Widget build(BuildContext context) {
    final diamondSize = small ? 7.0 : 10.0;
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1.4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0), color],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: diamondSize,
              height: diamondSize,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1.4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
