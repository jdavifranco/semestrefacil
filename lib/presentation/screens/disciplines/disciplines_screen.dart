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
import '../discipline_photos/discipline_photos_entry.dart';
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

  /// Asks how: from the syllabus, which brings the dates along, or with only
  /// a name and a color.
  Future<void> _add() async {
    final way = await showModalBottomSheet<_NewDisciplineWay>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _NewDisciplineSheet(),
    );
    if (!mounted || way == null) return;
    switch (way) {
      case _NewDisciplineWay.fromSyllabus:
        _addSyllabus();
      case _NewDisciplineWay.manually:
        await _create();
    }
  }

  Future<void> _create() async {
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
        photoCount: _bloc.state.photoCountOf(discipline),
      ),
    );
    if (!mounted || isConfirmed != true) return;
    await _bloc.delete(discipline);
  }

  void _addSyllabus() => context.push(SyllabusUploadEntry.path);

  void _openPhotos(Discipline discipline) =>
      context.push(DisciplinePhotosEntry.location(discipline.id));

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
                    photoCount: state.photoCountOf(discipline),
                    onOpenPhotos: () => _openPhotos(discipline),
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
  final int photoCount;
  final VoidCallback onOpenPhotos;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DisciplineTile({
    required this.discipline,
    required this.activityCount,
    required this.photoCount,
    required this.onOpenPhotos,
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
                    const SizedBox(height: 8),
                    // On sight and with its name, not behind the menu.
                    OutlinedButton.icon(
                      onPressed: onOpenPhotos,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: Text(s.photosCount(photoCount)),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<VoidCallback>(
                // Closes on a tap on the bottom bar too, instead of staying
                // open on a hidden tab.
                useRootNavigator: true,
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
  final int photoCount;

  const _DeleteDialog({
    required this.discipline,
    required this.activityCount,
    required this.photoCount,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;
    final messageStyle = typography.body.copyWith(color: colors.textSecondary);

    return AlertDialog(
      scrollable: true,
      title: Text(
        s.disciplineDeleteTitle(discipline.name),
        style: typography.title,
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(s.disciplineDeleteMessage(activityCount), style: messageStyle),
          if (photoCount > 0) ...[
            const SizedBox(height: 12),
            Text(s.disciplineDeletePhotos(photoCount), style: messageStyle),
          ],
        ],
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

// ---------------------------------------------------------------------------

enum _NewDisciplineWay { fromSyllabus, manually }

/// The ways to add a discipline. The syllabus comes first: it also brings the
/// dates of the exams and assignments.
class _NewDisciplineSheet extends StatelessWidget {
  const _NewDisciplineSheet();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    void choose(_NewDisciplineWay way) => Navigator.of(context).pop(way);

    return SingleChildScrollView(
      // Clear of the system's gesture bar, which the sheet runs under.
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.disciplinesAdd, style: context.typography.title),
          const SizedBox(height: 16),
          _WayOption(
            icon: Icons.upload_file_rounded,
            title: s.disciplinesAddFromSyllabus,
            hint: s.disciplinesAddFromSyllabusHint,
            onTap: () => choose(_NewDisciplineWay.fromSyllabus),
          ),
          const SizedBox(height: 12),
          _WayOption(
            icon: Icons.edit_outlined,
            title: s.disciplinesAddManually,
            hint: s.disciplinesAddManuallyHint,
            onTap: () => choose(_NewDisciplineWay.manually),
          ),
        ],
      ),
    );
  }
}

class _WayOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  const _WayOption({
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;

    return Material(
      color: colors.surfaceColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.borderColor),
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colors.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: typography.body.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(hint, style: typography.caption),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
