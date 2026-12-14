import '../../../domain/disciplines/models/discipline.dart';
import '../../../domain/photos/models/photo.dart';

class DisciplinePhotosState {
  final bool isLoading;
  final bool hasError;

  /// Null while loading.
  final Discipline? discipline;

  /// The latest day first.
  final List<Photo> photos;

  /// Shows only the photos of these days. Null shows them all.
  final DayRange? period;

  /// While the camera or the gallery is open and the photos are being saved.
  final bool isAdding;

  const DisciplinePhotosState({
    this.isLoading = true,
    this.hasError = false,
    this.discipline,
    this.photos = const [],
    this.period,
    this.isAdding = false,
  });

  /// The photos the filter lets through.
  List<Photo> get visiblePhotos {
    final period = this.period;
    if (period == null) return photos;
    return [
      for (final photo in photos)
        if (period.contains(photo.date)) photo,
    ];
  }

  /// The visible photos by day, the latest day first.
  Map<DateTime, List<Photo>> get visibleDays {
    final days = <DateTime, List<Photo>>{};
    for (final photo in visiblePhotos) {
      (days[photo.date] ??= []).add(photo);
    }
    return days;
  }

  /// Every day with a photo, filtered out or not.
  Set<DateTime> get daysWithPhotos => {for (final photo in photos) photo.date};

  DisciplinePhotosState copyWith({
    bool? isLoading,
    bool? hasError,
    Discipline? discipline,
    List<Photo>? photos,
    DayRange? period,
    bool clearPeriod = false,
    bool? isAdding,
  }) {
    return DisciplinePhotosState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      discipline: discipline ?? this.discipline,
      photos: photos ?? this.photos,
      period: clearPeriod ? null : (period ?? this.period),
      isAdding: isAdding ?? this.isAdding,
    );
  }
}

/// From [first] to [last], both included.
class DayRange {
  final DateTime first;
  final DateTime last;

  const DayRange(this.first, this.last);

  const DayRange.day(DateTime day) : this(day, day);

  bool get isOneDay => first == last;

  bool contains(DateTime day) => !day.isBefore(first) && !day.isAfter(last);
}
