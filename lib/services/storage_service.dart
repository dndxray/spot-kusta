import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class StorageServiceException implements Exception {
  final String message;
  const StorageServiceException(this.message);

  @override
  String toString() => message;
}

class StorageService {
  static const _folderName = 'skin_photos';

  Future<Directory> _photosDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(appDir.path, _folderName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String> savePhoto(String sourcePath) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw StorageServiceException(
        'File sumber tidak ditemukan: $sourcePath',
      );
    }

    final dir = await _photosDir();
    final ext = p.extension(sourcePath).isNotEmpty
        ? p.extension(sourcePath)
        : '.jpg';
    final fileName = 'scan_${DateTime.now().millisecondsSinceEpoch}$ext';
    final destPath = p.join(dir.path, fileName);

    try {
      final savedFile = await sourceFile.copy(destPath);
      return savedFile.path;
    } catch (e) {
      throw StorageServiceException('Gagal menyimpan foto: $e');
    }
  }

  Future<bool> exists(String path) => File(path).exists();

  Future<void> deletePhoto(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
  Future<void> cleanupOrphanedPhotos({
    required List<String> keepPaths,
    Duration maxAge = const Duration(days: 30),
  }) async {
    final dir = await _photosDir();
    if (!await dir.exists()) return;

    final cutoff = DateTime.now().subtract(maxAge);
    final keepSet = keepPaths.toSet();

    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      if (keepSet.contains(entity.path)) continue;

      final modified = await entity.lastModified();
      if (modified.isBefore(cutoff)) {
        await entity.delete();
      }
    }
  }
  Future<int> totalStorageUsed() async {
    final dir = await _photosDir();
    if (!await dir.exists()) return 0;

    var total = 0;
    await for (final entity in dir.list()) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }
}