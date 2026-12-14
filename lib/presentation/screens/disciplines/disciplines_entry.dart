import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di/di_setup.dart';
import 'disciplines_bloc.dart';
import 'disciplines_screen.dart';

class DisciplinesEntry extends StatelessWidget {
  static const path = '/disciplines';

  const DisciplinesEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DisciplinesBloc>(
      create: (_) => DisciplinesBloc(
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
      )..init(),
      child: const DisciplinesScreen(),
    );
  }
}
