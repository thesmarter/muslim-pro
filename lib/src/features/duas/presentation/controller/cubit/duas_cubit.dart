import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';
import 'package:muslim/src/features/duas/data/repository/duas_repo.dart';

/// Which duas the list shows.
enum DuaOriginFilter { all, remote, user }

abstract class DuasState extends Equatable {
  const DuasState();

  @override
  List<Object?> get props => [];
}

class DuasLoadingState extends DuasState {
  const DuasLoadingState();
}

class DuasLoadedState extends DuasState {
  /// All locally stored duas (remote defaults + user), unfiltered.
  final List<DbDua> duas;

  final DuaOriginFilter originFilter;

  /// Selected category storage key, null = all categories.
  final String? categoryKey;

  final String query;

  /// True while a remote sync check is running.
  final bool isSyncing;

  const DuasLoadedState({
    required this.duas,
    this.originFilter = DuaOriginFilter.all,
    this.categoryKey,
    this.query = '',
    this.isSyncing = false,
  });

  /// Category keys present in the current origin-filtered duas, in order of
  /// first appearance.
  List<String> get availableCategories {
    final seen = <String>[];
    for (final dua in _originFiltered) {
      if (!seen.contains(dua.category)) seen.add(dua.category);
    }
    return seen;
  }

  List<DbDua> get _originFiltered => switch (originFilter) {
    DuaOriginFilter.all => duas,
    DuaOriginFilter.remote => duas.where((d) => d.isRemote).toList(),
    DuaOriginFilter.user => duas.where((d) => d.isUser).toList(),
  };

  /// Duas visible after origin + category + search filters.
  List<DbDua> get visibleDuas {
    final q = query.trim();
    return _originFiltered.where((dua) {
      if (categoryKey != null && dua.category != categoryKey) return false;
      if (q.isNotEmpty &&
          !dua.title.contains(q) &&
          !dua.text.contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  bool get hasUserDuas => duas.any((d) => d.isUser);

  DuasLoadedState copyWith({
    List<DbDua>? duas,
    DuaOriginFilter? originFilter,
    String? categoryKey,
    bool clearCategory = false,
    String? query,
    bool? isSyncing,
  }) {
    return DuasLoadedState(
      duas: duas ?? this.duas,
      originFilter: originFilter ?? this.originFilter,
      categoryKey: clearCategory ? null : (categoryKey ?? this.categoryKey),
      query: query ?? this.query,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }

  @override
  List<Object?> get props =>
      [duas, originFilter, categoryKey, query, isSyncing];
}

class DuasCubit extends Cubit<DuasState> {
  final DuasRepo _repo;

  DuasCubit(this._repo) : super(const DuasLoadingState());

  /// Loads local data immediately (offline-first), then quietly checks the
  /// remote catalog in the background and refreshes if it changed.
  Future<void> load() async {
    emit(const DuasLoadingState());
    final duas = await _repo.loadAll();
    if (isClosed) return;
    emit(DuasLoadedState(duas: duas, isSyncing: true));

    unawaited(_syncInBackground());
  }

  Future<void> _syncInBackground() async {
    final updated = await _repo.syncFromRemote();
    if (isClosed) return;
    final current = state;
    if (current is! DuasLoadedState) return;
    if (updated) {
      emit(current.copyWith(duas: await _repo.reload(), isSyncing: false));
    } else {
      emit(current.copyWith(isSyncing: false));
    }
  }

  /// Pull-to-refresh: forces a remote check. Returns true when the default
  /// catalog was updated (user duas are never affected by a sync).
  Future<bool> refresh() async {
    final current = state;
    if (current is DuasLoadedState) {
      emit(current.copyWith(isSyncing: true));
    }
    final updated = await _repo.syncFromRemote(force: true);
    if (isClosed) return updated;
    final after = state;
    if (after is DuasLoadedState) {
      emit(
        after.copyWith(
          duas: updated ? await _repo.reload() : after.duas,
          isSyncing: false,
        ),
      );
    }
    return updated;
  }

  void setOriginFilter(DuaOriginFilter filter) {
    final current = state;
    if (current is! DuasLoadedState) return;
    // A category chosen under another origin may not exist here.
    emit(current.copyWith(originFilter: filter, clearCategory: true));
  }

  void setCategory(String? categoryKey) {
    final current = state;
    if (current is! DuasLoadedState) return;
    emit(
      categoryKey == null
          ? current.copyWith(clearCategory: true)
          : current.copyWith(categoryKey: categoryKey),
    );
  }

  void setQuery(String query) {
    final current = state;
    if (current is! DuasLoadedState) return;
    emit(current.copyWith(query: query));
  }

  Future<DbDua> addUserDua({
    required String title,
    required String text,
    required String category,
  }) async {
    final created = await _repo.addUserDua(
      title: title,
      text: text,
      category: category,
    );
    await _reloadKeepingFilters();
    return created;
  }

  Future<void> updateUserDua(DbDua dua) async {
    await _repo.updateUserDua(dua);
    await _reloadKeepingFilters();
  }

  Future<void> deleteUserDua(int id) async {
    await _repo.deleteUserDua(id);
    await _reloadKeepingFilters();
  }

  Future<void> _reloadKeepingFilters() async {
    if (isClosed) return;
    final current = state;
    if (current is! DuasLoadedState) return;
    emit(current.copyWith(duas: await _repo.reload()));
  }
}
