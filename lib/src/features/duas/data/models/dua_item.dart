import 'package:equatable/equatable.dart';

/// Where a dua came from.
///
/// [remote] duas are the bundled/GitHub-synced default duas: they are owned
/// by the remote catalog, so a sync may update or remove them.
/// [user] duas are created by the user on this device: a sync must never
/// delete, reorder or otherwise touch them.
enum DuaOrigin {
  remote('remote'),
  user('user');

  DuaOrigin(this.storageValue);

  final String storageValue;

  static DuaOrigin fromStorageValue(String? value) =>
      value == DuaOrigin.user.storageValue ? DuaOrigin.user : DuaOrigin.remote;
}

/// Nature of a dua's source, as recorded in the catalog JSON (`sourceType`).
enum DuaSourceType {
  quran('Quran'),
  hadith('Hadith'),
  personal('PersonalDua');

  DuaSourceType(this.storageValue);

  final String storageValue;

  static DuaSourceType fromStorageValue(
    String? value, {
    DuaSourceType fallback = DuaSourceType.personal,
  }) {
    for (final type in values) {
      if (type.storageValue == value) return type;
    }
    return fallback;
  }
}

/// A single dua entry (default/catalog or user-created).
class DbDua extends Equatable {
  /// Local database id (null before insertion).
  final int? id;

  /// Stable id from the remote/bundled catalog (null for user duas).
  final String? remoteId;

  final String title;
  final String text;

  /// Category key, see `DuaCategory` (unknown keys are kept as-is so future
  /// remote categories still display).
  final String category;

  final String source;
  final String fadl;

  /// Hadith grading as recorded by the catalog, e.g. `صحيح`, `حسن`,
  /// `قرآن` (for Quran duas) or `ليس حديثًا نبويًا بهذا اللفظ` (personal
  /// supplications). Empty for user-created duas.
  final String hadithGrade;

  /// Hadith number(s) or surah/ayah reference, e.g. `البخاري 6306` or
  /// `الإسراء 24`. Empty when the catalog entry has none (null in JSON).
  final String referenceNumber;

  /// Quran vs hadith vs personal supplication.
  final DuaSourceType sourceType;

  final DuaOrigin origin;

  /// Position inside its own origin group. Remote sync only rewrites the
  /// remote group's order; user duas keep their order forever.
  final int sortOrder;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DbDua({
    this.id,
    this.remoteId,
    required this.title,
    required this.text,
    this.category = 'general',
    this.source = '',
    this.fadl = '',
    this.hadithGrade = '',
    this.referenceNumber = '',
    this.sourceType = DuaSourceType.personal,
    required this.origin,
    this.sortOrder = 0,
    this.createdAt,
    this.updatedAt,
  });

  bool get isUser => origin == DuaOrigin.user;
  bool get isRemote => origin == DuaOrigin.remote;

  /// Parses one entry of the remote/bundled catalog JSON. [order] is the
  /// entry index inside the catalog and becomes its remote [sortOrder].
  factory DbDua.fromCatalogJson(Map<String, dynamic> map, int order) {
    return DbDua(
      remoteId: map['id'] as String?,
      title: (map['title'] as String? ?? '').trim(),
      text: (map['text'] as String? ?? '').trim(),
      category: map['category'] as String? ?? 'general',
      source: map['source'] as String? ?? '',
      fadl: map['fadl'] as String? ?? '',
      hadithGrade: map['hadithGrade']?.toString() ?? '',
      referenceNumber: map['referenceNumber']?.toString() ?? '',
      sourceType: DuaSourceType.fromStorageValue(
        map['sourceType']?.toString(),
        fallback: DuaSourceType.hadith,
      ),
      origin: DuaOrigin.remote,
      sortOrder: order,
    );
  }

  factory DbDua.fromMap(Map<String, dynamic> map) {
    return DbDua(
      id: map['_id'] as int?,
      remoteId: map['remote_id'] as String?,
      title: map['title'] as String? ?? '',
      text: map['text'] as String? ?? '',
      category: map['category'] as String? ?? 'general',
      source: map['source'] as String? ?? '',
      fadl: map['fadl'] as String? ?? '',
      hadithGrade: map['hadith_grade'] as String? ?? '',
      referenceNumber: map['reference_number'] as String? ?? '',
      sourceType: DuaSourceType.fromStorageValue(
        map['source_type'] as String?,
      ),
      origin: DuaOrigin.fromStorageValue(map['origin'] as String?),
      sortOrder: (map['sort_order'] as int?) ?? 0,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? ''),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) '_id': id,
      'remote_id': remoteId,
      'title': title,
      'text': text,
      'category': category,
      'source': source,
      'fadl': fadl,
      'hadith_grade': hadithGrade,
      'reference_number': referenceNumber,
      'source_type': sourceType.storageValue,
      'origin': origin.storageValue,
      'sort_order': sortOrder,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Plain-text representation used by copy/share actions.
  String sharedText() {
    final sb = StringBuffer();
    if (title.isNotEmpty) sb.writeln(title);
    sb.writeln(text);
    if (source.isNotEmpty) sb.writeln('\n📚 المصدر: $source');
    if (fadl.isNotEmpty) sb.writeln('🏆 الفضل: $fadl');
    return sb.toString().trim();
  }

  DbDua copyWith({
    int? id,
    String? remoteId,
    String? title,
    String? text,
    String? category,
    String? source,
    String? fadl,
    String? hadithGrade,
    String? referenceNumber,
    DuaSourceType? sourceType,
    DuaOrigin? origin,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DbDua(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      title: title ?? this.title,
      text: text ?? this.text,
      category: category ?? this.category,
      source: source ?? this.source,
      fadl: fadl ?? this.fadl,
      hadithGrade: hadithGrade ?? this.hadithGrade,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      sourceType: sourceType ?? this.sourceType,
      origin: origin ?? this.origin,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    remoteId,
    title,
    text,
    category,
    source,
    fadl,
    hadithGrade,
    referenceNumber,
    sourceType,
    origin,
    sortOrder,
    createdAt,
    updatedAt,
  ];
}
