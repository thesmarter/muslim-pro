import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:muslim/src/core/extensions/extension_platform.dart';
import 'package:muslim/src/core/functions/print.dart';
import 'package:muslim/src/features/alarms_manager/data/repository/alarm_database_helper.dart';
import 'package:muslim/src/features/fake_hadith/data/repository/fake_hadith_database_helper.dart';
import 'package:muslim/src/features/home/data/repository/data_database_helper.dart';
import 'package:muslim/src/features/tally/data/repository/tally_database_helper.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

class BackupRestoreRepo {
  final UserDataDBHelper userDataDBHelper;
  final TallyDatabaseHelper tallyDatabaseHelper;
  final AlarmDatabaseHelper alarmDatabaseHelper;
  final FakeHadithDBHelper fakeHadithDBHelper;
  final GetStorage box;

  BackupRestoreRepo({
    required this.userDataDBHelper,
    required this.tallyDatabaseHelper,
    required this.alarmDatabaseHelper,
    required this.fakeHadithDBHelper,
    required this.box,
  });

  Future<List<String>> _getDbPaths() async {
    final List<String> paths = [];
    paths.add(await userDataDBHelper.getDbPath());
    paths.add(await tallyDatabaseHelper.getDbPath());
    paths.add(await alarmDatabaseHelper.getDbPath());

    late final String fakeHadithPath;
    if (PlatformExtension.isDesktop) {
      final dbPath = (await getApplicationSupportDirectory()).path;
      fakeHadithPath = join(dbPath, FakeHadithDBHelper.dbName);
    } else {
      final dbPath = await getDatabasesPath();
      fakeHadithPath = join(dbPath, FakeHadithDBHelper.dbName);
    }
    paths.add(fakeHadithPath);
    return paths;
  }

  Future<bool> exportData() async {
    try {
      final archive = Archive();

      // Gather GetStorage preferences
      final keys = box.getKeys<Iterable<String>>();
      final Map<String, dynamic> prefsMap = {};
      for (final key in keys) {
        prefsMap[key] = box.read(key);
      }
      final prefsJson = jsonEncode(prefsMap);
      final prefsBytes = utf8.encode(prefsJson);

      archive.addFile(ArchiveFile('preferences.json', prefsBytes.length, prefsBytes));

      // Quran library bookmarks live in the library's own (default)
      // GetStorage container under the `bookmarks` key. On desktop the app
      // box is a different container, so export them explicitly; on mobile
      // they are already inside preferences.json and this is a harmless
      // duplicate that import de-duplicates by simply rewriting the key.
      try {
        final quranBookmarks = GetStorage().read('bookmarks');
        if (quranBookmarks != null) {
          final bookmarksBytes = utf8.encode(jsonEncode(quranBookmarks));
          archive.addFile(
            ArchiveFile('quran_bookmarks.json', bookmarksBytes.length, bookmarksBytes),
          );
        }
      } catch (e) {
        hisnPrint("Quran bookmarks export skipped: $e");
      }

      // Gather Databases
      final dbPaths = await _getDbPaths();
      for (final path in dbPaths) {
        if (kIsWeb) {
          // Databases live in IndexedDB on web — read via the factory.
          try {
            final bytes = await databaseFactory.readDatabaseBytes(path);
            archive.addFile(ArchiveFile(basename(path), bytes.length, bytes));
          } catch (e) {
            hisnPrint("Backup: skipping $path: $e");
          }
          continue;
        }
        final file = File(path);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          archive.addFile(ArchiveFile(basename(path), bytes.length, bytes));
        }
      }

      final zipBytes = ZipEncoder().encode(archive);
      if (zipBytes.isEmpty) return false;

      if (kIsWeb || PlatformExtension.isDesktop) {
        final now = DateTime.now();
        final timestamp =
            '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
        final defaultFileName = 'muslim_backup_$timestamp.hisn';

        final result = await FilePicker.saveFile(
          dialogTitle: 'Save Backup',
          fileName: defaultFileName,
          bytes: zipBytes as Uint8List,
          darwinOptions: const DarwinOptions(saveExtensions: ['hisn']),
          windowsOptions: const WindowsOptions(saveExtensions: ['hisn']),
          linuxOptions: const LinuxOptions(saveExtensions: ['hisn']),
        );
        return result != null;
      } else {
        final now = DateTime.now();
        final timestamp =
            '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
        final defaultFileName = 'muslim_backup_$timestamp.hisn';

        final tempDir = await getTemporaryDirectory();
        final tempFile = File(join(tempDir.path, defaultFileName));
        await tempFile.writeAsBytes(zipBytes);

        final result = await SharePlus.instance.share(
          ShareParams(
            files: [XFile(tempFile.path, mimeType: 'application/octet-stream')],
            subject: 'Hisn Elmoslem Backup - $timestamp',
          ),
        );

        return result.status == ShareResultStatus.success ||
            result.status == ShareResultStatus.dismissed;
      }
    } catch (e) {
      hisnPrint("Export failed: $e");
      return false;
    }
  }

  Future<bool> importData() async {
    try {
      final result = await FilePicker.pickFiles();

      if (result.isEmpty) return false;

      final picked = result.first;
      // Web picks have no path: read through the platform interface.
      // Native picks carry a path, read from disk as before.
      final List<int>? bytes = kIsWeb
          ? await picked.readAsBytes()
          : (picked.path != null ? await File(picked.path!).readAsBytes() : null);
      if (bytes == null) return false;

      final archive = ZipDecoder().decodeBytes(bytes);

      // Close all DB connections before overriding files
      await userDataDBHelper.close();
      await tallyDatabaseHelper.close();
      await alarmDatabaseHelper.close();
      await fakeHadithDBHelper.close();

      for (final file in archive) {
        if (file.isFile) {
          final data = file.content as List<int>;
          final fileName = file.name;

          if (fileName == 'quran_bookmarks.json') {
            try {
              final decoded = jsonDecode(utf8.decode(data));
              await GetStorage().write('bookmarks', decoded);
            } catch (e) {
              hisnPrint("Quran bookmarks restore skipped: $e");
            }
          } else if (fileName == 'preferences.json') {
            final jsonStr = utf8.decode(data);
            final Map<String, dynamic> prefsMap = jsonDecode(jsonStr) as Map<String, dynamic>;
            for (final entry in prefsMap.entries) {
              await box.write(entry.key, entry.value);
            }
          } else if (fileName.endsWith('.db')) {
            // Find which path it belongs to
            final dbPaths = await _getDbPaths();
            final targetPath = dbPaths.firstWhere(
              (path) => basename(path) == fileName,
              orElse: () => '',
            );

            if (targetPath.isNotEmpty) {
              if (kIsWeb) {
                await databaseFactory.writeDatabaseBytes(
                  targetPath,
                  Uint8List.fromList(data),
                );
              } else {
                final targetFile = File(targetPath);
                await targetFile.writeAsBytes(data, flush: true);
              }
            }
          }
        }
      }

      return true;
    } catch (e) {
      hisnPrint("Import failed: $e");
      return false;
    }
  }
}
