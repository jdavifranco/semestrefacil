import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/reminders/models/reminder.dart';
import '../../generated/l10n.dart';
import '../blocs/reminders_bloc/reminders_bloc.dart';
import 'activity_type_display.dart';
import 'countdown.dart';

/// Keeps the reminders up to date while the app is open, in its language.
/// Wraps every page, below the localizations.
class RemindersKeeper extends StatefulWidget {
  final Widget child;

  const RemindersKeeper({super.key, required this.child});

  @override
  State<RemindersKeeper> createState() => _RemindersKeeperState();
}

class _RemindersKeeperState extends State<RemindersKeeper> {
  late final RemindersBloc _bloc = BlocProvider.of<RemindersBloc>(context);
  late final AppLifecycleListener _lifecycleListener;
  S? _strings;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _bloc.refresh);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = S.of(context);
    if (s == _strings) return;
    _strings = s;
    _bloc.start((reminder) => describeReminder(s, reminder));
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// "Amanhã: Prova 1" over "Prova · Cálculo I".
ReminderMessage describeReminder(S s, Reminder reminder) {
  final activity = reminder.activity;
  return ReminderMessage(
    title: '${countdownLabel(s, reminder.leadDays)}: ${activity.title}',
    body: '${activity.type.label(s)} · ${activity.discipline.name}',
  );
}
