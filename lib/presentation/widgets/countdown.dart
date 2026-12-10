import 'package:flutter/material.dart';

import '../../generated/l10n.dart';
import '../theme/extensions.dart';

/// How many days ahead a date still counts as near, as on the "next 7 days"
/// board of the activities list.
const nearDays = 7;

bool isNearDay(int daysUntil) => daysUntil >= 0 && daysUntil <= nearDays;

String countdownLabel(S s, int daysUntil) => switch (daysUntil) {
  < 0 => s.activityPast,
  0 => s.activityToday,
  1 => s.activityTomorrow,
  _ => s.activityInDays(daysUntil),
};

/// How far an activity is from today: a strong tag on the day itself, a light
/// one while it is near, and plain text otherwise.
class CountdownTag extends StatelessWidget {
  final int daysUntil;

  const CountdownTag({super.key, required this.daysUntil});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = countdownLabel(S.of(context), daysUntil);

    if (daysUntil == 0) {
      return TagLabel(
        label: label,
        background: colors.secondary,
        foreground: colors.onSecondary,
      );
    }
    if (isNearDay(daysUntil)) {
      return TagLabel(
        label: label,
        background: colors.secondary.withValues(alpha: 0.2),
        foreground: colors.textPrimary,
      );
    }
    return Text(label, style: context.typography.caption);
  }
}

class TagLabel extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const TagLabel({
    super.key,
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
