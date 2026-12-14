sealed class DisciplinePhotosEffect {}

class DisciplinePhotosErrorEffect extends DisciplinePhotosEffect {}

class PhotosAddedEffect extends DisciplinePhotosEffect {
  final int count;

  /// How many were filed under today for not saying their date.
  final int undatedCount;

  PhotosAddedEffect({required this.count, required this.undatedCount});
}

class PhotoDateChangedEffect extends DisciplinePhotosEffect {}

class PhotoDeletedEffect extends DisciplinePhotosEffect {}
