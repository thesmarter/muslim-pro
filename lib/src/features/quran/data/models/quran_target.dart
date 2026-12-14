import 'package:quran_library/quran_library.dart';

/// A typed navigation destination inside the Mushaf.
///
/// Replaces the old bare `startPage: int` parameter of `QuranReadScreen`.
/// All values are clamped to their valid ranges when applied, so callers
/// never crash the library with out-of-range input.
sealed class QuranTarget {
  const QuranTarget();

  /// Jumps to a Mushaf page (1..604).
  const factory QuranTarget.page(int page) = QuranPageTarget;

  /// Jumps to the first page of a surah (1..114).
  const factory QuranTarget.surah(int surahNumber) = QuranSurahTarget;

  /// Jumps to a juz' (1..30).
  const factory QuranTarget.juz(int juzNumber) = QuranJuzTarget;

  /// Jumps to a hizb (1..60).
  const factory QuranTarget.hizb(int hizbNumber) = QuranHizbTarget;

  /// Jumps to [page] and highlights the ayah identified by its
  /// unique number (1..6236) for a few seconds.
  const factory QuranTarget.ayah({
    required int page,
    required int ayahUniqueNumber,
  }) = QuranAyahTarget;

  /// Jumps to a saved bookmark.
  const factory QuranTarget.bookmark(BookmarkModel bookmark) = QuranBookmarkTarget;

  /// Applies this destination to the library.
  ///
  /// Works whether or not a Quran screen is currently open: when none is,
  /// the next Quran screen opens at this position (library behaviour).
  void apply(QuranLibrary library);

  /// Parses a highlighted-range specification such as `"2:30-2:35"`.
  ///
  /// Accepts Western and Arabic-Indic digits, and surrounding whitespace.
  /// Throws a [FormatException] on malformed input.
  static ({int startSurah, int startAyah, int endSurah, int endAyah}) parseRange(
    String text,
  ) {
    final normalized = text
        .trim()
        .replaceAllMapped(
          RegExp('[٠-٩]'),
          (m) => _arabicIndicDigits.indexOf(m.group(0)!).toString(),
        )
        .replaceAll(' ', '');
    final match = RegExp(r'^(\d+):(\d+)-(\d+):(\d+)$').firstMatch(normalized);
    if (match == null) {
      throw FormatException('Invalid Quran range: "$text"', text);
    }
    return (
      startSurah: int.parse(match.group(1)!),
      startAyah: int.parse(match.group(2)!),
      endSurah: int.parse(match.group(3)!),
      endAyah: int.parse(match.group(4)!),
    );
  }

  static const _arabicIndicDigits = '٠١٢٣٤٥٦٧٨٩';
}

/// Page target (the legacy `startPage` behaviour).
final class QuranPageTarget extends QuranTarget {
  final int page;

  const QuranPageTarget(this.page);

  /// Page clamped to 1..604.
  int get clampedPage => page.clamp(1, 604);

  @override
  void apply(QuranLibrary library) => library.jumpToPage(clampedPage);

  @override
  bool operator ==(Object other) => other is QuranPageTarget && other.page == page;

  @override
  int get hashCode => page.hashCode;

  @override
  String toString() => 'QuranTarget.page($page)';
}

/// First-page-of-surah target.
final class QuranSurahTarget extends QuranTarget {
  final int surahNumber;

  const QuranSurahTarget(this.surahNumber);

  int get clampedSurah => surahNumber.clamp(1, 114);

  @override
  void apply(QuranLibrary library) => library.jumpToSurah(clampedSurah);

  @override
  bool operator ==(Object other) => other is QuranSurahTarget && other.surahNumber == surahNumber;

  @override
  int get hashCode => surahNumber.hashCode;

  @override
  String toString() => 'QuranTarget.surah($surahNumber)';
}

/// Juz' target.
final class QuranJuzTarget extends QuranTarget {
  final int juzNumber;

  const QuranJuzTarget(this.juzNumber);

  int get clampedJuz => juzNumber.clamp(1, 30);

  @override
  void apply(QuranLibrary library) => library.jumpToJoz(clampedJuz);

  @override
  bool operator ==(Object other) => other is QuranJuzTarget && other.juzNumber == juzNumber;

  @override
  int get hashCode => juzNumber.hashCode;

  @override
  String toString() => 'QuranTarget.juz($juzNumber)';
}

/// Hizb target.
final class QuranHizbTarget extends QuranTarget {
  final int hizbNumber;

  const QuranHizbTarget(this.hizbNumber);

  int get clampedHizb => hizbNumber.clamp(1, 60);

  @override
  void apply(QuranLibrary library) => library.jumpToHizb(clampedHizb);

  @override
  bool operator ==(Object other) => other is QuranHizbTarget && other.hizbNumber == hizbNumber;

  @override
  int get hashCode => hizbNumber.hashCode;

  @override
  String toString() => 'QuranTarget.hizb($hizbNumber)';
}

/// Ayah target: jump to its page and highlight it.
final class QuranAyahTarget extends QuranTarget {
  final int page;
  final int ayahUniqueNumber;

  const QuranAyahTarget({required this.page, required this.ayahUniqueNumber});

  int get clampedPage => page.clamp(1, 604);
  int get clampedUnique => ayahUniqueNumber.clamp(1, 6236);

  /// Builds a target from a search-result [AyahModel].
  factory QuranAyahTarget.fromAyah(AyahModel ayah) => QuranAyahTarget(
    page: ayah.page,
    ayahUniqueNumber: ayah.ayahUQNumber,
  );

  @override
  void apply(QuranLibrary library) => library.jumpToAyah(clampedPage, clampedUnique);

  @override
  bool operator ==(Object other) =>
      other is QuranAyahTarget && other.page == page && other.ayahUniqueNumber == ayahUniqueNumber;

  @override
  int get hashCode => Object.hash(page, ayahUniqueNumber);

  @override
  String toString() => 'QuranTarget.ayah(page: $page, uq: $ayahUniqueNumber)';
}

/// Bookmark target.
final class QuranBookmarkTarget extends QuranTarget {
  final BookmarkModel bookmark;

  const QuranBookmarkTarget(this.bookmark);

  @override
  void apply(QuranLibrary library) => library.jumpToBookmark(bookmark);

  @override
  bool operator ==(Object other) =>
      other is QuranBookmarkTarget && other.bookmark.id == bookmark.id;

  @override
  int get hashCode => bookmark.id.hashCode;

  @override
  String toString() => 'QuranTarget.bookmark(${bookmark.id})';
}
