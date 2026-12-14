import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../../domain/reminders/models/reminder.dart';
import '../../../domain/reminders/models/reminder_settings.dart';
import '../../../generated/l10n.dart';
import '../../blocs/reminders_bloc/reminders_bloc.dart';
import '../../blocs/reminders_bloc/reminders_state.dart';
import '../../widgets/reminders_card.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late final RemindersBloc _bloc = BlocProvider.of<RemindersBloc>(context);

  Future<void> _pickTime(int minuteOfDay) async {
    final time = await showTimePicker(
      context: context,
      initialTime: timeOfDay(minuteOfDay),
    );
    if (!mounted || time == null) return;
    await _bloc.changeTime(time.hour * 60 + time.minute);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.remindersTitle)),
      body: BlocBuilder<RemindersBloc, RemindersState>(
        builder: (context, state) {
          final settings = state.settings;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              if (state.isBlocked) ...[
                RemindersBlockedCard(onOpenSettings: _bloc.openPhoneSettings),
                const SizedBox(height: 16),
              ],
              _Panel(
                child: SwitchListTile(
                  value: settings.isOn,
                  onChanged: (isOn) => isOn ? _bloc.turnOn() : _bloc.turnOff(),
                  title: Text(
                    s.remindersSwitch,
                    style: context.typography.subtitle,
                  ),
                  subtitle: Text(
                    s.remindersSwitchHint,
                    style: context.typography.caption,
                  ),
                ),
              ),
              if (settings.isOn) ...[
                const SizedBox(height: 24),
                Text(s.remindersWhen, style: context.typography.subtitle),
                const SizedBox(height: 12),
                _Panel(
                  child: Column(
                    children: [
                      for (final days in ReminderSettings.leadDayOptions)
                        CheckboxListTile(
                          value: settings.leadDays.contains(days),
                          // At least one stays checked.
                          onChanged:
                              settings.leadDays.length == 1 &&
                                  settings.leadDays.contains(days)
                              ? null
                              : (_) => _bloc.toggleLeadDays(days),
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            leadDaysLabel(s, days),
                            style: context.typography.body,
                          ),
                        ),
                      Divider(height: 1, color: context.colors.borderColor),
                      ListTile(
                        onTap: () => _pickTime(settings.minuteOfDay),
                        leading: Icon(
                          Icons.schedule_rounded,
                          color: context.colors.textSecondary,
                        ),
                        title: Text(
                          s.remindersTime,
                          style: context.typography.body,
                        ),
                        trailing: Text(
                          timeOfDay(settings.minuteOfDay).format(context),
                          style: context.typography.subtitle.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!state.isBlocked) ...[
                  const SizedBox(height: 24),
                  _Next(state: state),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------

/// The next reminder, so the student can tell that they are working.
class _Next extends StatelessWidget {
  final RemindersState state;

  const _Next({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final next = state.scheduled.firstOrNull;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          state.hasError
              ? Icons.error_outline_rounded
              : Icons.notifications_active_outlined,
          size: 18,
          color: state.hasError ? colors.error : colors.textSecondary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            switch (next) {
              _ when state.hasError => s.remindersFailed,
              null => s.remindersNone,
              final next => _text(context, s, next),
            },
            style: context.typography.caption.copyWith(
              color: state.hasError ? colors.error : null,
            ),
          ),
        ),
      ],
    );
  }

  String _text(BuildContext context, S s, Reminder next) {
    final locale = Localizations.localeOf(context).toString();
    return s.remindersNext(
      next.activity.title,
      DateFormat.MMMEd(locale).format(next.time),
      TimeOfDay.fromDateTime(next.time).format(context),
    );
  }
}

// ---------------------------------------------------------------------------

class _Panel extends StatelessWidget {
  final Widget child;

  const _Panel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surfaceColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: context.colors.borderColor),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}
