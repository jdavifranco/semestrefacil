import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../../domain/activities/models/activity.dart';
import '../../../generated/l10n.dart';
import '../../widgets/activity_type_display.dart';
import '../../widgets/countdown.dart';
import '../../widgets/error_view.dart';
import '../activity_form/activity_form_entry.dart';
import 'calendar_bloc.dart';
import 'calendar_state.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final CalendarBloc _bloc;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<CalendarBloc>(context);
    // A tab is kept while the app runs, so it may come back on another day.
    _lifecycleListener = AppLifecycleListener(onResume: _bloc.refreshToday);
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  void _editActivity(Activity activity) =>
      context.push(ActivityFormEntry.editLocation(activity.id));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.of(context).calendarTitle)),
      body: BlocBuilder<CalendarBloc, CalendarState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.hasError) {
            return ErrorView(onRetry: _bloc.init);
          }
          return ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              _MonthCard(state: state, bloc: _bloc),
              const SizedBox(height: 24),
              _ActivitiesOfPeriod(state: state, onEdit: _editActivity),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _MonthCard extends StatelessWidget {
  final CalendarState state;
  final CalendarBloc bloc;

  const _MonthCard({required this.state, required this.bloc});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: colors.surfaceColor,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.borderColor),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            _MonthHeader(state: state, bloc: bloc),
            const SizedBox(height: 8),
            // Clamped so seven columns still fit at large font sizes.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.4,
              child: _MonthGrid(state: state, onDayTap: bloc.toggleDay),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _MonthHeader extends StatelessWidget {
  final CalendarState state;
  final CalendarBloc bloc;

  const _MonthHeader({required this.state, required this.bloc});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final locale = Localizations.localeOf(context).toString();

    return Row(
      children: [
        IconButton(
          onPressed: bloc.showPreviousMonth,
          tooltip: s.calendarPreviousMonth,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                toBeginningOfSentenceCase(
                  DateFormat.yMMMM(locale).format(state.month),
                  locale,
                ),
                textAlign: TextAlign.center,
                style: context.typography.subtitle,
              ),
              if (!state.isCurrentMonth)
                TextButton(
                  onPressed: bloc.showToday,
                  child: Text(s.calendarBackToToday),
                ),
            ],
          ),
        ),
        IconButton(
          onPressed: bloc.showNextMonth,
          tooltip: s.calendarNextMonth,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _MonthGrid extends StatelessWidget {
  final CalendarState state;
  final ValueChanged<DateTime> onDayTap;

  const _MonthGrid({required this.state, required this.onDayTap});

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final firstWeekday = localizations.firstDayOfWeekIndex;
    final month = state.month;
    final blanks = (month.weekday % 7 - firstWeekday + 7) % 7;
    final weeks = ((blanks + state.daysInMonth) / 7).ceil();

    return Column(
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(
                  child: Text(
                    localizations.narrowWeekdays[(firstWeekday + column) % 7],
                    textAlign: TextAlign.center,
                    style: context.typography.caption,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        for (var week = 0; week < weeks; week++)
          Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(child: _cell(week * 7 + column - blanks + 1)),
            ],
          ),
      ],
    );
  }

  Widget _cell(int dayOfMonth) {
    if (dayOfMonth < 1 || dayOfMonth > state.daysInMonth) {
      return const SizedBox.shrink();
    }
    final day = DateTime(state.month.year, state.month.month, dayOfMonth);
    return _DayCell(
      key: ValueKey(day),
      day: day,
      activities: state.activitiesOn(day),
      isToday: state.isToday(day),
      isSelected: state.isSelected(day),
      onTap: () => onDayTap(day),
    );
  }
}

// ---------------------------------------------------------------------------

/// A day with one dot per activity, in the color of its discipline.
class _DayCell extends StatelessWidget {
  static const _maxDots = 3;

  final DateTime day;
  final List<Activity> activities;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  const _DayCell({
    super.key,
    required this.day,
    required this.activities,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;
    final locale = Localizations.localeOf(context).toString();
    final foreground = isSelected
        ? colors.onPrimary
        : isToday
        ? colors.primary
        : colors.textPrimary;

    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${DateFormat.MMMMd(locale).format(day)}, '
          '${S.of(context).activitiesCount(activities.length)}',
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: isSelected ? colors.primary : Colors.transparent,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            side: isToday
                ? BorderSide(color: colors.primary, width: 1.5)
                : BorderSide.none,
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  Text(
                    '${day.day}',
                    style: typography.body.copyWith(
                      color: foreground,
                      fontWeight: isToday || activities.isNotEmpty
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 6,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final activity in activities.take(_maxDots))
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? colors.onPrimary
                                  : colors.disciplineColor(
                                      activity.discipline.colorIndex,
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

/// What is due on the selected day, or along the whole month.
class _ActivitiesOfPeriod extends StatelessWidget {
  final CalendarState state;
  final ValueChanged<Activity> onEdit;

  const _ActivitiesOfPeriod({required this.state, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;
    final locale = Localizations.localeOf(context).toString();
    final selectedDay = state.selectedDay;
    final activities = state.listed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            selectedDay == null
                ? s.calendarWholeMonth
                : toBeginningOfSentenceCase(
                    DateFormat.MMMMEEEEd(locale).format(selectedDay),
                    locale,
                  ),
            style: typography.subtitle,
          ),
        ),
        const SizedBox(height: 12),
        if (activities.isEmpty)
          Text(
            selectedDay == null ? s.calendarEmptyMonth : s.calendarEmptyDay,
            style: typography.body.copyWith(color: colors.textSecondary),
          ),
        for (final activity in activities)
          Padding(
            key: ValueKey(activity.id),
            padding: const EdgeInsets.only(bottom: 8),
            child: _ActivityCard(
              activity: activity,
              daysUntil: activity.daysFrom(state.today),
              onTap: () => onEdit(activity),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _ActivityCard extends StatelessWidget {
  final Activity activity;
  final int daysUntil;
  final VoidCallback onTap;

  const _ActivityCard({
    required this.activity,
    required this.daysUntil,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;
    final locale = Localizations.localeOf(context).toString();
    final isPast = daysUntil < 0;

    return Material(
      color: colors.surfaceColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.borderColor),
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: colors.disciplineColor(activity.discipline.colorIndex),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.title,
                      style: typography.body.copyWith(
                        color: isPast
                            ? colors.textSecondary
                            : colors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${activity.type.label(s)} · ${activity.discipline.name}',
                      style: typography.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    DateFormat.Md(locale).format(activity.date),
                    style: typography.caption,
                  ),
                  const SizedBox(height: 4),
                  CountdownTag(daysUntil: daysUntil),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
