import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../../domain/activities/models/activity.dart';
import '../../../domain/disciplines/models/discipline.dart';
import '../../../generated/l10n.dart';
import '../../blocs/reminders_bloc/reminders_bloc.dart';
import '../../blocs/reminders_bloc/reminders_state.dart';
import '../../constants/app_images.dart';
import '../../widgets/activity_type_display.dart';
import '../../widgets/centered_message.dart';
import '../../widgets/countdown.dart';
import '../../widgets/default_snackbar.dart';
import '../../widgets/error_view.dart';
import '../../widgets/reminders_card.dart';
import '../activity_form/activity_form_entry.dart';
import '../reminders/reminders_entry.dart';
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
  late final AppLifecycleListener _lifecycleListener;
  StreamSubscription<ActivitiesEffect>? _effectSubscription;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<ActivitiesBloc>(context);
    _effectSubscription = _bloc.effectStream.listen(_handleEffect);
    // The app opens on this tab and keeps it, so it may come back on another
    // day.
    _lifecycleListener = AppLifecycleListener(onResume: _bloc.refreshToday);
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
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
      // Adding a syllabus adds a discipline, so it lives on that tab. Only the
      // welcome, before there is anything, offers it here.
      appBar: AppBar(
        title: Text(s.activitiesTitle),
        actions: const [_RemindersButton()],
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
            return _Welcome(onAddSyllabus: _addSyllabus);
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

/// What the app shows before there is any activity, as on its first launch:
/// what it is for, and how to start.
class _Welcome extends StatelessWidget {
  final VoidCallback onAddSyllabus;

  const _Welcome({required this.onAddSyllabus});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return CenteredMessage(
      children: [
        Image.asset(
          AppImages.logo,
          width: 120,
          height: 120,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: 24),
        Text(
          s.welcomeTitle,
          textAlign: TextAlign.center,
          style: context.typography.title,
        ),
        const SizedBox(height: 8),
        Text(
          s.welcomeMessage,
          textAlign: TextAlign.center,
          style: context.typography.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onAddSyllabus,
            child: Text(s.activitiesAddSyllabus),
          ),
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
        const _RemindersNotice(),
        const SizedBox(height: 16),
        if (state.disciplines.length > 1) ...[
          // In line with the type chips below, which start at the edge.
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _DisciplineFilter(
              disciplines: state.disciplines,
              selected: state.selectedDiscipline,
              onSelected: bloc.changeDiscipline,
            ),
          ),
          const SizedBox(height: 8),
        ],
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
            TagLabel(
              label: countdownLabel(s, state.daysUntil(nextUp)),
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

/// Opens the reminders, and tells whether they are on.
class _RemindersButton extends StatelessWidget {
  const _RemindersButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RemindersBloc, RemindersState>(
      builder: (context, state) => IconButton(
        onPressed: () => context.push(RemindersEntry.path),
        tooltip: S.of(context).remindersTitle,
        icon: Icon(
          state.settings.isOn && state.isAllowed
              ? Icons.notifications_active_outlined
              : Icons.notifications_off_outlined,
        ),
      ),
    );
  }
}

/// Offers the reminders until the student decides, and warns when the phone
/// blocks them. Takes no room otherwise.
class _RemindersNotice extends StatelessWidget {
  const _RemindersNotice();

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<RemindersBloc>(context);

    return BlocBuilder<RemindersBloc, RemindersState>(
      builder: (context, state) {
        final card = switch (state) {
          _ when state.isUndecided => RemindersOfferCard(
            settings: state.settings,
            onAccept: bloc.turnOn,
            onRefuse: bloc.turnOff,
          ),
          _ when state.isBlocked => RemindersBlockedCard(
            onOpenSettings: bloc.openPhoneSettings,
          ),
          _ => null,
        };
        if (card == null) return const SizedBox.shrink();
        return Padding(padding: const EdgeInsets.only(top: 16), child: card);
      },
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

/// A chip that opens the list of disciplines. It shows the chosen one, in its
/// color, so the narrowed list is never mistaken for the whole semester.
class _DisciplineFilter extends StatelessWidget {
  final List<Discipline> disciplines;
  final Discipline? selected;
  final ValueChanged<String?> onSelected;

  const _DisciplineFilter({
    required this.disciplines,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final selected = this.selected;

    return MenuAnchor(
      menuChildren: [
        _DisciplineOption(
          label: s.activitiesAllDisciplines,
          isSelected: selected == null,
          onPressed: () => onSelected(null),
        ),
        for (final discipline in disciplines)
          _DisciplineOption(
            label: discipline.name,
            color: colors.disciplineColor(discipline.colorIndex),
            isSelected: discipline.id == selected?.id,
            onPressed: () => onSelected(discipline.id),
          ),
      ],
      builder: (context, controller, _) => ChoiceChip(
        selected: selected != null,
        showCheckmark: false,
        tooltip: s.activitiesFilterDiscipline,
        avatar: selected == null
            ? Icon(Icons.filter_list_rounded, color: colors.textSecondary)
            : _ColorDot(colors.disciplineColor(selected.colorIndex)),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                selected?.name ?? s.activitiesAllDisciplines,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.arrow_drop_down_rounded, size: 20),
          ],
        ),
        onSelected: (_) =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

class _DisciplineOption extends StatelessWidget {
  final String label;
  final Color? color;
  final bool isSelected;
  final VoidCallback onPressed;

  const _DisciplineOption({
    required this.label,
    this.color,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final color = this.color;

    return MenuItemButton(
      onPressed: onPressed,
      // As wide as the icon of the first option, so all names line up.
      leadingIcon: color == null
          ? const Icon(Icons.filter_list_off_rounded)
          : SizedBox.square(
              dimension: 24,
              child: Center(child: _ColorDot(color)),
            ),
      trailingIcon: isSelected ? const Icon(Icons.check_rounded) : null,
      child: ConstrainedBox(
        // Long names wrap instead of stretching the menu past the screen.
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.6,
        ),
        child: Text(label, style: context.typography.body),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  final Color color;

  const _ColorDot(this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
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
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ActivityTile({
    required this.activity,
    required this.color,
    required this.daysUntil,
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
                      CountdownTag(daysUntil: daysUntil),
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
      // Closes on a tap on the bottom bar too, instead of staying open on a
      // hidden tab.
      useRootNavigator: true,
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

/// Some locales abbreviate with a trailing dot ("dez."), which is noise here.
String _dateText(
  BuildContext context,
  DateFormat Function(String locale) format,
  DateTime date,
) {
  final locale = Localizations.localeOf(context).toString();
  return format(locale).format(date).replaceAll('.', '');
}
