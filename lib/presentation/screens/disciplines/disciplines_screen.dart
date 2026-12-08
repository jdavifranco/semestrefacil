import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../../domain/disciplines/models/discipline.dart';
import '../../../generated/l10n.dart';
import '../../widgets/centered_message.dart';
import '../../widgets/default_snackbar.dart';
import '../../widgets/discipline_sheet.dart';
import '../../widgets/error_view.dart';
import '../syllabus_upload/syllabus_upload_entry.dart';
import 'disciplines_bloc.dart';
import 'disciplines_effect.dart';
import 'disciplines_state.dart';

class DisciplinesScreen extends StatefulWidget {
  const DisciplinesScreen({super.key});

  @override
  State<DisciplinesScreen> createState() => _DisciplinesScreenState();
}

class _DisciplinesScreenState extends State<DisciplinesScreen> {
  late final DisciplinesBloc _bloc;
  StreamSubscription<DisciplinesEffect>? _effectSubscription;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<DisciplinesBloc>(context);
    _effectSubscription = _bloc.effectStream.listen(_handleEffect);
  }

  @override
  void dispose() {
    _effectSubscription?.cancel();
    super.dispose();
  }

  void _handleEffect(DisciplinesEffect effect) {
    if (!mounted) return;
    final s = S.of(context);
    final (message, variant) = switch (effect) {
      DisciplinesErrorEffect() => (
        effect.message ?? s.somethingWentWrong,
        AppSnackBarVariant.error,
      ),
      DisciplineNameInUseEffect() => (
        s.disciplineNameInUse,
        AppSnackBarVariant.error,
      ),
      DisciplineCreatedEffect() => (
        s.disciplineCreated,
        AppSnackBarVariant.success,
      ),
      DisciplineSavedEffect() => (
        s.disciplineSaved,
        AppSnackBarVariant.success,
      ),
      DisciplineDeletedEffect() => (
        s.disciplineDeleted,
        AppSnackBarVariant.success,
      ),
    };
    AppSnackBar.show(context, message, variant: variant);
  }

  Future<void> _add() async {
    final input = await showDisciplineSheet(
      context,
      disciplines: _bloc.state.disciplines,
    );
    if (!mounted || input == null) return;
    await _bloc.add(name: input.name, colorIndex: input.colorIndex);
  }

  Future<void> _edit(Discipline discipline) async {
    final input = await showDisciplineSheet(
      context,
      discipline: discipline,
      disciplines: _bloc.state.disciplines,
    );
    if (!mounted || input == null) return;
    await _bloc.edit(
      discipline,
      name: input.name,
      colorIndex: input.colorIndex,
    );
  }

  Future<void> _delete(Discipline discipline) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(
        discipline: discipline,
        activityCount: _bloc.state.activityCountOf(discipline),
      ),
    );
    if (!mounted || isConfirmed != true) return;
    await _bloc.delete(discipline);
  }

  void _addSyllabus() => context.push(SyllabusUploadEntry.path);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.disciplinesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add_rounded),
        label: Text(s.disciplinesAdd),
      ),
      body: BlocBuilder<DisciplinesBloc, DisciplinesState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.hasError) {
            return ErrorView(onRetry: _bloc.init);
          }
          if (state.disciplines.isEmpty) {
            return _DisciplinesEmpty(onAddSyllabus: _addSyllabus);
          }
          return ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              // Clears the floating button.
              88 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              for (final discipline in state.disciplines)
                Padding(
                  key: ValueKey(discipline.id),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DisciplineTile(
                    discipline: discipline,
                    activityCount: state.activityCountOf(discipline),
                    onEdit: () => _edit(discipline),
                    onDelete: () => _delete(discipline),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _DisciplinesEmpty extends StatelessWidget {
  final VoidCallback onAddSyllabus;

  const _DisciplinesEmpty({required this.onAddSyllabus});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return CenteredMessage(
      children: [
        Icon(
          Icons.school_outlined,
          size: 48,
          color: context.colors.textSecondary,
        ),
        const SizedBox(height: 16),
        Text(
          s.disciplinesEmptyTitle,
          textAlign: TextAlign.center,
          style: context.typography.title,
        ),
        const SizedBox(height: 8),
        Text(
          s.disciplinesEmptyMessage,
          textAlign: TextAlign.center,
          style: context.typography.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: onAddSyllabus,
          child: Text(s.activitiesAddSyllabus),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _DisciplineTile extends StatelessWidget {
  final Discipline discipline;
  final int activityCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DisciplineTile({
    required this.discipline,
    required this.activityCount,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;

    return Material(
      color: colors.surfaceColor,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.borderColor),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: colors.disciplineColor(discipline.colorIndex),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      discipline.name,
                      style: typography.body.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.activitiesCount(activityCount),
                      style: typography.caption,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<VoidCallback>(
                tooltip: s.disciplineOptions(discipline.name),
                onSelected: (action) => action(),
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: colors.textSecondary,
                ),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: onEdit,
                    child: Text(s.disciplineEdit, style: typography.body),
                  ),
                  PopupMenuItem(
                    value: onDelete,
                    child: Text(
                      s.disciplineDelete,
                      style: typography.body.copyWith(color: colors.error),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _DeleteDialog extends StatelessWidget {
  final Discipline discipline;
  final int activityCount;

  const _DeleteDialog({required this.discipline, required this.activityCount});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;

    return AlertDialog(
      scrollable: true,
      title: Text(
        s.disciplineDeleteTitle(discipline.name),
        style: typography.title,
      ),
      content: Text(
        s.disciplineDeleteMessage(activityCount),
        style: typography.body.copyWith(color: colors.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(s.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: colors.error),
          child: Text(s.disciplineDelete),
        ),
      ],
    );
  }
}
