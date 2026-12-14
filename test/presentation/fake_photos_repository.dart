import 'package:rxdart/rxdart.dart';
import 'package:semestrefacil/domain/photos/models/photo.dart';
import 'package:semestrefacil/domain/photos/repository/photos_repository.dart';

class FakePhotosRepository implements PhotosRepository {
  final BehaviorSubject<List<Photo>> _subject;

  /// What the camera or the gallery gives. Null when the student leaves.
  List<Photo>? next;

  /// How many of [next] don't say their date.
  int undatedCount = 0;

  String? interruptedDisciplineId;

  /// Makes every call fail.
  bool fails = false;

  PhotoSource? lastSource;

  FakePhotosRepository([List<Photo> photos = const []])
    : _subject = BehaviorSubject.seeded([...photos]);

  List<Photo> get photos => _subject.value;

  @override
  Stream<List<Photo>> watchPhotos(String disciplineId) => fails
      ? Stream.error(Exception('unavailable'))
      : _subject.stream.map(
          (photos) => [
            for (final photo in photos)
              if (photo.disciplineId == disciplineId) photo,
          ]..sort((a, b) => b.date.compareTo(a.date)),
        );

  @override
  Stream<Map<String, int>> watchPhotoCounts() => _subject.stream.map((photos) {
    final counts = <String, int>{};
    for (final photo in photos) {
      counts[photo.disciplineId] = (counts[photo.disciplineId] ?? 0) + 1;
    }
    return counts;
  });

  @override
  Future<AddedPhotos?> addPhotos({
    required String disciplineId,
    required PhotoSource source,
  }) async {
    _failIfNeeded();
    lastSource = source;
    return _addNext();
  }

  @override
  String? getInterruptedDisciplineId() => interruptedDisciplineId;

  @override
  Future<AddedPhotos?> recoverPhotos(String disciplineId) async {
    if (interruptedDisciplineId != disciplineId) return null;
    interruptedDisciplineId = null;
    return _addNext();
  }

  @override
  Future<void> changeDate(Photo photo, DateTime date) async {
    _failIfNeeded();
    _subject.add([
      for (final current in photos)
        current.id == photo.id
            ? Photo(
                id: photo.id,
                disciplineId: photo.disciplineId,
                path: photo.path,
                date: date,
              )
            : current,
    ]);
  }

  @override
  Future<void> deletePhoto(Photo photo) async {
    _failIfNeeded();
    _subject.add([
      for (final current in photos)
        if (current.id != photo.id) current,
    ]);
  }

  AddedPhotos? _addNext() {
    final added = next;
    if (added == null) return null;
    _subject.add([...photos, ...added]);
    return AddedPhotos(count: added.length, undatedCount: undatedCount);
  }

  void _failIfNeeded() {
    if (fails) throw Exception('unavailable');
  }
}
