import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/src/features/quran/data/models/quran_target.dart';
import 'package:quran_library/quran_library.dart';

void main() {
  group('QuranTarget.parseRange', () {
    test('parses western-digit ranges', () {
      final range = QuranTarget.parseRange('2:30-2:35');
      expect(range.startSurah, 2);
      expect(range.startAyah, 30);
      expect(range.endSurah, 2);
      expect(range.endAyah, 35);
    });

    test('parses Arabic-Indic digits and whitespace', () {
      final range = QuranTarget.parseRange(' ١٨:١-١٨:٥ ');
      expect(range.startSurah, 18);
      expect(range.startAyah, 1);
      expect(range.endSurah, 18);
      expect(range.endAyah, 5);
    });

    test('parses cross-surah ranges', () {
      final range = QuranTarget.parseRange('2:255-3:10');
      expect(range.endSurah, 3);
      expect(range.startAyah, 255);
    });

    test('throws FormatException on malformed input', () {
      expect(
        () => QuranTarget.parseRange('not-a-range'),
        throwsFormatException,
      );
      expect(() => QuranTarget.parseRange('2:30'), throwsFormatException);
      expect(() => QuranTarget.parseRange(''), throwsFormatException);
    });
  });

  group('QuranTarget clamping & equality', () {
    test('page target clamps to 1..604', () {
      expect(const QuranPageTarget(0).clampedPage, 1);
      expect(const QuranPageTarget(999).clampedPage, 604);
      expect(const QuranPageTarget(50).clampedPage, 50);
    });

    test('surah/juz/hizb targets clamp to their ranges', () {
      expect(const QuranSurahTarget(0).clampedSurah, 1);
      expect(const QuranSurahTarget(200).clampedSurah, 114);
      expect(const QuranJuzTarget(31).clampedJuz, 30);
      expect(const QuranHizbTarget(0).clampedHizb, 1);
      expect(const QuranHizbTarget(61).clampedHizb, 60);
    });

    test('ayah target clamps page and unique number', () {
      const target = QuranAyahTarget(page: 700, ayahUniqueNumber: 99999);
      expect(target.clampedPage, 604);
      expect(target.clampedUnique, 6236);
    });

    test('equality is by value', () {
      expect(const QuranTarget.page(42), const QuranTarget.page(42));
      expect(const QuranTarget.page(42), isNot(const QuranTarget.page(43)));
      expect(
        const QuranTarget.surah(18),
        isNot(const QuranTarget.page(18)),
      );
    });
  });

  test('QuranAyahTarget.fromAyah uses page + unique number', () {
    final ayah = AyahModel(
      ayahUQNumber: 2140,
      ayahNumber: 255,
      text: 'text',
      ayaTextEmlaey: 'text',
      juz: 3,
      page: 42,
      surahNumber: 2,
    );
    final target = QuranAyahTarget.fromAyah(ayah);
    expect(target.page, 42);
    expect(target.ayahUniqueNumber, 2140);
  });
}
