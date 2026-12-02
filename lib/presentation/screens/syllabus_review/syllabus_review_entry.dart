import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../di/di_setup.dart';
import '../../../domain/syllabus/models/syllabus_draft.dart';
import 'syllabus_review_bloc.dart';
import 'syllabus_review_screen.dart';

/// Pops with the number of activities saved, or null when the student leaves
/// without saving.
class SyllabusReviewEntry extends StatelessWidget {
  static const path = '/syllabus-review';

  /// Passed as the route's `extra`.
  final SyllabusDraft draft;

  const SyllabusReviewEntry({super.key, required this.draft});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SyllabusReviewBloc>(
      create: (_) => SyllabusReviewBloc(getIt(), getIt(), draft: draft)..init(),
      child: const SyllabusReviewScreen(),
    );
  }
}
