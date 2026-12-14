import 'package:flutter/widgets.dart';
import 'package:muslim/generated/lang/app_localizations.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';

/// Known dua categories. The [storageKey] is what is persisted in the
/// database and in the remote JSON catalog; unknown keys (e.g. a category
/// added remotely before an app update) fall back to [general] for picking,
/// but keep their raw key for display.
enum DuaCategory {
  general('general'),
  anxiety('anxiety'),
  provision('provision'),
  health('health'),
  travel('travel'),
  parents('parents'),
  forgiveness('forgiveness');

  DuaCategory(this.storageKey);

  final String storageKey;

  static DuaCategory fromStorageKey(String? key) {
    for (final category in values) {
      if (category.storageKey == key) return category;
    }
    return DuaCategory.general;
  }

  String localizedName(BuildContext context) {
    final s = S.of(context);
    return switch (this) {
      DuaCategory.general => s.duaCategoryGeneral,
      DuaCategory.anxiety => s.duaCategoryAnxiety,
      DuaCategory.provision => s.duaCategoryProvision,
      DuaCategory.health => s.duaCategoryHealth,
      DuaCategory.travel => s.duaCategoryTravel,
      DuaCategory.parents => s.duaCategoryParents,
      DuaCategory.forgiveness => s.duaCategoryForgiveness,
    };
  }
}

/// Localized display name for a dua's source type (Quran/Hadith/Personal).
String duaSourceTypeLabel(BuildContext context, DuaSourceType type) {
  final s = S.of(context);
  return switch (type) {
    DuaSourceType.quran => s.duaSourceTypeQuran,
    DuaSourceType.hadith => s.duaSourceTypeHadith,
    DuaSourceType.personal => s.duaSourceTypePersonal,
  };
}

/// Localized display name for any stored category key, including unknown
/// (future remote) keys which are shown as-is.
String duaCategoryLabel(BuildContext context, String key) {
  for (final category in DuaCategory.values) {
    if (category.storageKey == key) return category.localizedName(context);
  }
  return key;
}
