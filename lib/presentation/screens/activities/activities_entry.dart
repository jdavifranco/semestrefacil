import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di/di_setup.dart';
import 'activities_bloc.dart';
import 'activities_screen.dart';

class ActivitiesEntry extends StatelessWidget {
  static const path = '/activities';

  const ActivitiesEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ActivitiesBloc>(
      create: (_) => ActivitiesBloc(getIt(), getIt())..init(),
      child: const ActivitiesScreen(),
    );
  }
}
