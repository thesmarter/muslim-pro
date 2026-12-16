import 'package:equatable/equatable.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';
import 'package:muslim/src/features/zikr_viewer/data/models/zikr_content.dart';

/// What the share-as-image screen is currently rendering.
enum ShareableContentKind { zikr, dua }

/// Normalised, render-ready content shared as an image.
///
/// Both adhkar ([DbContent]) and duas ([DbDua]) are converted to this single
/// shape so the share screen, settings and image card work identically for
/// both sources.
class ShareableContent extends Equatable {
  final ShareableContentKind kind;

  /// Numeric id used to build the output file name.
  final int id;
  final String title;
  final String text;
  final int count;
  final String fadl;
  final String source;

  /// Dua-only metadata (hadith grading and reference number).
  final String grade;
  final String reference;

  /// Zikr order/index (null for duas).
  final int? order;

  /// Whether the zikr originally contained Quranic text.
  final bool containsQuran;

  /// Fake-hadith cards use a negative title id and show their fadl verbatim.
  final bool isFakeHadith;

  const ShareableContent({
    required this.kind,
    required this.id,
    required this.title,
    required this.text,
    this.count = 1,
    this.fadl = '',
    this.source = '',
    this.grade = '',
    this.reference = '',
    this.order,
    this.containsQuran = false,
    this.isFakeHadith = false,
  });

  bool get isZikr => kind == ShareableContentKind.zikr;
  bool get isDua => kind == ShareableContentKind.dua;

  String get filePrefix => isDua ? 'Dua' : 'Hisn';

  @override
  List<Object?> get props => [
    kind,
    id,
    title,
    text,
    count,
    fadl,
    source,
    grade,
    reference,
    order,
    containsQuran,
    isFakeHadith,
  ];
}

/// Input passed to [ShareAsImageScreen] / `ShareImageCubit.start`.
sealed class ShareImageInput {
  const ShareImageInput();
}

final class ZikrShareInput extends ShareImageInput {
  final DbContent content;

  const ZikrShareInput(this.content);
}

final class DuaShareInput extends ShareImageInput {
  final DbDua dua;

  const DuaShareInput(this.dua);
}
