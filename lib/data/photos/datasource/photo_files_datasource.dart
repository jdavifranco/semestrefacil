import 'dart:io';

import 'package:exif/exif.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The images themselves, in a folder only the app can see.
@injectable
class PhotoFilesDataSource {
  /// Left out of Android's backup, in `res/xml`: keep the names in step.
  static const _folderName = 'photos';

  final Future<Directory> Function() _documents;

  PhotoFilesDataSource({
    @ignoreParam this._documents = getApplicationDocumentsDirectory,
  });

  Future<String> getFolder() async =>
      p.join((await _documents()).path, _folderName);

  /// Moves the temporary file at [path] to the folder, as [fileName].
  Future<void> save(String path, String fileName) async {
    final folder = await getFolder();
    await Directory(folder).create(recursive: true);
    final file = File(path);
    // Copied, since a rename fails between two storage volumes.
    await file.copy(p.join(folder, fileName));
    await _deleteFile(file);
  }

  Future<void> delete(Iterable<String> fileNames) async {
    final folder = await getFolder();
    for (final fileName in fileNames) {
      await _deleteFile(File(p.join(folder, fileName)));
    }
  }

  /// When the photo was taken, by its EXIF data. Null when it doesn't say.
  Future<DateTime?> readDate(String path) async {
    try {
      final tags = await readExifFromFile(File(path), details: false);
      final tag = tags['EXIF DateTimeOriginal'] ?? tags['Image DateTime'];
      final match = RegExp(r'^(\d{4}):(\d{2}):(\d{2})')
          .firstMatch(tag?.printable ?? '');
      if (match == null) return null;
      return DateTime.tryParse('${match[1]}-${match[2]}-${match[3]}');
    } catch (_) {
      // Damaged or unusual data only costs the date, never the photo.
      return null;
    }
  }

  /// A file that can't be deleted only takes space: nothing shows it anymore.
  Future<void> _deleteFile(File file) async {
    try {
      await file.delete();
    } on FileSystemException {
      return;
    }
  }
}
