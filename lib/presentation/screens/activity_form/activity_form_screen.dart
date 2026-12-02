import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../../domain/disciplines/models/discipline.dart';
import '../../../generated/l10n.dart';
import '../../widgets/activity_type_display.dart';
import '../../widgets/bottom_action_bar.dart';
import '../../widgets/date_field.dart';
import '../../widgets/default_snackbar.dart';
import '../../widgets/discipline_sheet.dart';
import '../../widgets/error_view.dart';
import 'activity_form_bloc.dart';
import 'activity_form_effect.dart';
import 'activity_form_state.dart';

class ActivityFormScreen extends StatefulWidget {
  const ActivityFormScreen({super.key});

  @override
  State<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends State<ActivityFormScreen> {
  late final ActivityFormBloc _bloc;
  StreamSubscription<ActivityFormEffect>? _effectSubscription;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<ActivityFormBloc>(context);
    _effectSubscription = _bloc.effectStream.listen(_handleEffect);
  }

  @override
  void dispose() {
    _effectSubscription?.cancel();
    super.dispose();
  }

  void _handleEffect(ActivityFormEffect effect) {
    if (!mounted) return;
    final s = S.of(context);
    switch (effect) {
      case ActivityFormErrorEffect():
        AppSnackBar.show(
          context,
          effect.message ?? s.somethingWentWrong,
          variant: AppSnackBarVariant.error,
        );
      case ActivitySavedEffect():
        AppSnackBar.show(
          context,
          s.activitySaved,
          variant: AppSnackBarVariant.success,
        );
        context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return BlocBuilder<ActivityFormBloc, ActivityFormState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              _bloc.isEditing
                  ? s.activityFormEditTitle
                  : s.activityFormNewTitle,
            ),
          ),
          body: switch (state) {
            _ when state.isLoading => const Center(
              child: CircularProgressIndicator(),
            ),
            _ when state.hasError => ErrorView(onRetry: _bloc.init),
            _ => _ActivityForm(state: state, bloc: _bloc),
          },
          bottomNavigationBar: state.isLoading || state.hasError
              ? null
              : BottomActionBar(
                  label: s.activityFormSave,
                  onPressed: state.isSaving ? null : _bloc.save,
                ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------

class _ActivityForm extends StatefulWidget {
  final ActivityFormState state;
  final ActivityFormBloc bloc;

  const _ActivityForm({required this.state, required this.bloc});

  @override
  State<_ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends State<_ActivityForm> {
  late final _titleController = TextEditingController(text: widget.state.title);

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showActivityDatePicker(
      context,
      current: widget.state.date,
    );
    if (!mounted || date == null) return;
    widget.bloc.changeDate(date);
  }

  Future<void> _addDiscipline() async {
    final input = await showDisciplineSheet(
      context,
      disciplines: widget.state.disciplines,
    );
    if (!mounted || input == null) return;
    await widget.bloc.addDiscipline(
      name: input.name,
      colorIndex: input.colorIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = widget.state;
    final bloc = widget.bloc;
    final date = state.date;
    final locale = Localizations.localeOf(context).toString();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _Field(
          label: s.activityFormType,
          child: ActivityTypeChips(
            selected: state.type,
            onSelected: bloc.changeType,
          ),
        ),
        _Field(
          label: s.activityFormName,
          child: TextField(
            controller: _titleController,
            onChanged: bloc.changeTitle,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 80,
            style: context.typography.body,
            decoration: InputDecoration(
              hintText: s.activityFormNameHint,
              counterText: '',
              errorText: state.showErrors && state.isTitleMissing
                  ? s.activityFormNameRequired
                  : null,
            ),
          ),
        ),
        _Field(
          label: s.activityFormDiscipline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DisciplineDropdown(
                disciplines: state.disciplines,
                selected: state.discipline,
                onSelected: bloc.changeDiscipline,
                errorText: state.showErrors && state.discipline == null
                    ? s.activityFormDisciplineRequired
                    : null,
              ),
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: _addDiscipline,
                icon: const Icon(Icons.add_rounded),
                label: Text(s.disciplinesAdd),
              ),
            ],
          ),
        ),
        _Field(
          label: s.activityFormDate,
          child: DateField(
            text: date == null
                ? null
                : DateFormat.yMMMMEEEEd(locale).format(date),
            onTap: _pickDate,
            errorText: state.showErrors && date == null
                ? s.activityFormDateRequired
                : null,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------

class _Field extends StatelessWidget {
  final String label;
  final Widget child;

  const _Field({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.typography.body.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _DisciplineDropdown extends StatelessWidget {
  final List<Discipline> disciplines;
  final Discipline? selected;
  final ValueChanged<Discipline?> onSelected;
  final String? errorText;

  const _DisciplineDropdown({
    required this.disciplines,
    required this.selected,
    required this.onSelected,
    required this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;

    // Keyed by id: disciplines read at different times are different objects.
    // With an aligned dropdown, the menu is as wide as the field and the field's
    // horizontal padding comes from the button.
    final hintStyle = typography.body.copyWith(color: colors.textSecondary);

    return ButtonTheme(
      alignedDropdown: true,
      child: DropdownButtonFormField<String>(
        // The field only reads its initial value: a new key shows a discipline
        // picked from outside the menu, as one just created.
        key: ValueKey(selected?.id),
        initialValue: selected?.id,
        onChanged: (id) => onSelected(
          disciplines.where((discipline) => discipline.id == id).firstOrNull,
        ),
        isExpanded: true,
        itemHeight: null,
        style: typography.body,
        hint: Text(S.of(context).activityFormDisciplineHint, style: hintStyle),
        // No disciplines, no menu to open.
        disabledHint: Text(
          S.of(context).activityFormNoDisciplines,
          style: hintStyle,
        ),
        borderRadius: BorderRadius.circular(12),
        decoration: InputDecoration(
          errorText: errorText,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
        items: [
          for (final discipline in disciplines)
            DropdownMenuItem(
              value: discipline.id,
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: colors.disciplineColor(discipline.colorIndex),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(discipline.name)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
