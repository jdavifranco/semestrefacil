import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

@injectable
class ImagePickerDataSource {
  /// Enough to read a whole board, at a fraction of the size the camera saves.
  static const _maxSide = 2560.0;
  static const _quality = 85;

  final ImagePicker _picker;

  ImagePickerDataSource(this._picker);

  /// Opens the phone's camera app. Returns the path of a temporary copy, or
  /// null when the student leaves without a photo.
  Future<String?> takePhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
    );
    return file?.path;
  }

  /// Opens the phone's photo picker, which only shares with the app what the
  /// student chooses. Returns the paths of temporary copies.
  Future<List<String>> pickPhotos() async {
    final files = await _picker.pickMultiImage(
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
    );
    return [for (final file in files) file.path];
  }

  /// What the student chose while Android had closed the app. It is only
  /// returned once.
  Future<List<String>> retrieveLostPhotos() async {
    final response = await _picker.retrieveLostData();
    return [for (final file in response.files ?? const <XFile>[]) file.path];
  }
}
