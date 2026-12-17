/// Posts a system notification when a background pack download
/// finishes (wired in DI to the local-notification manager).
typedef PackFinishedNotifier = Future<void> Function({
  required String title,
  required String body,
  required bool success,
});

/// Persisted, observable state of a large downloadable pack
/// (Mushaf fonts ZIP, azkar audio ZIP).
///
/// Written to a small JSON sidecar next to the pack so an interrupted
/// download (app killed, network drop) resumes where it left off and
/// the Downloads screen can show the exact state on the next launch.
enum PackDownloadPhase {
  /// Nothing downloaded (or fully reset).
  idle,

  /// Bytes are flowing (resumable — see `receivedBytes`).
  downloading,

  /// ZIP fully downloaded; entries are being extracted/seeded.
  extracting,

  /// Pack fully downloaded and extracted.
  done,

  /// Last attempt failed; tapping download retries (resuming bytes).
  failed,
}

class PackDownloadStatus {
  const PackDownloadStatus({
    required this.phase,
    this.receivedBytes = 0,
    this.totalBytes = 0,
    this.extractedEntries = 0,
    this.totalEntries = 0,
    this.fraction,
    this.error,
  });

  const PackDownloadStatus.idle()
    : phase = PackDownloadPhase.idle,
      receivedBytes = 0,
      totalBytes = 0,
      extractedEntries = 0,
      totalEntries = 0,
      fraction = null,
      error = null;

  const PackDownloadStatus.done()
    : phase = PackDownloadPhase.done,
      receivedBytes = 0,
      totalBytes = 0,
      extractedEntries = 0,
      totalEntries = 0,
      fraction = 1.0,
      error = null;

  final PackDownloadPhase phase;

  /// Bytes on disk for the pack file (resume offset).
  final int receivedBytes;

  /// Expected pack size in bytes (0 when unknown yet).
  final int totalBytes;

  /// Extract phase counters.
  final int extractedEntries;
  final int totalEntries;

  /// Explicit 0.0..1.0 override (e.g. per-page seeding shortcut where
  /// byte counts don't apply).
  final double? fraction;

  final String? error;

  /// Combined 0.0..1.0 progress for indicators.
  double get progress {
    final explicit = fraction;
    if (explicit != null) return explicit.clamp(0.0, 1.0);
    return switch (phase) {
      PackDownloadPhase.downloading =>
        totalBytes > 0 ? (receivedBytes / totalBytes).clamp(0.0, 1.0) : 0.0,
      PackDownloadPhase.extracting =>
        totalEntries > 0 ? (extractedEntries / totalEntries).clamp(0.0, 1.0) : 0.0,
      PackDownloadPhase.done => 1.0,
      _ => 0.0,
    };
  }

  bool get isActive =>
      phase == PackDownloadPhase.downloading || phase == PackDownloadPhase.extracting;

  PackDownloadStatus copyWith({
    PackDownloadPhase? phase,
    int? receivedBytes,
    int? totalBytes,
    int? extractedEntries,
    int? totalEntries,
    double? fraction,
    String? error,
    bool clearFraction = false,
  }) {
    return PackDownloadStatus(
      phase: phase ?? this.phase,
      receivedBytes: receivedBytes ?? this.receivedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      extractedEntries: extractedEntries ?? this.extractedEntries,
      totalEntries: totalEntries ?? this.totalEntries,
      fraction: clearFraction ? null : (fraction ?? this.fraction),
      error: error ?? this.error,
    );
  }

  Map<String, dynamic> toJson() => {
    'phase': phase.name,
    'receivedBytes': receivedBytes,
    'totalBytes': totalBytes,
    'extractedEntries': extractedEntries,
    'totalEntries': totalEntries,
    'fraction': fraction,
    'error': error,
  };

  factory PackDownloadStatus.fromJson(Map<String, dynamic> json) {
    final phaseName = json['phase'] as String? ?? 'idle';
    final phase = PackDownloadPhase.values.firstWhere(
      (p) => p.name == phaseName,
      orElse: () => PackDownloadPhase.idle,
    );
    return PackDownloadStatus(
      phase: phase,
      receivedBytes: (json['receivedBytes'] as num?)?.toInt() ?? 0,
      totalBytes: (json['totalBytes'] as num?)?.toInt() ?? 0,
      extractedEntries: (json['extractedEntries'] as num?)?.toInt() ?? 0,
      totalEntries: (json['totalEntries'] as num?)?.toInt() ?? 0,
      fraction: (json['fraction'] as num?)?.toDouble(),
      error: json['error'] as String?,
    );
  }
}
