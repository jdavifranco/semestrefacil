import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di/di_setup.dart';
import 'syllabus_upload_bloc.dart';
import 'syllabus_upload_screen.dart';

class SyllabusUploadEntry extends StatelessWidget {
  static const path = '/syllabus-upload';

  const SyllabusUploadEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SyllabusUploadBloc>(
      create: (_) => SyllabusUploadBloc(getIt(), getIt()),
      child: const SyllabusUploadScreen(),
    );
  }
}
