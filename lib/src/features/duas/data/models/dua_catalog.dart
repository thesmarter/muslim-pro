import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:muslim/src/features/duas/data/models/dua_item.dart';

/// The JSON catalog format shared by the bundled asset
/// (`assets/duas/default_duas.json`) and the remote GitHub file
/// (`duas/default_duas.json` in the repo root):
///
/// ```json
/// {
///   "version": 1.1,
///   "updatedAt": "2026-12-14",
///   "duas": [
///     {"id": "dua-x", "title": "...", "text": "...",
///      "category": "general", "source": "...", "fadl": "...",
///      "hadithGrade": "صحيح", "referenceNumber": "البخاري 6306",
///      "sourceType": "Hadith"}
///   ]
/// }
/// ```
///
/// `version` may be a number (`1`, `1.1`) or a string (`"1.1"`); it is
/// normalized to a dotted-numeric string and compared segment-wise with
/// [compareDuaCatalogVersions], so `1.1 > 1` and `1.10 > 1.9`.
class DuaCatalog extends Equatable {
  final String version;
  final String? updatedAt;
  final List<DbDua> duas;

  const DuaCatalog({
    required this.version,
    this.updatedAt,
    required this.duas,
  });

  static const String emptyVersion = '0';

  /// Normalizes a JSON version value (num or String) to dotted segments.
  static String normalizeVersion(Object? raw) {
    if (raw == null) return emptyVersion;
    final text = raw.toString().trim();
    return text.isEmpty ? emptyVersion : text;
  }

  factory DuaCatalog.fromJson(Map<String, dynamic> json) {
    final rawList = (json['duas'] as List?) ?? const [];
    final duas = <DbDua>[];
    for (var i = 0; i < rawList.length; i++) {
      final item = rawList[i];
      if (item is! Map) continue;
      final dua = DbDua.fromCatalogJson(
        Map<String, dynamic>.from(item),
        i,
      );
      // Entries without a stable id or without content cannot be synced
      // safely; skip them instead of failing the whole catalog.
      if (dua.remoteId == null || dua.remoteId!.isEmpty) continue;
      if (dua.title.isEmpty || dua.text.isEmpty) continue;
      duas.add(dua);
    }
    return DuaCatalog(
      version: normalizeVersion(json['version']),
      updatedAt: json['updatedAt']?.toString(),
      duas: duas,
    );
  }

  factory DuaCatalog.fromJsonString(String source) =>
      DuaCatalog.fromJson(jsonDecode(source) as Map<String, dynamic>);

  @override
  List<Object?> get props => [version, updatedAt, duas];
}

/// Compares two dotted catalog versions segment-wise (numeric segments,
/// missing segments count as 0). Returns negative/zero/positive like
/// `Comparable.compareTo`.
int compareDuaCatalogVersions(String a, String b) {
  List<int> segments(String version) => version
      .split('.')
      .map((part) => int.tryParse(part.trim()) ?? 0)
      .toList();

  final left = segments(a);
  final right = segments(b);
  final length = left.length > right.length ? left.length : right.length;
  for (var i = 0; i < length; i++) {
    final l = i < left.length ? left[i] : 0;
    final r = i < right.length ? right[i] : 0;
    if (l != r) return l.compareTo(r);
  }
  return 0;
}
