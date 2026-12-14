import 'package:flutter_test/flutter_test.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';
import 'package:muslim/src/features/duas/data/repository/duas_database_helper.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

DbDua _remote(String id, String title, int order) => DbDua(
  remoteId: id,
  title: title,
  text: 'text-$id',
  category: 'general',
  source: 'src',
  hadithGrade: 'صحيح',
  referenceNumber: 'ref-$id',
  sourceType: DuaSourceType.hadith,
  origin: DuaOrigin.remote,
  sortOrder: order,
);

DbDua _user(String title, int order, DateTime at) => DbDua(
  title: title,
  text: 'user-text-$title',
  category: 'anxiety',
  origin: DuaOrigin.user,
  sortOrder: order,
  createdAt: at,
  updatedAt: at,
);

void main() {
  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onCreate: (db, version) => DuasDatabaseHelper.createTable(db),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('insertUserDua forces user origin and null remote id', () async {
    final id = await DuasDatabaseHelper.insertUserDua(
      db,
      DbDua(
        remoteId: 'should-be-cleared',
        title: 'My dua',
        text: '...',
        origin: DuaOrigin.remote,
      ),
    );

    final all = await DuasDatabaseHelper.getAllDuas(db);
    expect(all, hasLength(1));
    expect(all.single.id, id);
    expect(all.single.isUser, isTrue);
    expect(all.single.remoteId, isNull);
  });

  test(
    'remote sync updates defaults but never touches user duas or their order',
    () async {
      final t0 = DateTime(2026, 1, 1, 10);
      final t1 = DateTime(2026, 1, 2, 10);

      // Seed user duas (deliberately interleaved sort orders).
      final userId1 = await DuasDatabaseHelper.insertUserDua(
        db,
        _user('first user dua', 7, t0),
      );
      final userId2 = await DuasDatabaseHelper.insertUserDua(
        db,
        _user('second user dua', 3, t1),
      );

      // Catalog v1.
      await DuasDatabaseHelper.replaceRemoteDuas(db, [
        _remote('r1', 'Remote One', 0),
        _remote('r2', 'Remote Two', 1),
        _remote('r3', 'Remote Three', 2),
      ], t0);

      final afterV1 = await DuasDatabaseHelper.getAllDuas(db);
      expect(afterV1.where((d) => d.isUser).map((d) => d.id),
          containsAll(<int?>[userId1, userId2]));

      // Snapshot the user rows exactly as stored.
      final userBefore = afterV1.where((d) => d.isUser).toList();
      expect(userBefore.map((d) => d.title), [
        'second user dua', // sort_order 3 before 7
        'first user dua',
      ]);

      // Catalog v2: r1 edited + moved, r2 removed, r4 added.
      final t2 = DateTime(2026, 2, 1, 10);
      await DuasDatabaseHelper.replaceRemoteDuas(db, [
        _remote('r3', 'Remote Three', 0),
        _remote('r1', 'Remote One EDITED', 1),
        _remote('r4', 'Remote Four NEW', 2),
      ], t2);

      final afterV2 = await DuasDatabaseHelper.getAllDuas(db);
      final userAfter = afterV2.where((d) => d.isUser).toList();
      final remoteAfter = afterV2.where((d) => d.isRemote).toList();

      // User duas: identical rows (id, order, timestamps, content).
      expect(userAfter, hasLength(2));
      for (final before in userBefore) {
        final after = userAfter.singleWhere((d) => d.id == before.id);
        expect(after, before);
      }

      // Remote duas: synced set + order, created_at preserved for kept ids.
      expect(remoteAfter.map((d) => d.remoteId), ['r3', 'r1', 'r4']);
      expect(remoteAfter.map((d) => d.title), [
        'Remote Three',
        'Remote One EDITED',
        'Remote Four NEW',
      ]);
      expect(
        remoteAfter.singleWhere((d) => d.remoteId == 'r1').createdAt,
        t0,
      );
      expect(
        remoteAfter.singleWhere((d) => d.remoteId == 'r4').createdAt,
        t2,
      );

      // New catalog fields survive the round-trip to the database.
      final r1 = remoteAfter.singleWhere((d) => d.remoteId == 'r1');
      expect(r1.hadithGrade, 'صحيح');
      expect(r1.referenceNumber, 'ref-r1');
      expect(r1.sourceType, DuaSourceType.hadith);
      // User rows keep personal defaults.
      expect(userAfter.first.sourceType, DuaSourceType.personal);
      expect(userAfter.first.hadithGrade, '');
      expect(userAfter.first.referenceNumber, '');

      // Global ordering partitions by origin: user block first.
      expect(afterV2.take(2).every((d) => d.isUser), isTrue);
      expect(afterV2.skip(2).every((d) => d.isRemote), isTrue);
    },
  );

  test('user update/delete cannot affect remote rows', () async {
    await DuasDatabaseHelper.replaceRemoteDuas(db, [
      _remote('r1', 'Remote One', 0),
    ], DateTime(2026, 1, 1));
    final remote = (await DuasDatabaseHelper.getAllDuas(db)).single;

    final updated = await DuasDatabaseHelper.updateUserDua(
      db,
      remote.copyWith(title: 'HACKED'),
    );
    final deleted = await DuasDatabaseHelper.deleteUserDua(db, remote.id!);

    expect(updated, 0);
    expect(deleted, 0);

    final stillThere = await DuasDatabaseHelper.getAllDuas(db);
    expect(stillThere.single.title, 'Remote One');
    expect(stillThere.single.isRemote, isTrue);
  });

  test('upgradeTable v2->v3 adds columns and keeps user rows intact',
      () async {
    final oldDb = await openDatabase(
      inMemoryDatabasePath,
      version: 2,
      onCreate: (database, version) async {
        // The pre-v3 schema (no hadith_grade/reference_number/source_type).
        await database.execute('''
        CREATE TABLE "duas" (
          "_id" INTEGER,
          "remote_id" TEXT UNIQUE,
          "title" TEXT NOT NULL,
          "text" TEXT NOT NULL,
          "category" TEXT DEFAULT 'general',
          "source" TEXT DEFAULT '',
          "fadl" TEXT DEFAULT '',
          "origin" TEXT NOT NULL DEFAULT 'user',
          "sort_order" INTEGER DEFAULT 0,
          "created_at" TEXT,
          "updated_at" TEXT,
          PRIMARY KEY("_id" AUTOINCREMENT)
        );
        ''');
      },
    );
    addTearDown(oldDb.close);

    await oldDb.insert('duas', {
      'title': 'user dua before upgrade',
      'text': 'keep me',
      'origin': 'user',
      'sort_order': 9,
    });

    await DuasDatabaseHelper.upgradeTable(oldDb, 2);
    // Idempotent: a second run (e.g. restored partially-upgraded db) is safe.
    await DuasDatabaseHelper.upgradeTable(oldDb, 2);

    final all = await DuasDatabaseHelper.getAllDuas(oldDb);
    expect(all, hasLength(1));
    expect(all.single.title, 'user dua before upgrade');
    expect(all.single.text, 'keep me');
    expect(all.single.sortOrder, 9);
    expect(all.single.hadithGrade, '');
    expect(all.single.referenceNumber, '');
    expect(all.single.sourceType, DuaSourceType.personal);
  });

  test('user update and delete work on user rows', () async {
    final id = await DuasDatabaseHelper.insertUserDua(
      db,
      _user('mine', 1, DateTime(2026, 1, 1)),
    );

    final updated = await DuasDatabaseHelper.updateUserDua(
      db,
      DbDua(
        id: id,
        title: 'mine edited',
        text: 'new text',
        category: 'travel',
        origin: DuaOrigin.user,
        sortOrder: 5,
      ),
    );
    expect(updated, 1);

    var all = await DuasDatabaseHelper.getAllDuas(db);
    expect(all.single.title, 'mine edited');
    expect(all.single.category, 'travel');
    expect(all.single.sortOrder, 5);

    final deleted = await DuasDatabaseHelper.deleteUserDua(db, id);
    expect(deleted, 1);
    all = await DuasDatabaseHelper.getAllDuas(db);
    expect(all, isEmpty);
  });
}
