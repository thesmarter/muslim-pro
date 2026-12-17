import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:muslim/src/core/functions/print.dart';

/// Streaming file download with HTTP Range resume and retries.
///
/// If [target] already holds a partial download, the next attempt
/// sends `Range: bytes=<existing>-` and appends (servers answering
/// 200 instead of 206 restart cleanly; 416 means already complete).
/// Mid-stream failures (drop, idle timeout) retry from the current
/// on-disk offset with backoff, so a large pack (tens of MB on a
/// flaky connection) converges instead of restarting from zero.
class ResumableDownloader {
  const ResumableDownloader._();

  /// Downloads [url] into [target], resuming any partial file.
  ///
  /// [onProgress] reports (receivedBytes, totalBytes) where
  /// totalBytes is 0 while unknown. Returns the total file size.
  /// Throws after [maxAttempts] failed attempts.
  static Future<int> download({
    required String url,
    required File target,
    required void Function(int receivedBytes, int totalBytes) onProgress,
    int maxAttempts = 6,
    Duration connectTimeout = const Duration(seconds: 30),
    Duration chunkIdleTimeout = const Duration(seconds: 30),
  }) async {
    var attempt = 0;
    while (true) {
      attempt++;
      final client = http.Client();
      IOSink? sink;
      try {
        final existing = await target.exists() ? await target.length() : 0;
        final request = http.Request('GET', Uri.parse(url))
          ..followRedirects = true
          ..headers['User-Agent'] = 'Flutter/MuslimApp'
          ..headers['Accept-Encoding'] = 'identity';
        if (existing > 0) {
          request.headers['Range'] = 'bytes=$existing-';
        }

        final response = await client.send(request).timeout(connectTimeout);
        final status = response.statusCode;

        if (status == 416 && existing > 0) {
          // Range not satisfiable: already have the whole file
          // (Content-Range: bytes */total) or the offset is stale.
          final range = response.headers['content-range'] ?? '';
          final total = int.tryParse(range.split('/').last.trim()) ?? 0;
          if (total > 0 && existing >= total) {
            onProgress(total, total);
            return total;
          }
          // Stale offset — restart from zero on the next attempt.
          await target.delete();
          continue;
        }
        if (status != 200 && status != 206) {
          throw HttpException('HTTP $status downloading $url');
        }

        final resumed = status == 206 && existing > 0;
        var received = resumed ? existing : 0;
        var total = 0;
        if (status == 206) {
          final range = response.headers['content-range'] ?? '';
          total = int.tryParse(range.split('/').last.trim()) ?? 0;
          if (total == 0) {
            final len = response.contentLength ?? 0;
            total = len > 0 ? received + len : 0;
          }
        } else {
          total = response.contentLength ?? 0;
        }

        sink = target.openWrite(
          mode: resumed ? FileMode.append : FileMode.write,
        );
        if (!resumed) received = 0;
        onProgress(received, total);

        await for (final chunk in response.stream.timeout(chunkIdleTimeout)) {
          sink.add(chunk);
          received += chunk.length;
          onProgress(received, total);
        }
        await sink.flush();
        await sink.close();
        sink = null;

        final size = await target.length();
        if (total > 0 && size != total) {
          throw StateError('truncated download: $size/$total bytes');
        }
        return size;
      } catch (e) {
        hisnPrint('ResumableDownload: attempt $attempt failed for $url: $e');
        try {
          await sink?.close();
        } catch (_) {}
        if (attempt >= maxAttempts) rethrow;
        // Exponential backoff (2s, 4s, 8s, … capped at 30s). The partial
        // file stays on disk; the next attempt resumes from its size.
        final delay = Duration(
          seconds: attempt >= 5 ? 30 : (1 << attempt) * 1,
        );
        await Future<void>.delayed(delay);
      } finally {
        client.close();
      }
    }
  }
}
