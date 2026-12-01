import '../../../domain/syllabus/models/syllabus_file.dart';
import '../../../domain/syllabus/models/syllabus_reading.dart';

class SyllabusUpload {
  final SyllabusFile file;
  final SyllabusReading reading;

  const SyllabusUpload({
    required this.file,
    this.reading = const SyllabusReadingInProgress(0),
  });
}

class SyllabusUploadState {
  final bool isPicking;

  /// Newest first.
  final List<SyllabusUpload> uploads;

  const SyllabusUploadState({this.isPicking = false, this.uploads = const []});

  bool get isReading =>
      uploads.any((upload) => upload.reading is SyllabusReadingInProgress);

  bool get hasDone =>
      uploads.any((upload) => upload.reading is SyllabusReadingDone);

  int get dateCount => uploads.fold(0, (total, upload) {
    final reading = upload.reading;
    return total + (reading is SyllabusReadingDone ? reading.dateCount : 0);
  });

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
