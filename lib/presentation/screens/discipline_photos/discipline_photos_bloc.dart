import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../../domain/disciplines/use_cases/watch_disciplines.dart';
import '../../../domain/photos/models/photo.dart';
import '../../../domain/photos/use_cases/add_photos.dart';
import '../../../domain/photos/use_cases/change_photo_date.dart';
import '../../../domain/photos/use_cases/delete_photo.dart';
import '../../../domain/photos/use_cases/recover_photos.dart';
import '../../../domain/photos/use_cases/watch_photos.dart';
import 'discipline_photos_effect.dart';
import 'discipline_photos_state.dart';

class DisciplinePhotosBloc extends Cubit<DisciplinePhotosState> {
  final WatchDisciplines _watchDisciplines;
  final WatchPhotos _watchPhotos;
  final AddPhotos _addPhotos;
  final RecoverPhotos _recoverPhotos;
  final ChangePhotoDate _changePhotoDate;
  final DeletePhoto _deletePhoto;
  final String disciplineId;

  StreamSubscription<void>? _subscription;
  final _effectStreamController = BehaviorSubject<DisciplinePhotosEffect>();
  Stream<DisciplinePhotosEffect> get effectStream =>
      _effectStreamController.stream;

  DisciplinePhotosBloc(
    this._watchDisciplines,
    this._watchPhotos,
    this._addPhotos,
    this._recoverPhotos,
    this._changePhotoDate,
    this._deletePhoto, {
    required this.disciplineId,
  }) : super(const DisciplinePhotosState());

  void init() {
    _load();
    unawaited(_add(() => _recoverPhotos(disciplineId)));
  }

  void retry() => _load();

  void _load() {
    emit(state.copyWith(isLoading: true, hasError: false));
    _subscription?.cancel();
    _subscription =
        Rx.combineLatest2(
          _watchDisciplines(),
          _watchPhotos(disciplineId),
          (disciplines, photos) => state.copyWith(
            isLoading: false,
            discipline: disciplines.firstWhere(
              (discipline) => discipline.id == disciplineId,
            ),
            photos: photos,
          ),
        ).listen(
          emit,
          onError: (_) =>
              emit(state.copyWith(isLoading: false, hasError: true)),
        );
  }

  // ── Filter ──────────────────────────────────────────────────────────────

  void showAll() => emit(state.copyWith(clearPeriod: true));

  void showPeriod(DayRange period) => emit(state.copyWith(period: period));

  // ── Photos ──────────────────────────────────────────────────────────────

  Future<void> add(PhotoSource source) {
    return _add(() => _addPhotos(disciplineId: disciplineId, source: source));
  }

  Future<void> _add(Future<AddedPhotos?> Function() action) async {
    if (state.isAdding) return;
    emit(state.copyWith(isAdding: true));
    try {
      final added = await action();
      if (isClosed) return;
      // The new photos must be on sight, whatever the filter was.
      emit(state.copyWith(isAdding: false, clearPeriod: added != null));
      if (added == null) return;
      _effectStreamController.add(
        PhotosAddedEffect(count: added.count, undatedCount: added.undatedCount),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(isAdding: false));
      _effectStreamController.add(DisciplinePhotosErrorEffect());
    }
  }

  Future<void> changeDate(Photo photo, DateTime date) async {
    if (date == photo.date) return;
    await _run(() async {
      // A filter that leaves the new day out would make the photo disappear.
      if (state.period?.contains(date) == false) showAll();
      await _changePhotoDate(photo, date);
    }, PhotoDateChangedEffect());
  }

  Future<void> delete(Photo photo) {
    return _run(() => _deletePhoto(photo), PhotoDeletedEffect());
  }

  /// The photos update by themselves, from the database: only the outcome is
  /// left to tell.
  Future<void> _run(
    Future<void> Function() action,
    DisciplinePhotosEffect done,
  ) async {
    try {
      await action();
      if (isClosed) return;
      _effectStreamController.add(done);
    } catch (_) {
      if (isClosed) return;
      _effectStreamController.add(DisciplinePhotosErrorEffect());
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    _effectStreamController.close();
    return super.close();
  }
}
