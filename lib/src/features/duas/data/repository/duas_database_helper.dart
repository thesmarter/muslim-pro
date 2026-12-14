import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';
import 'package:sqflite/sqflite.dart';

/// SQL + CRUD for the `duas` table that lives inside the user-data database
/// (`data.db`, see `UserDataDBHelper`).
///
/// All methods take an already-open [Database] so they can be unit tested
/// against an in-memory database, and so `UserDataDBHelper` can create the
/// table from its `onCreate`/`onUpgrade` callbacks.
///
/// Invariants enforced here:
/// - Remote sync (`replaceRemoteDuas`) only ever touches rows with
///   `origin = 'remote'` — user duas (their ids, order and timestamps) are
///   never modified by a catalog update.
/// - User rows can only be inserted/updated/deleted through the user
///   methods, which force `origin = 'user'` and `remote_id = NULL`.
class DuasDatabaseHelper {
  DuasDatabaseHelper._();

  static const String tableName = 'duas';

  static const String createTableSql = '''
  CREATE TABLE IF NOT EXISTS "$tableName" (
    "_id"	INTEGER,
    "remote_id"	TEXT UNIQUE,
    "title"	TEXT NOT NULL,
    "text"	TEXT NOT NULL,
    "category"	TEXT DEFAULT 'general',
    "source"	TEXT DEFAULT '',
    "fadl"	TEXT DEFAULT '',
    "hadith_grade"	TEXT DEFAULT '',
    "reference_number"	TEXT DEFAULT '',
    "source_type"	TEXT DEFAULT 'PersonalDua',
    "origin"	TEXT NOT NULL DEFAULT 'user',
    "sort_order"	INTEGER DEFAULT 0,
    "created_at"	TEXT,
    "updated_at"	TEXT,
    PRIMARY KEY("_id" AUTOINCREMENT)
  );
  ''';

  static Future<void> createTable(Database db) async {
    await db.execute(createTableSql);
    await db.execute(
      'CREATE INDEX IF NOT EXISTS "idx_duas_origin_order" '
      'ON "$tableName" ("origin", "sort_order", "created_at")',
    );
  }

  /// Adds the v3 columns (`hadith_grade`, `reference_number`, `source_type`)
  /// to a table created by v2. Each ALTER is guarded so a partially-upgraded
  /// or restored database cannot fail the migration; existing rows (user
  /// duas included) keep their values and get the column defaults.
  static Future<void> upgradeTable(Database db, int oldVersion) async {
    if (oldVersion >= 3) return;
    const additions = <String, String>{
      'hadith_grade': "TEXT DEFAULT ''",
      'reference_number': "TEXT DEFAULT ''",
      'source_type': "TEXT DEFAULT 'PersonalDua'",
    };
    for (final entry in additions.entries) {
      try {
        await db.execute(
          'ALTER TABLE "$tableName" ADD COLUMN "${entry.key}" ${entry.value}',
        );
      } catch (e) {
        hisnPrint('DuasDatabaseHelper: column ${entry.key} already present: $e');
      }
    }
  }

  /// User duas first (their own insertion order), then remote duas in
  /// catalog order. Partitioning by origin guarantees a remote re-sort can
  /// never change the relative order of user duas.
  static const String _orderBy =
      "CASE \"origin\" WHEN 'user' THEN 0 ELSE 1 END ASC, "
      '"sort_order" ASC, "created_at" ASC, "_id" ASC';

  static Future<List<DbDua>> getAllDuas(Database db) async {
    final maps = await db.query(tableName, orderBy: _orderBy);
    return maps.map(DbDua.fromMap).toList();
  }

  static Future<List<DbDua>> getDuasByOrigin(
    Database db,
    DuaOrigin origin,
  ) async {
    final maps = await db.query(
      tableName,
      where: 'origin = ?',
      whereArgs: [origin.storageValue],
      orderBy: _orderBy,
    );
    return maps.map(DbDua.fromMap).toList();
  }

  static Future<int> countDuas(Database db, DuaOrigin origin) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM "$tableName" WHERE origin = ?',
      [origin.storageValue],
    );
    return (result.first['c'] as int?) ?? 0;
  }

  /// Highest `sort_order` currently used by user duas (0 when none), used to
  /// append a new user dua at the end of its own group.
  static Future<int> maxUserSortOrder(Database db) async {
    final result = await db.rawQuery(
      "SELECT MAX(sort_order) AS m FROM \"$tableName\" WHERE origin = 'user'",
    );
    return (result.first['m'] as int?) ?? 0;
  }

  static Future<int> insertUserDua(Database db, DbDua dua) {
    final userDua = dua.copyWith(origin: DuaOrigin.user);
    // remoteId is forced to null by toMap of the copy above via a fresh map:
    final map = userDua.toMap()..['remote_id'] = null;
    return db.insert(tableName, map);
  }

  static Future<int> updateUserDua(Database db, DbDua dua) async {
    if (dua.id == null) return 0;
    final map = dua.copyWith(origin: DuaOrigin.user).toMap()
      ..['remote_id'] = null
      ..remove('_id');
    return await db.update(
      tableName,
      map,
      where: "_id = ? AND origin = 'user'",
      whereArgs: [dua.id],
    );
  }

  static Future<int> deleteUserDua(Database db, int id) {
    return db.delete(
      tableName,
      where: "_id = ? AND origin = 'user'",
      whereArgs: [id],
    );
  }

  /// Applies a full remote catalog: upserts every catalog entry by its
  /// stable `remote_id` and removes remote rows that are no longer in the
  /// catalog. Rows with `origin = 'user'` are never touched.
  static Future<void> replaceRemoteDuas(
    Database db,
    List<DbDua> catalog,
    DateTime now,
  ) async {
    await db.transaction((txn) async {
      final existingMaps = await txn.query(
        tableName,
        where: "origin = 'remote'",
      );
      final existingByRemoteId = <String, Map<String, dynamic>>{};
      for (final map in existingMaps) {
        final remoteId = map['remote_id'];
        if (remoteId is String) existingByRemoteId[remoteId] = map;
      }

      final batch = txn.batch();
      final catalogIds = <String>{};

      for (final dua in catalog) {
        final remoteId = dua.remoteId;
        if (remoteId == null || remoteId.isEmpty) continue;
        catalogIds.add(remoteId);

        final existingCreatedRaw =
            existingByRemoteId[remoteId]?['created_at'];
        final stamped = dua.copyWith(
          origin: DuaOrigin.remote,
          updatedAt: now,
          // Keep the original insertion time across updates.
          createdAt: existingCreatedRaw is String
              ? (DateTime.tryParse(existingCreatedRaw) ?? now)
              : now,
        );
        final map = stamped.toMap()..remove('_id');

        if (existingByRemoteId.containsKey(remoteId)) {
          batch.update(
            tableName,
            map,
            where: "remote_id = ? AND origin = 'remote'",
            whereArgs: [remoteId],
          );
        } else {
          batch.insert(tableName, map);
        }
      }

      // Remote rows that disappeared from the catalog are removed. This
      // loop only ever sees `origin = 'remote'` rows.
      for (final remoteId in existingByRemoteId.keys) {
        if (!catalogIds.contains(remoteId)) {
          batch.delete(
            tableName,
            where: "remote_id = ? AND origin = 'remote'",
            whereArgs: [remoteId],
          );
        }
      }
      // Remote rows without a valid remote_id (should not happen) are wiped.
      batch.delete(
        tableName,
        where: "origin = 'remote' AND (remote_id IS NULL OR remote_id = '')",
      );

      await batch.commit(noResult: true);
    });
  }
}
