import 'package:flutter/material.dart';

import 'reminders_screen.dart';

/// Has no bloc of its own: the reminders are kept by the app's RemindersBloc,
/// open or not.
class RemindersEntry extends StatelessWidget {
  static const path = '/reminders';

  const RemindersEntry({super.key});

  @override
  Widget build(BuildContext context) => const RemindersScreen();
}
