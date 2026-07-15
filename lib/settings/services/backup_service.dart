import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

class BackupService {
  static const String _backupFileName = 'focus_backup.zip';
  static const String _dbFileName = 'focus.db';
  static const String _photosDirName = 'photos';

  Future<void> createBackup() async {
    try {
      final encoder = ZipFileEncoder();
      final tempDir = await getTemporaryDirectory();
      final backupPath = p.join(tempDir.path, _backupFileName);

      // Initialize zip
      encoder.create(backupPath);

      // 1. Add Database
      final dbFolder = await getDatabasesPath();
      final dbPath = p.join(dbFolder, _dbFileName);
      final dbFile = File(dbPath);

      if (await dbFile.exists()) {
        await encoder.addFile(dbFile);
        // Also try to add -wal and -shm files if they exist (for WAL mode)
        final dbWal = File('$dbPath-wal');
        if (await dbWal.exists()) await encoder.addFile(dbWal);

        final dbShm = File('$dbPath-shm');
        if (await dbShm.exists()) await encoder.addFile(dbShm);
      }

      // 2. Add Photos
      final appDocDir = await getApplicationDocumentsDirectory();
      final photosDir = Directory(p.join(appDocDir.path, _photosDirName));

      if (await photosDir.exists()) {
        await encoder.addDirectory(photosDir);
      }

      encoder.close();

      // 3. Share the file
      await Share.shareXFiles([
        XFile(backupPath),
      ], text: 'Focus App Backup');
    } catch (e) {
      debugPrint('Backup error: $e');
      rethrow;
    }
  }

  Future<bool> restoreBackup() async {
    try {
      // 1. Pick file
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['zip'],
      );

      if (result == null || result.files.single.path == null) {
        return false;
      }

      final backupPath = result.files.single.path!;
      final tempDir = await getTemporaryDirectory();
      final restoreDir = Directory(
        p.join(
          tempDir.path,
          'restore_temp_${DateTime.now().millisecondsSinceEpoch}',
        ),
      );

      if (await restoreDir.exists()) {
        await restoreDir.delete(recursive: true);
      }
      await restoreDir.create();

      // 2. Extract zip to temp directory (streamed, memory efficient)
      await extractFileToDisk(backupPath, restoreDir.path);

      // Paths
      final dbFolder = await getDatabasesPath();
      final appDocDir = await getApplicationDocumentsDirectory();

      // 3. Move files
      // Restore DB
      // Check for DB file in root or nested
      // The backup structure is:
      // root/
      //   focus.db
      //   focus.db-wal (optional)
      //   focus.db-shm (optional)
      //   photos/
      //     ...

      final restoredDbFile = File(p.join(restoreDir.path, _dbFileName));
      if (await restoredDbFile.exists()) {
        final targetPath = p.join(dbFolder, _dbFileName);
        final targetFile = File(targetPath);

        // Close DB connection if possible/needed (not implemented here but recommended)

        if (await targetFile.exists()) {
          try {
            await targetFile.delete();
          } catch (_) {}
        }
        await restoredDbFile.copy(targetPath);

        // WAL files
        final walFile = File('${restoredDbFile.path}-wal');
        if (await walFile.exists()) {
          await walFile.copy('$targetPath-wal');
        }
        final shmFile = File('${restoredDbFile.path}-shm');
        if (await shmFile.exists()) {
          await shmFile.copy('$targetPath-shm');
        }
      }

      // Restore Photos
      final restoredPhotosDir = Directory(
        p.join(restoreDir.path, _photosDirName),
      );
      if (await restoredPhotosDir.exists()) {
        final targetPhotosDir = Directory(
          p.join(appDocDir.path, _photosDirName),
        );
        if (!await targetPhotosDir.exists()) {
          await targetPhotosDir.create(recursive: true);
        }

        // Copy recursively
        await _copyDirectory(restoredPhotosDir, targetPhotosDir);
      }

      // Cleanup
      await restoreDir.delete(recursive: true);

      return true;
    } catch (e) {
      debugPrint('Restore error: $e');
      rethrow;
    }
  }

  Future<void> _copyDirectory(Directory source, Directory destination) async {
    await for (final entity in source.list(recursive: false)) {
      if (entity is Directory) {
        final newDirectory = Directory(
          p.join(destination.absolute.path, p.basename(entity.path)),
        );
        await newDirectory.create();
        await _copyDirectory(entity.absolute, newDirectory);
      } else if (entity is File) {
        await entity.copy(p.join(destination.path, p.basename(entity.path)));
      }
    }
  }
}
