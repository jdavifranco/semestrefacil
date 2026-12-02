import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../../domain/syllabus/models/syllabus_file.dart';
import '../../../domain/syllabus/models/syllabus_reading.dart';
import '../../../domain/syllabus/use_cases/pick_syllabus_file.dart';
import '../../../domain/syllabus/use_cases/read_syllabus_file.dart';
import 'syllabus_upload_effect.dart';
import 'syllabus_upload_state.dart';

class SyllabusUploadBloc extends Cubit<SyllabusUploadState> {
  final PickSyllabusFile _pickSyllabusFile;
  final ReadSyllabusFile _readSyllabusFile;

  /// Running readings by file id.
  final _readings = <String, StreamSubscription<SyllabusReading>>{};
  final _effectStreamController = BehaviorSubject<SyllabusUploadEffect>();
  Stream<SyllabusUploadEffect> get effectStream =>
      _effectStreamController.stream;

  SyllabusUploadBloc(this._pickSyllabusFile, this._readSyllabusFile)
    : super(const SyllabusUploadState());

  Future<void> pickFile() async {
    if (state.isPicking) return;
    emit(state.copyWith(isPicking: true));
    try {
      final file = await _pickSyllabusFile();
      if (isClosed) return;
      emit(
        state.copyWith(
          isPicking: false,
          uploads: [
            if (file != null) SyllabusUpload(file: file),
            ...state.uploads,
          ],
        ),
      );
      if (file != null) _read(file);
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(isPicking: false));
      _effectStreamController.add(SyllabusUploadErrorEffect());
    }
  }

  void retry(SyllabusFile file) {
    _update(file, const SyllabusReadingInProgress(0));
    _read(file);
  }

  void remove(SyllabusFile file) {
    _readings.remove(file.id)?.cancel();
    emit(
      state.copyWith(
        uploads: [
          for (final upload in state.uploads)
            if (upload.file.id != file.id) upload,
        ],
      ),
    );
  }

  void markSaved(SyllabusFile file, int count) {
    emit(
      state.copyWith(
        uploads: [
          for (final upload in state.uploads)
            upload.file.id == file.id
                ? SyllabusUpload(
                    file: file,
                    reading: upload.reading,
                    savedCount: count,
                  )
                : upload,
        ],
      ),
    );
  }

  void _read(SyllabusFile file) {
    _readings.remove(file.id)?.cancel();
    _readings[file.id] = _readSyllabusFile(file).listen(
      (reading) => _update(file, reading),
      onError: (_) => _update(file, const SyllabusReadingFailed()),
    );
  }

  void _update(SyllabusFile file, SyllabusReading reading) {
    emit(
      state.copyWith(
        uploads: [
          for (final upload in state.uploads)
            upload.file.id == file.id
                ? SyllabusUpload(file: file, reading: reading)
                : upload,
        ],
      ),
    );
  }

  @override
  Future<void> close() {
    for (final reading in _readings.values) {
      reading.cancel();
    }
    _effectStreamController.close();
    return super.close();
  }
}
