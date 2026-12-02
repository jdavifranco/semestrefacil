import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';

typedef PickedFile = ({String name, String path, int sizeInBytes});

@injectable
class FilePickerDataSource {
  /// Opens the system picker showing PDFs only. Returns null when the student
  /// leaves it without choosing a file.
  Future<PickedFile?> pickPdf() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (file == null) return null;

    // The picker copies the file into the app's own storage, so it has a path
    // even when it comes from the cloud or another app.
    final path = file.path;
    if (path == null) throw StateError('The picked file has no local path.');
    final size = file.lengthSync() ?? await file.length() ?? 0;
    return (name: file.name, path: path, sizeInBytes: size);
  }
}
