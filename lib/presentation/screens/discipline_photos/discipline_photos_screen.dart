import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../../domain/photos/models/photo.dart';
import '../../../generated/l10n.dart';
import '../../widgets/bottom_action_bar.dart';
import '../../widgets/centered_message.dart';
import '../../widgets/default_snackbar.dart';
import '../../widgets/error_view.dart';
import 'discipline_photos_bloc.dart';
import 'discipline_photos_effect.dart';
import 'discipline_photos_state.dart';
import 'photo_viewer_screen.dart';

class DisciplinePhotosScreen extends StatefulWidget {
  const DisciplinePhotosScreen({super.key});

  @override
  State<DisciplinePhotosScreen> createState() => _DisciplinePhotosScreenState();
}

class _DisciplinePhotosScreenState extends State<DisciplinePhotosScreen> {
  late final DisciplinePhotosBloc _bloc;
  StreamSubscription<DisciplinePhotosEffect>? _effectSubscription;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<DisciplinePhotosBloc>(context);
    _effectSubscription = _bloc.effectStream.listen(_handleEffect);
  }

  @override
  void dispose() {
    _effectSubscription?.cancel();
    super.dispose();
  }

  void _handleEffect(DisciplinePhotosEffect effect) {
    if (!mounted) return;
    final s = S.of(context);
    final (message, variant) = switch (effect) {
      DisciplinePhotosErrorEffect() => (
        s.somethingWentWrong,
        AppSnackBarVariant.error,
      ),
      // Says so when the date is a guess: the student can correct it.
      PhotosAddedEffect(:final undatedCount) when undatedCount > 0 => (
        s.photosAddedUndated(undatedCount),
        AppSnackBarVariant.info,
      ),
      PhotosAddedEffect(:final count) => (
        s.photosAdded(count),
        AppSnackBarVariant.success,
      ),
      PhotoDateChangedEffect() => (
        s.photoDateChanged,
        AppSnackBarVariant.success,
      ),
      PhotoDeletedEffect() => (s.photoDeleted, AppSnackBarVariant.success),
    };
    AppSnackBar.show(
      context,
      message,
      variant: variant,
      // Time to read the longer ones.
      duration: Duration(seconds: message.length > 60 ? 7 : 3),
    );
  }

  /// Only the days with photos can be chosen.
  Future<void> _filterByDay() async {
    final days = _bloc.state.daysWithPhotos;
    final chosen = _bloc.state.period?.first;
    final day = await showDatePicker(
      context: context,
      initialDate: days.contains(chosen) ? chosen : _latest(days),
      firstDate: _earliest(days),
      lastDate: _latest(days),
      selectableDayPredicate: days.contains,
    );
    if (!mounted || day == null) return;
    _bloc.showPeriod(DayRange.day(day));
  }

  Future<void> _filterByPeriod() async {
    final days = _bloc.state.daysWithPhotos;
    final range = await showDateRangePicker(
      context: context,
      firstDate: _earliest(days),
      lastDate: _latest(days),
    );
    if (!mounted || range == null) return;
    _bloc.showPeriod(DayRange(range.start, range.end));
  }

  static DateTime _earliest(Set<DateTime> days) =>
      days.reduce((a, b) => a.isBefore(b) ? a : b);

  static DateTime _latest(Set<DateTime> days) =>
      days.reduce((a, b) => a.isAfter(b) ? a : b);

  /// Over everything, with this screen's bloc: it goes through the same
  /// filtered photos.
  void _open(Photo photo) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: _bloc,
          child: PhotoViewerScreen(photoId: photo.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return BlocBuilder<DisciplinePhotosBloc, DisciplinePhotosState>(
      builder: (context, state) {
        final discipline = state.discipline;
        final isReady = !state.isLoading && !state.hasError;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              discipline == null
                  ? s.photosTitle
                  : s.photosOfDiscipline(discipline.name),
            ),
            // Always there, so the photos don't move when it shows.
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: state.isAdding
                  ? const LinearProgressIndicator()
                  : const SizedBox(height: 4),
            ),
          ),
          bottomNavigationBar: isReady
              ? BottomActionBar(
                  icon: Icons.photo_camera_rounded,
                  label: s.photosTake,
                  onPressed: state.isAdding
                      ? null
                      : () => _bloc.add(PhotoSource.camera),
                  secondary: (
                    icon: Icons.photo_library_outlined,
                    label: s.photosPick,
                    onPressed: state.isAdding
                        ? null
                        : () => _bloc.add(PhotoSource.gallery),
                  ),
                )
              : null,
          body: switch (state) {
            DisciplinePhotosState(isLoading: true) => const Center(
              child: CircularProgressIndicator(),
            ),
            DisciplinePhotosState(hasError: true) => ErrorView(
              onRetry: _bloc.retry,
            ),
            DisciplinePhotosState(photos: []) => const _PhotosEmpty(),
            _ => _PhotosByDay(
              state: state,
              onShowAll: _bloc.showAll,
              onFilterByDay: _filterByDay,
              onFilterByPeriod: _filterByPeriod,
              onOpen: _open,
            ),
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------

class _PhotosEmpty extends StatelessWidget {
  const _PhotosEmpty();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return CenteredMessage(
      children: [
        Icon(
          Icons.photo_library_outlined,
          size: 48,
          color: context.colors.textSecondary,
        ),
        const SizedBox(height: 16),
        Text(
          s.photosEmptyTitle,
          textAlign: TextAlign.center,
          style: context.typography.title,
        ),
        const SizedBox(height: 8),
        Text(
          s.photosEmptyMessage,
          textAlign: TextAlign.center,
          style: context.typography.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _PhotosByDay extends StatelessWidget {
  final DisciplinePhotosState state;
  final VoidCallback onShowAll;
  final VoidCallback onFilterByDay;
  final VoidCallback onFilterByPeriod;
  final ValueChanged<Photo> onOpen;

  const _PhotosByDay({
    required this.state,
    required this.onShowAll,
    required this.onFilterByDay,
    required this.onFilterByPeriod,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final days = state.visibleDays;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          sliver: SliverToBoxAdapter(
            child: _DateFilter(
              period: state.period,
              onShowAll: onShowAll,
              onFilterByDay: onFilterByDay,
              onFilterByPeriod: onFilterByPeriod,
            ),
          ),
        ),
        if (days.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
            sliver: SliverToBoxAdapter(
              child: Text(
                s.photosNoneInPeriod,
                textAlign: TextAlign.center,
                style: context.typography.body.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ),
        for (final MapEntry(key: day, value: photos) in days.entries) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Semantics(
                header: true,
                child: Text(
                  photoDayLabel(context, day),
                  style: context.typography.subtitle,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: _Thumbnail.maxSize,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: photos.length,
              itemBuilder: (context, index) => _Thumbnail(
                key: ValueKey(photos[index].id),
                photo: photos[index],
                label: s.photoLabel(
                  index + 1,
                  photos.length,
                  photoDayLabel(context, day),
                ),
                onTap: () => onOpen(photos[index]),
              ),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _DateFilter extends StatelessWidget {
  final DayRange? period;
  final VoidCallback onShowAll;
  final VoidCallback onFilterByDay;
  final VoidCallback onFilterByPeriod;

  const _DateFilter({
    required this.period,
    required this.onShowAll,
    required this.onFilterByDay,
    required this.onFilterByPeriod,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final format = DateFormat.MMMd(Localizations.localeOf(context).toString());
    final period = this.period;
    final isDay = period != null && period.isOneDay;
    final isPeriod = period != null && !period.isOneDay;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: Text(s.photosFilterAll),
          selected: period == null,
          showCheckmark: false,
          onSelected: (_) => onShowAll(),
        ),
        // Once chosen, they say what they show. Tapping them again changes it.
        ChoiceChip(
          label: Text(isDay ? format.format(period.first) : s.photosFilterDay),
          tooltip: s.photosFilterDayHint,
          selected: isDay,
          showCheckmark: false,
          onSelected: (_) => onFilterByDay(),
        ),
        ChoiceChip(
          label: Text(
            isPeriod
                ? s.photosPeriod(
                    format.format(period.first),
                    format.format(period.last),
                  )
                : s.photosFilterPeriod,
          ),
          tooltip: s.photosFilterPeriodHint,
          selected: isPeriod,
          showCheckmark: false,
          onSelected: (_) => onFilterByPeriod(),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _Thumbnail extends StatelessWidget {
  static const maxSize = 140.0;

  final Photo photo;
  final String label;
  final VoidCallback onTap;

  const _Thumbnail({
    super.key,
    required this.photo,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      image: true,
      label: label,
      child: Material(
        color: context.colors.borderColor,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink.image(
            // Decoded small: a screen of whole photos would take hundreds of
            // megabytes. Wider than the square, since a photo lying down is
            // cut at the sides.
            image: ResizeImage(
              FileImage(File(photo.path)),
              width: (maxSize * 1.4 * MediaQuery.devicePixelRatioOf(context))
                  .round(),
            ),
            fit: BoxFit.cover,
            // A photo whose file is gone stays as a plain square: opening it
            // tells what happened.
            onImageError: (_, _) {},
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

/// "Segunda-feira, 14 de dezembro", with the year when it isn't this one.
String photoDayLabel(BuildContext context, DateTime day) {
  final locale = Localizations.localeOf(context).toString();
  final format = day.year == DateTime.now().year
      ? DateFormat.MMMMEEEEd(locale)
      : DateFormat.yMMMMEEEEd(locale);
  return toBeginningOfSentenceCase(format.format(day), locale);
}
