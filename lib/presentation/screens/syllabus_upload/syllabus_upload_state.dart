import '../../../domain/syllabus/models/syllabus_draft.dart';
import '../../../domain/syllabus/models/syllabus_file.dart';
import '../../../domain/syllabus/models/syllabus_reading.dart';

class SyllabusUpload {
  final SyllabusFile file;
  final SyllabusReading reading;

  /// How many activities the student saved from this file. Null until the
  /// dates are reviewed.
  final int? savedCount;

  const SyllabusUpload({
    required this.file,
    this.reading = const SyllabusReadingInProgress(0),
    this.savedCount,
  });

  /// The dates found, while the student hasn't saved them. Null when there is
  /// nothing to review.
  SyllabusDraft? get draftToReview => switch (reading) {
    SyllabusReadingDone(:final draft, :final dateCount)
        when dateCount > 0 && savedCount == null =>
      draft,
    _ => null,
  };
}

class SyllabusUploadState {
  final bool isPicking;

  /// Newest first.
  final List<SyllabusUpload> uploads;

  const SyllabusUploadState({this.isPicking = false, this.uploads = const []});

  bool get isReading =>
      uploads.any((upload) => upload.reading is SyllabusReadingInProgress);

  List<SyllabusUpload> get _toReview => [
    for (final upload in uploads)
      if (upload.draftToReview != null) upload,
  ];

  /// The file the bottom button reviews, once every reading is over.
  SyllabusUpload? get nextToReview => isReading ? null : _toReview.firstOrNull;

  /// Whether the files need a review button of their own: the bottom one only
  /// reaches one file, and none while another is being read.
  bool get reviewsFromTiles => isReading || _toReview.length > 1;

  /// Activities saved from every file.
  int get savedCount =>
      uploads.fold(0, (total, upload) => total + (upload.savedCount ?? 0));

  SyllabusUploadState copyWith({
    bool? isPicking,
    List<SyllabusUpload>? uploads,
  }) {
    return SyllabusUploadState(
      isPicking: isPicking ?? this.isPicking,
      uploads: uploads ?? this.uploads,
    );
  }
}
