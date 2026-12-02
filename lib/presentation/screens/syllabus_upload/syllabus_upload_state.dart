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
}

class SyllabusUploadState {
  final bool isPicking;

  /// Newest first.
  final List<SyllabusUpload> uploads;

  const SyllabusUploadState({this.isPicking = false, this.uploads = const []});

  bool get isReading =>
      uploads.any((upload) => upload.reading is SyllabusReadingInProgress);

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
