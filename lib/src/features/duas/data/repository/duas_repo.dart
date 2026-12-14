import 'dart:async';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/core/values/constant.dart';
import 'package:muslim/src/features/duas/data/models/dua_catalog.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';
import 'package:muslim/src/features/duas/data/repository/duas_database_helper.dart';
import 'package:muslim/src/features/home/data/repository/data_database_helper.dart';
import 'package:muslim/src/features/settings/data/repository/app_settings_repo.dart';
import 'package:sqflite/sqflite.dart';

/// Single source of truth for duas.
///
/// - Default (remote) duas come from a bundled JSON seed on first launch
///   and are then kept up to date from [kDuasRemoteUrl] (the project's
///   GitHub repo) whenever the remote `version` is newer. Everything works
///   fully offline; a failed/absent network simply keeps the local catalog.
/// - User duas are stored locally only and are **never** touched by a sync:
///   [DuasDatabaseHelper.replaceRemoteDuas] rewrites `origin = 'remote'`
///   rows exclusively, preserving user ids, order and timestamps.
class DuasRepo {
  final UserDataDBHelper _userDataDBHelper;
  final AppSettingsRepo _appSettingsRepo;
  final http.Client _httpClient;

  /// Loads the bundled catalog JSON. Injectable for tests.
  final Future<String> Function() _loadBundledCatalog;

  static const Duration _syncMinInterval = Duration(hours: 24);
  static const Duration _httpTimeout = Duration(seconds: 10);

  DuasRepo(
    this._userDataDBHelper,
    this._appSettingsRepo, {
    http.Client? httpClient,
    Future<String> Function()? loadBundledCatalog,
  }) : _httpClient = httpClient ?? http.Client(),
       _loadBundledCatalog =
           loadBundledCatalog ??
           (() => rootBundle.loadString(kDuasBundledAsset));

  Future<List<DbDua>> _allDuas() async {
    final db = await _userDataDBHelper.database;
    return await DuasDatabaseHelper.getAllDuas(db);
  }

  /// Seeds the bundled default catalog on first launch (when no remote
  /// duas exist yet) and returns everything stored locally.
  Future<List<DbDua>> loadAll() async {
    final db = await _userDataDBHelper.database;
    final remoteCount = await DuasDatabaseHelper.countDuas(
      db,
      DuaOrigin.remote,
    );
    if (remoteCount == 0) {
      await _seedBundledCatalog(db);
    }
    return await DuasDatabaseHelper.getAllDuas(db);
  }

  Future<void> _seedBundledCatalog(Database db) async {
    try {
      final raw = await _loadBundledCatalog();
      final catalog = DuaCatalog.fromJsonString(raw);
      if (catalog.duas.isEmpty) return;
      await DuasDatabaseHelper.replaceRemoteDuas(
        db,
        catalog.duas,
        DateTime.now(),
      );
      await _appSettingsRepo.changeDuasCatalogVersion(
        value: catalog.version,
      );
    } catch (e) {
      hisnPrint('DuasRepo: failed to seed bundled catalog: $e');
    }
  }

  /// Checks the remote catalog and applies it when newer.
  ///
  /// Returns `true` when local default duas were actually updated.
  /// Silent/throttled by default: skipped when the last successful sync was
  /// less than [_syncMinInterval] ago, unless [force] is set (pull-to-
  /// refresh). Any network/parse failure keeps the local data untouched.
  Future<bool> syncFromRemote({bool force = false}) async {
    if (!force) {
      final lastSync = _appSettingsRepo.duasLastSyncAt;
      if (lastSync != null &&
          DateTime.now().difference(lastSync) < _syncMinInterval) {
        return false;
      }
    }

    try {
      final response = await _httpClient
          .get(Uri.parse(kDuasRemoteUrl))
          .timeout(_httpTimeout);
      if (response.statusCode != 200) return false;

      final catalog = DuaCatalog.fromJsonString(response.body);
      if (catalog.duas.isEmpty ||
          compareDuaCatalogVersions(catalog.version, DuaCatalog.emptyVersion) <=
              0) {
        return false;
      }
      if (compareDuaCatalogVersions(
            catalog.version,
            _appSettingsRepo.duasCatalogVersion,
          ) <=
          0) {
        // Already up to date — still record the check time for throttling.
        await _appSettingsRepo.changeDuasLastSyncAt(value: DateTime.now());
        return false;
      }

      final db = await _userDataDBHelper.database;
      await DuasDatabaseHelper.replaceRemoteDuas(
        db,
        catalog.duas,
        DateTime.now(),
      );
      await _appSettingsRepo.changeDuasCatalogVersion(value: catalog.version);
      await _appSettingsRepo.changeDuasLastSyncAt(value: DateTime.now());
      return true;
    } catch (e) {
      hisnPrint('DuasRepo: remote sync skipped: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // User duas CRUD (remote/default duas are read-only from the UI)
  // ---------------------------------------------------------------------------

  Future<DbDua> addUserDua({
    required String title,
    required String text,
    required String category,
  }) async {
    final db = await _userDataDBHelper.database;
    final now = DateTime.now();
    final nextOrder =
        await DuasDatabaseHelper.maxUserSortOrder(db) + 1;
    final dua = DbDua(
      title: title.trim(),
      text: text.trim(),
      category: category,
      origin: DuaOrigin.user,
      sortOrder: nextOrder,
      createdAt: now,
      updatedAt: now,
    );
    final id = await DuasDatabaseHelper.insertUserDua(db, dua);
    return dua.copyWith(id: id);
  }

  Future<void> updateUserDua(DbDua dua) async {
    if (!dua.isUser) return;
    final db = await _userDataDBHelper.database;
    await DuasDatabaseHelper.updateUserDua(
      db,
      dua.copyWith(updatedAt: DateTime.now()),
    );
  }

  Future<void> deleteUserDua(int id) async {
    final db = await _userDataDBHelper.database;
    await DuasDatabaseHelper.deleteUserDua(db, id);
  }

  /// Convenience re-read used after a sync so callers always see the
  /// post-sync state (user duas included, untouched).
  Future<List<DbDua>> reload() => _allDuas();
}
