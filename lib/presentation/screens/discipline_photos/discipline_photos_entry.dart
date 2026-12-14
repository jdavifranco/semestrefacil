import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di/di_setup.dart';
import 'discipline_photos_bloc.dart';
import 'discipline_photos_screen.dart';

class DisciplinePhotosEntry extends StatelessWidget {
  static const path = '/disciplines/:$idParameter/photos';
  static const idParameter = 'disciplineId';

  static String location(String disciplineId) =>
      '/disciplines/${Uri.encodeComponent(disciplineId)}/photos';

  final String disciplineId;

  const DisciplinePhotosEntry({super.key, required this.disciplineId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DisciplinePhotosBloc>(
      create: (_) => DisciplinePhotosBloc(
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        disciplineId: disciplineId,
      )..init(),
      child: const DisciplinePhotosScreen(),
    );
  }
}
