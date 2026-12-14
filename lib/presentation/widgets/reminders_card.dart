import 'package:flutter/material.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../domain/reminders/models/reminder_settings.dart';
import '../../generated/l10n.dart';

TimeOfDay timeOfDay(int minuteOfDay) =>
    TimeOfDay(hour: minuteOfDay ~/ 60, minute: minuteOfDay % 60);

String leadDaysLabel(S s, int days) => switch (days) {
  0 => s.remindersLeadSameDay,
  1 => s.remindersLeadDayBefore,
  7 => s.remindersLeadWeek,
  _ => s.remindersLeadDays(days),
};

/// Offers the reminders before Android asks for its permission, so the student
/// knows what it is for. Android only asks twice.
class RemindersOfferCard extends StatelessWidget {
  final ReminderSettings settings;
  final VoidCallback onAccept;
  final VoidCallback onRefuse;

  const RemindersOfferCard({
    super.key,
    required this.settings,
    required this.onAccept,
    required this.onRefuse,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return _Card(
      icon: Icons.notifications_active_outlined,
      color: context.colors.primary,
      title: s.remindersOfferTitle,
      message: s.remindersOfferMessage(
        timeOfDay(settings.minuteOfDay).format(context),
      ),
      actions: [
        ElevatedButton(onPressed: onAccept, child: Text(s.remindersTurnOn)),
        TextButton(onPressed: onRefuse, child: Text(s.remindersNotNow)),
      ],
    );
  }
}

/// For when the reminders are on, but the phone doesn't let them show.
class RemindersBlockedCard extends StatelessWidget {
  final VoidCallback onOpenSettings;

  const RemindersBlockedCard({super.key, required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return _Card(
      icon: Icons.notifications_off_outlined,
      color: context.colors.warning,
      title: s.remindersBlockedTitle,
      message: s.remindersBlockedMessage,
      actions: [
        OutlinedButton(
          onPressed: onOpenSettings,
          child: Text(s.remindersOpenSettings),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _Card extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String message;
  final List<Widget> actions;

  const _Card({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        border: Border.all(color: color.withValues(alpha: 0.24)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.typography.subtitle),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: context.typography.body.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: actions),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
