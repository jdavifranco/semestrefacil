import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../../domain/activities/models/activity.dart';
import '../../../generated/l10n.dart';
import '../../widgets/activity_type_display.dart';
import '../../widgets/centered_message.dart';
import '../../widgets/default_snackbar.dart';
import '../../widgets/error_view.dart';
import '../activity_form/activity_form_entry.dart';
import '../calendar/calendar_entry.dart';
import '../syllabus_upload/syllabus_upload_entry.dart';
import 'activities_bloc.dart';
import 'activities_effect.dart';
import 'activities_state.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  late final ActivitiesBloc _bloc;
  StreamSubscription<ActivitiesEffect>? _effectSubscription;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<ActivitiesBloc>(context);
    _effectSubscription = _bloc.effectStream.listen(_handleEffect);
  }

  @override
  void dispose() {
    _effectSubscription?.cancel();
    super.dispose();
  }

  void _handleEffect(ActivitiesEffect effect) {
    if (!mounted) return;
    final s = S.of(context);
    switch (effect) {
      case ActivitiesErrorEffect():
        AppSnackBar.show(
          context,
          effect.message ?? s.somethingWentWrong,
          variant: AppSnackBarVariant.error,
        );
      case ActivityDeletedEffect():
        AppSnackBar.show(
          context,
          s.activityDeleted,
          variant: AppSnackBarVariant.success,
        );
    }
  }

  void _seeCalendar() => context.push(CalendarEntry.path);

  void _addSyllabus() => context.push(SyllabusUploadEntry.path);

  void _addActivity() => context.push(ActivityFormEntry.path);

  void _editActivity(Activity activity) =>
      context.push(ActivityFormEntry.editLocation(activity.id));

  Future<void> _deleteActivity(Activity activity) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(activity: activity),
    );
    if (!mounted || isConfirmed != true) return;
    await _bloc.delete(activity);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.activitiesTitle),
        actions: [
          IconButton(
            onPressed: _seeCalendar,
            tooltip: s.calendarTitle,
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          IconButton(
            onPressed: _addSyllabus,
            tooltip: s.activitiesAddSyllabus,
            icon: const Icon(Icons.note_add_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addActivity,
        icon: const Icon(Icons.add_rounded),
        label: Text(s.activitiesAdd),
      ),
      body: BlocBuilder<ActivitiesBloc, ActivitiesState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.hasError) {
            return ErrorView(onRetry: _bloc.init);
          }
          if (state.activities.isEmpty) {
            return _ActivitiesEmpty(onAddSyllabus: _addSyllabus);
          }
          return _ActivitiesList(
            state: state,
            bloc: _bloc,
            onEdit: _editActivity,
            onDelete: _deleteActivity,
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _DeleteDialog extends StatelessWidget {
  final Activity activity;

  const _DeleteDialog({required this.activity});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;

    return AlertDialog(
      scrollable: true,
      title: Text(s.activityDeleteTitle, style: typography.title),
      content: Text(
        s.activityDeleteMessage(activity.title),
        style: typography.body.copyWith(color: colors.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(s.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: colors.error),
          child: Text(s.activityDelete),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _ActivitiesEmpty extends StatelessWidget {
  final VoidCallback onAddSyllabus;

  const _ActivitiesEmpty({required this.onAddSyllabus});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return CenteredMessage(
      children: [
        Icon(
          Icons.event_note_outlined,
          size: 48,
          color: context.colors.textSecondary,
        ),
        const SizedBox(height: 16),
        Text(
          s.activitiesEmptyTitle,
          textAlign: TextAlign.center,
          style: context.typography.title,
        ),
        const SizedBox(height: 8),
        Text(
          s.activitiesEmptyMessage,
          textAlign: TextAlign.center,
          style: context.typography.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: onAddSyllabus,
          child: Text(s.activitiesAddSyllabus),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _ActivitiesList extends StatelessWidget {
  final ActivitiesState state;
  final ActivitiesBloc bloc;
  final ValueChanged<Activity> onEdit;
  final ValueChanged<Activity> onDelete;

  const _ActivitiesList({
    required this.state,
    required this.bloc,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final groups = state.groups;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        // Clears the floating button.
        88 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        _NextDaysBoard(state: state),
        const SizedBox(height: 16),
        _FilterChips(selected: state.filter, onSelected: bloc.changeFilter),
        const SizedBox(height: 16),
        if (groups.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              state.filter == ActivityFilter.exams
                  ? s.activitiesNoExams
                  : s.activitiesNoTasks,
              textAlign: TextAlign.center,
              style: context.typography.body.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
        for (final group in groups)
          Padding(
            key: ValueKey(group.discipline.id),
            padding: const EdgeInsets.only(bottom: 24),
            child: _DisciplineSection(
              group: group,
              state: state,
              onToggle: () => bloc.toggleDiscipline(group.discipline.id),
              onEdit: onEdit,
              onDelete: onDelete,
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

/// The chalkboard at the top: how much is due soon and what comes first.
class _NextDaysBoard extends StatelessWidget {
  final ActivitiesState state;

  const _NextDaysBoard({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;
    final nextUp = state.nextUp;
    final dimmed = Colors.white.withValues(alpha: 0.8);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryDark,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.activitiesNextDays,
            style: typography.caption.copyWith(color: dimmed),
          ),
          const SizedBox(height: 4),
          Text(
            s.activitiesCount(state.nearCount),
            style: typography.headline.copyWith(color: Colors.white),
          ),
          if (nextUp != null) ...[
            Divider(height: 32, color: Colors.white.withValues(alpha: 0.16)),
            Text(
              '${s.activitiesNextUp} · ${nextUp.discipline.name}',
              style: typography.caption.copyWith(color: dimmed),
            ),
            const SizedBox(height: 4),
            Text(
              nextUp.title,
              style: typography.subtitle.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            _Tag(
              label: _countdownLabel(s, state.daysUntil(nextUp)),
              background: colors.secondary,
              foreground: colors.onSecondary,
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _FilterChips extends StatelessWidget {
  final ActivityFilter selected;
  final ValueChanged<ActivityFilter> onSelected;

  const _FilterChips({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Wrap(
      spacing: 8,
      children: [
        for (final filter in ActivityFilter.values)
          ChoiceChip(
            selected: filter == selected,
            onSelected: (_) => onSelected(filter),
            label: Text(switch (filter) {
              ActivityFilter.all => s.activitiesFilterAll,
              ActivityFilter.exams => s.activitiesFilterExams,
              ActivityFilter.tasks => s.activitiesFilterTasks,
            }),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

/// A discipline as a binder divider: a colored tab over the sheet that holds
/// its activities. Tapping the tab hides or shows the sheet's content.
class _DisciplineSection extends StatelessWidget {
  static const _radius = Radius.circular(16);

  final DisciplineActivities group;
  final ActivitiesState state;
  final VoidCallback onToggle;
  final ValueChanged<Activity> onEdit;
  final ValueChanged<Activity> onDelete;

  const _DisciplineSection({
    required this.group,
    required this.state,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;
    final discipline = group.discipline;
    final color = colors.disciplineColor(discipline.colorIndex);
    final isExpanded = !state.collapsedDisciplineIds.contains(discipline.id);
    final activities = [...group.upcoming, ...group.past];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          button: true,
          expanded: isExpanded,
          onTapHint: isExpanded ? s.activitiesCollapse : s.activitiesExpand,
          child: Material(
            color: color,
            clipBehavior: Clip.antiAlias,
            borderRadius: const BorderRadius.vertical(top: _radius),
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        discipline.name,
                        style: typography.body.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.expand_more_rounded,
                        size: 20,
                        color: colors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Material(
          color: colors.surfaceColor,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: colors.borderColor),
            borderRadius: const BorderRadius.only(
              topRight: _radius,
              bottomLeft: _radius,
              bottomRight: _radius,
            ),
          ),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Column(
                    children: [
                      for (final (index, activity) in activities.indexed) ...[
                        if (index > 0)
                          Divider(
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                            color: colors.borderColor,
                          ),
                        _ActivityTile(
                          activity: activity,
                          color: color,
                          daysUntil: state.daysUntil(activity),
                          isNear: state.isNear(activity),
                          onEdit: () => onEdit(activity),
                          onDelete: () => onDelete(activity),
                        ),
                      ],
                    ],
                  )
                : Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      s.activitiesSectionUpcoming(group.upcoming.length),
                      style: typography.caption,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _ActivityTile extends StatelessWidget {
  final Activity activity;
  final Color color;
  final int daysUntil;
  final bool isNear;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ActivityTile({
    required this.activity,
    required this.color,
    required this.daysUntil,
    required this.isNear,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;
    final isPast = daysUntil < 0;
    final weekday = _dateText(context, DateFormat.E, activity.date);
    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DateBlock(
              date: activity.date,
              color: color,
              isFilled: activity.type.isExam && !isPast,
              isPast: isPast,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    style: typography.body.copyWith(
                      color: isPast ? colors.textSecondary : colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            activity.type.icon,
                            size: 16,
                            color: colors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${activity.type.label(s)} · $weekday',
                              style: typography.caption,
                            ),
                          ),
                        ],
                      ),
                      _Countdown(daysUntil: daysUntil, isNear: isNear),
                    ],
                  ),
                ],
              ),
            ),
            _ActivityMenu(
              title: activity.title,
              onEdit: onEdit,
              onDelete: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _ActivityMenu extends StatelessWidget {
  final String title;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ActivityMenu({
    required this.title,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;

    return PopupMenuButton<VoidCallback>(
      tooltip: s.activityOptions(title),
      onSelected: (action) => action(),
      icon: Icon(Icons.more_vert_rounded, color: colors.textSecondary),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: onEdit,
          child: Text(s.activityEdit, style: typography.body),
        ),
        PopupMenuItem(
          value: onDelete,
          child: Text(
            s.activityDelete,
            style: typography.body.copyWith(color: colors.error),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

/// A calendar leaf. Exams are filled with the discipline color; everything else
/// only gets a tint of it.
class _DateBlock extends StatelessWidget {
  final DateTime date;
  final Color color;
  final bool isFilled;
  final bool isPast;

  const _DateBlock({
    required this.date,
    required this.color,
    required this.isFilled,
    required this.isPast,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;
    final (background, foreground) = switch ((isPast, isFilled)) {
      (true, _) => (colors.cardDimColor, colors.textSecondary),
      (false, true) => (color, colors.onPrimary),
      (false, false) => (color.withValues(alpha: 0.12), colors.textPrimary),
    };

    // Clamped so the dates stay aligned in a column at large font sizes.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: Container(
        width: 56,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '${date.day}',
              style: typography.title.copyWith(color: foreground, height: 1.1),
            ),
            Text(
              _dateText(context, DateFormat.MMM, date),
              style: typography.caption.copyWith(
                color: foreground,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _Countdown extends StatelessWidget {
  final int daysUntil;
  final bool isNear;

  const _Countdown({required this.daysUntil, required this.isNear});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = _countdownLabel(S.of(context), daysUntil);

    if (daysUntil == 0) {
      return _Tag(
        label: label,
        background: colors.secondary,
        foreground: colors.onSecondary,
      );
    }
    if (isNear) {
      return _Tag(
        label: label,
        background: colors.secondary.withValues(alpha: 0.2),
        foreground: colors.textPrimary,
      );
    }
    return Text(label, style: context.typography.caption);
  }
}

// ---------------------------------------------------------------------------

class _Tag extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _Tag({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: context.typography.caption.copyWith(
          color: foreground,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

String _countdownLabel(S s, int daysUntil) => switch (daysUntil) {
  < 0 => s.activityPast,
  0 => s.activityToday,
  1 => s.activityTomorrow,
  _ => s.activityInDays(daysUntil),
};

/// Some locales abbreviate with a trailing dot ("dez."), which is noise here.
String _dateText(
  BuildContext context,
  DateFormat Function(String locale) format,
  DateTime date,
) {
  final locale = Localizations.localeOf(context).toString();
  return format(locale).format(date).replaceAll('.', '');
}
