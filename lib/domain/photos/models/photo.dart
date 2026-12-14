/// A photo kept in the folder of a discipline, as of the board or a handout.
class Photo {
  final String id;
  final String disciplineId;

  /// Where the image is on this device.
  final String path;

  /// The day it belongs to. Only the day matters, never the time.
  final DateTime date;

  const Photo({
    required this.id,
    required this.disciplineId,
    required this.path,
    required this.date,
  });
}

enum PhotoSource { camera, gallery }

/// The outcome of adding photos to a discipline.
class AddedPhotos {
  final int count;

  /// How many didn't say when they were taken, as the ones received by
  /// WhatsApp, and so were filed under today.
  final int undatedCount;

  const AddedPhotos({required this.count, this.undatedCount = 0});
}
