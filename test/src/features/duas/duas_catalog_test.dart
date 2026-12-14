import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/src/core/values/constant.dart';
import 'package:muslim/src/features/duas/data/models/dua_catalog.dart';
import 'package:muslim/src/features/duas/data/models/dua_category.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DuaCatalog parsing', () {
    test('parses decimal version 1.1 and new fields (null reference)', () {
      final catalog = DuaCatalog.fromJsonString('''
      {
        "version": 1.1,
        "updatedAt": "2026-12-14",
        "duas": [
          {
            "id": "dua-quran",
            "title": "آية",
            "text": "نص",
            "category": "parents",
            "source": "القرآن الكريم",
            "hadithGrade": "قرآن",
            "referenceNumber": "الإسراء 24",
            "sourceType": "Quran"
          },
          {
            "id": "dua-personal",
            "title": "شخصي",
            "text": "نص",
            "category": "parents",
            "source": "دعاء جائز",
            "hadithGrade": "ليس حديثًا نبويًا بهذا اللفظ",
            "referenceNumber": null,
            "sourceType": "PersonalDua"
          }
        ]
      }
      ''');

      expect(catalog.version, '1.1');
      expect(catalog.duas, hasLength(2));

      final quran = catalog.duas[0];
      expect(quran.sourceType, DuaSourceType.quran);
      expect(quran.hadithGrade, 'قرآن');
      expect(quran.referenceNumber, 'الإسراء 24');

      final personal = catalog.duas[1];
      expect(personal.sourceType, DuaSourceType.personal);
      expect(personal.referenceNumber, '');
      expect(personal.hadithGrade, contains('ليس حديثًا'));
    });

    test('integer and string versions normalize the same way', () {
      expect(DuaCatalog.normalizeVersion(1), '1');
      expect(DuaCatalog.normalizeVersion(1.1), '1.1');
      expect(DuaCatalog.normalizeVersion('1.2'), '1.2');
      expect(DuaCatalog.normalizeVersion(null), '0');
    });
  });

  group('compareDuaCatalogVersions', () {
    test('compares dotted segments numerically', () {
      expect(compareDuaCatalogVersions('1.1', '1'), greaterThan(0));
      expect(compareDuaCatalogVersions('1', '1.1'), lessThan(0));
      expect(compareDuaCatalogVersions('1.10', '1.9'), greaterThan(0));
      expect(compareDuaCatalogVersions('2', '1.9'), greaterThan(0));
      expect(compareDuaCatalogVersions('1.1', '1.1.0'), 0);
      expect(compareDuaCatalogVersions('0', '0'), 0);
    });
  });

  test('bundled catalog asset is complete and consistent', () async {
    final raw = await rootBundle.loadString(kDuasBundledAsset);
    final catalog = DuaCatalog.fromJsonString(raw);

    expect(catalog.duas.length, greaterThanOrEqualTo(20));

    final validCategories = DuaCategory.values
        .map((c) => c.storageKey)
        .toSet();
    final seenIds = <String>{};

    for (final dua in catalog.duas) {
      expect(dua.remoteId, isNotNull);
      expect(seenIds.add(dua.remoteId!), isTrue, reason: 'duplicate ${dua.remoteId}');
      expect(dua.title, isNotEmpty);
      expect(dua.text, isNotEmpty);
      expect(validCategories, contains(dua.category));
      // New fields: grade + source type always recorded in the catalog.
      expect(dua.hadithGrade, isNotEmpty, reason: dua.remoteId);
      if (dua.sourceType == DuaSourceType.quran) {
        expect(dua.hadithGrade, 'قرآن', reason: dua.remoteId);
        expect(dua.referenceNumber, isNotEmpty, reason: dua.remoteId);
      }
      if (dua.sourceType == DuaSourceType.personal) {
        expect(dua.referenceNumber, isEmpty, reason: dua.remoteId);
      }
    }
  });
}
