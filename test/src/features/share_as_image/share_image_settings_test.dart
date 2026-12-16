import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:muslim/src/features/share_as_image/data/models/share_background_style.dart';
import 'package:muslim/src/features/share_as_image/data/models/share_image_settings.dart';
import 'package:muslim/src/features/share_as_image/data/models/shareable_content.dart';
import 'package:muslim/src/features/share_as_image/data/repository/share_as_image_const.dart';
import 'package:muslim/src/features/share_as_image/data/repository/share_as_image_repo.dart';
import 'package:muslim/src/features/share_as_image/presentation/controller/cubit/share_image_cubit.dart';

class MockShareAsImageRepo extends Mock implements ShareAsImageRepo {}

void main() {
  group('ShareImageSettings', () {
    test('round-trips background style and fonts through JSON', () {
      const settings = ShareImageSettings(
        titleTextColor: kShareImageTitleTextColor,
        bodyTextColor: kShareImageBodyTextColor,
        additionalTextColor: kShareImageAdditionalTextColor,
        backgroundColor: kShareImageBackgroundColor,
        fontSize: 30,
        showFadl: false,
        showSource: true,
        showZikrIndex: true,
        removeDiacritics: true,
        imageWidth: 720,
        imageQuality: 2.5,
        backgroundStyle: ShareBackgroundStyle.mosque,
        bodyFontFamily: 'ElMessiri',
        titleFontFamily: 'ReemKufi',
      );

      final restored = ShareImageSettings.fromJson(settings.toJson());

      expect(restored, settings);
      expect(restored.backgroundStyle, ShareBackgroundStyle.mosque);
      expect(restored.bodyFontFamily, 'ElMessiri');
      expect(restored.titleFontFamily, 'ReemKufi');
    });

    test('older saved maps fall back to the new defaults', () {
      final restored = ShareImageSettings.fromMap({
        'titleTextColor': kShareImageTitleTextColor.toARGB32(),
        'bodyTextColor': kShareImageBodyTextColor.toARGB32(),
        'additionalTextColor': kShareImageAdditionalTextColor.toARGB32(),
        'backgroundColor': kShareImageBackgroundColor.toARGB32(),
        'fontSize': 25,
        'showFadl': true,
        'showSource': true,
        'showZikrIndex': false,
        'removeDiacritics': false,
        'imageWidth': 600,
        'imageQuality': 2,
      });

      expect(restored.backgroundStyle, ShareBackgroundStyle.pattern);
      expect(restored.bodyFontFamily, kShareImageDefaultBodyFont);
      expect(restored.titleFontFamily, kShareImageDefaultTitleFont);
    });
  });

  group('ShareBackgroundStyle', () {
    test('unknown keys fall back to the pattern style', () {
      expect(
        ShareBackgroundStyle.fromStorageKey('does-not-exist'),
        ShareBackgroundStyle.pattern,
      );
      expect(ShareBackgroundStyle.fromStorageKey(null), ShareBackgroundStyle.pattern);
    });

    test('image styles provide assets while plain has none', () {
      expect(ShareBackgroundStyle.pattern.assetPath, isNotNull);
      expect(ShareBackgroundStyle.mosque.assetPath, isNotNull);
      expect(ShareBackgroundStyle.frame.assetPath, isNotNull);
      expect(ShareBackgroundStyle.plain.assetPath, isNull);
    });
  });

  group('ShareImageCubit.splitTextIntoChunks', () {
    late ShareImageCubit cubit;

    setUp(() {
      cubit = ShareImageCubit(MockShareAsImageRepo());
    });

    tearDown(() async {
      await cubit.close();
    });

    test('keeps short text on a single page', () {
      const text = 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ سُبْحَانَ اللَّهِ الْعَظِيمِ';
      final ranges = cubit.splitTextIntoChunks(text);

      expect(ranges, hasLength(1));
      expect(ranges.single.start, 0);
      expect(ranges.single.end, text.length);
    });

    test('splits long text on word boundaries and keeps every word', () {
      final words = List.generate(220, (i) => 'كلمة$i').join(' ');
      final ranges = cubit.splitTextIntoChunks(words, maxCharsPerPage: 200);

      expect(ranges.length, greaterThan(1));
      for (final range in ranges) {
        expect(range.start, lessThan(range.end));
        final chunk = words.substring(range.start, range.end);
        expect(chunk.trim(), isNotEmpty);
        expect(chunk.startsWith(' '), isFalse);
        expect(chunk.endsWith(' '), isFalse);
      }

      final chunks = ranges.map((r) => words.substring(r.start, r.end)).toList();
      expect(chunks.join(' '), words);
    });
  });

  group('ShareableContent', () {
    test('uses the right file prefix per kind', () {
      const zikr = ShareableContent(
        kind: ShareableContentKind.zikr,
        id: 12,
        title: 'ذكر',
        text: 'نص',
      );
      const dua = ShareableContent(
        kind: ShareableContentKind.dua,
        id: 3,
        title: 'دعاء',
        text: 'نص',
      );

      expect(zikr.isZikr, isTrue);
      expect(zikr.filePrefix, 'Hisn');
      expect(dua.isDua, isTrue);
      expect(dua.filePrefix, 'Dua');
    });
  });
}
