import 'package:flutter/material.dart';

import '../../domain/activities/models/activity.dart';
import '../../generated/l10n.dart';

extension ActivityTypeDisplay on ActivityType {
  IconData get icon => switch (this) {
    ActivityType.exam => Icons.edit_note_rounded,
    ActivityType.assignment => Icons.assignment_outlined,
    ActivityType.exerciseList => Icons.format_list_numbered_rounded,
    ActivityType.seminar => Icons.forum_outlined,
    ActivityType.presentation => Icons.co_present_outlined,
    ActivityType.other => Icons.event_note_outlined,
  };

  String label(S s) => switch (this) {
    ActivityType.exam => s.activityTypeExam,
    ActivityType.assignment => s.activityTypeAssignment,
    ActivityType.exerciseList => s.activityTypeExerciseList,
    ActivityType.seminar => s.activityTypeSeminar,
    ActivityType.presentation => s.activityTypePresentation,
    ActivityType.other => s.activityTypeOther,
  };
}

class ActivityTypeChips extends StatelessWidget {
  final ActivityType selected;
  final ValueChanged<ActivityType> onSelected;

  const ActivityTypeChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Wrap(
      spacing: 8,
      children: [
        for (final type in ActivityType.values)
          ChoiceChip(
            selected: type == selected,
            onSelected: (_) => onSelected(type),
            label: Text(type.label(s)),
          ),
      ],
    );
  }
}

/// The date picker for an activity, from a year ago to two years ahead.
/// Returns null when the student cancels.
Future<DateTime?> showActivityDatePicker(
  BuildContext context, {
  DateTime? current,
}) {
  final today = DateTime.now();
  final oldest = DateTime(today.year - 1, today.month, today.day);
  final newest = DateTime(today.year + 2, today.month, today.day);

  return showDatePicker(
    context: context,
    initialDate: current ?? today,
    // Widened when needed: the picker rejects a date outside its range.
    firstDate: current != null && current.isBefore(oldest) ? current : oldest,
    lastDate: current != null && current.isAfter(newest) ? current : newest,
  );
}
