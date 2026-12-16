import 'package:material_ui/material_ui.dart';

const Color kShareImageBackgroundColor = Color(0xFF191A21);
const Color kShareImageTitleTextColor = Color(0xFF01979F);
const Color kShareImageBodyTextColor = Color(0xFFFFF8EE);
const Color kShareImageAdditionalTextColor = Color(0xFFFFE2B9);

/// Default typography for the shared image card.
const String kShareImageDefaultBodyFont = 'Amiri';
const String kShareImageDefaultTitleFont = 'Cairo';

/// Approximate number of characters that fit comfortably on a single
/// 1080x1080 page before the text is split across pages.
const int kShareImageMaxCharsPerPage = 380;

/// A bundled font that can be used to render the shared image.
class ShareImageFontOption {
  final String family;
  final String label;

  const ShareImageFontOption(this.family, this.label);
}

const List<ShareImageFontOption> kShareImageFonts = [
  ShareImageFontOption('Amiri', 'Amiri'),
  ShareImageFontOption('Cairo', 'Cairo'),
  ShareImageFontOption('ElMessiri', 'El Messiri'),
  ShareImageFontOption('Tajawal', 'Tajawal'),
  ShareImageFontOption('ReemKufi', 'Reem Kufi'),
  ShareImageFontOption('ArefRuqaa', 'Aref Ruqaa'),
  ShareImageFontOption('Changa', 'Changa'),
  ShareImageFontOption('NotoNastaliqUrdu', 'Nastaliq'),
  ShareImageFontOption('Uthmanic2', 'Uthmanic'),
];
