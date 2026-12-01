import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'home_bloc.dart';
import 'home_screen.dart';

class HomeEntry extends StatelessWidget {
  static const path = '/';

  const HomeEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeBloc>(
      create: (_) => HomeBloc()..init(),
      child: const HomeScreen(),
    );
  }
}
