import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../../generated/l10n.dart';
import '../../constants/app_images.dart';
import '../../widgets/centered_message.dart';
import '../../widgets/default_snackbar.dart';
import '../../widgets/error_view.dart';
import '../activities/activities_entry.dart';
import '../calendar/calendar_entry.dart';
import '../disciplines/disciplines_entry.dart';
import '../syllabus_upload/syllabus_upload_entry.dart';
import 'home_bloc.dart';
import 'home_effect.dart';
import 'home_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeBloc _bloc;
  StreamSubscription<HomeEffect>? _effectSubscription;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<HomeBloc>(context);
    _effectSubscription = _bloc.effectStream.listen(_handleEffect);
  }

  @override
  void dispose() {
    _effectSubscription?.cancel();
    super.dispose();
  }

  void _handleEffect(HomeEffect effect) {
    if (!mounted) return;
    switch (effect) {
      case HomeErrorEffect():
        AppSnackBar.show(
          context,
          effect.message ?? S.of(context).somethingWentWrong,
          variant: AppSnackBarVariant.error,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.of(context).appTitle)),
      body: SafeArea(
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.hasError) {
              return ErrorView(message: state.error, onRetry: _bloc.init);
            }
            return const _HomeWelcome();
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _HomeWelcome extends StatelessWidget {
  const _HomeWelcome();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return CenteredMessage(
      children: [
        Image.asset(
          AppImages.logo,
          width: 120,
          height: 120,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: 24),
        Text(
          s.homeTitle,
          textAlign: TextAlign.center,
          style: context.typography.title,
        ),
        const SizedBox(height: 8),
        Text(
          s.homeMessage,
          textAlign: TextAlign.center,
          style: context.typography.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => context.go(SyllabusUploadEntry.path),
            child: Text(s.homeAddSyllabus),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => context.go(ActivitiesEntry.path),
            child: Text(s.homeSeeActivities),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => context.go(CalendarEntry.path),
            child: Text(s.homeSeeCalendar),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => context.go(DisciplinesEntry.path),
            child: Text(s.homeSeeDisciplines),
          ),
        ),
      ],
    );
  }
}
