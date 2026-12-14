import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/src/features/quran/data/repository/quran_library_service.dart';

void main() {
  group('QuranLibraryService.convertNumbers', () {
    test('Arabic locale uses Arabic-Indic digits', () {
      expect(
        QuranLibraryService.convertNumbers('Page 42', languageCode: 'ar'),
        'Page ٤٢',
      );
    });

    test('Hindi-digits preference overrides the locale', () {
      expect(
        QuranLibraryService.convertNumbers(
          '123',
          languageCode: 'en',
          hindiDigits: true,
        ),
        '١٢٣',
      );
    });

    test('Urdu and Bengali digit sets', () {
      expect(
        QuranLibraryService.convertNumbers('12', languageCode: 'ur'),
        '۱۲',
      );
      expect(
        QuranLibraryService.convertNumbers('12', languageCode: 'bn'),
        '১২',
      );
    });

    test('other locales/null keep western digits', () {
      expect(
        QuranLibraryService.convertNumbers('42', languageCode: 'en'),
        '42',
      );
      expect(QuranLibraryService.convertNumbers('42'), '42');
      expect(
        QuranLibraryService.convertNumbers('42', languageCode: 'fr'),
        '42',
      );
    });

    test('non-digit characters are untouched', () {
      expect(
        QuranLibraryService.convertNumbers('2:30-2:35', languageCode: 'ar'),
        '٢:٣٠-٢:٣٥',
      );
    });
  });

  group('QuranLibraryService.ensureInitialized', () {
    test('concurrent callers share one attempt; success is cached', () async {
      var attempts = 0;
      final gate = Completer<void>();
      final service = QuranLibraryService(
        initializer: ({required bool hindiDigits}) {
          attempts++;
          return gate.future;
        },
      );

      final first = service.ensureInitialized();
      final second = service.ensureInitialized();
      expect(attempts, 1);
      expect(service.isInitialized, isFalse);

      gate.complete();
      await Future.wait([first, second]);
      expect(service.isInitialized, isTrue);

      // Cached: further calls do not re-run the initializer.
      await service.ensureInitialized();
      expect(attempts, 1);
    });

    test('failure clears the cache so a retry can run again', () async {
      var attempts = 0;
      final service = QuranLibraryService(
        initializer: ({required bool hindiDigits}) async {
          attempts++;
          if (attempts == 1) throw StateError('boom');
        },
      );

      await expectLater(service.ensureInitialized(), throwsStateError);
      expect(service.isInitialized, isFalse);
      expect(attempts, 1);

      await service.ensureInitialized();
      expect(attempts, 2);
      expect(service.isInitialized, isTrue);
    });
  });
}
