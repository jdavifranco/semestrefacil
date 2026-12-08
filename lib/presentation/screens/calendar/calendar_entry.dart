import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di/di_setup.dart';
import 'calendar_bloc.dart';
import 'calendar_screen.dart';

class CalendarEntry extends StatelessWidget {
  static const path = '/calendar';

  const CalendarEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CalendarBloc>(
      create: (_) => CalendarBloc(getIt())..init(),
      child: const CalendarScreen(),
    );
  }
}
