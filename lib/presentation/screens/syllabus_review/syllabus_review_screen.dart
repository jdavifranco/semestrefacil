import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../../domain/syllabus/models/syllabus_draft.dart';
import '../../../generated/l10n.dart';
import '../../widgets/activity_type_display.dart';
import '../../widgets/bottom_action_bar.dart';
import '../../widgets/date_field.dart';
import '../../widgets/default_snackbar.dart';
import 'syllabus_review_bloc.dart';
import 'syllabus_review_effect.dart';
import 'syllabus_review_state.dart';

class SyllabusReviewScreen extends StatefulWidget {
  const SyllabusReviewScreen({super.key});

  @override
  State<SyllabusReviewScreen> createState() => _SyllabusReviewScreenState();
}

class _SyllabusReviewScreenState extends State<SyllabusReviewScreen> {
  late final SyllabusReviewBloc _bloc;
  late final TextEditingController _nameController;
  StreamSubscription<SyllabusReviewEffect>? _effectSubscription;

  @override
  void initState() {
    super.initState();
    _bloc = BlocProvider.of<SyllabusReviewBloc>(context);
    _nameController = TextEditingController(text: _bloc.state.disciplineName);
    _effectSubscription = _bloc.effectStream.listen(_handleEffect);
  }

  @override
  void dispose() {
    _effectSubscription?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  void _handleEffect(SyllabusReviewEffect effect) {
    if (!mounted) return;
    switch (effect) {
      case SyllabusReviewSavedEffect():
        AppSnackBar.show(
          context,
          S.of(context).reviewSaved(effect.count, effect.disciplineName),
          variant: AppSnackBarVariant.success,
        );
        context.pop(effect.count);
      case SyllabusReviewErrorEffect():
        AppSnackBar.show(
          context,
          effect.message ?? S.of(context).somethingWentWrong,
          variant: AppSnackBarVariant.error,
        );
    }
  }

  Future<void> _edit(int index, SuggestedActivity activity) async {
    final edited = await showModalBottomSheet<SuggestedActivity>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _EditSheet(activity: activity),
    );
    if (!mounted || edited == null) return;
    _bloc.edit(index, edited);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return BlocBuilder<SyllabusReviewBloc, SyllabusReviewState>(
      builder: (context, state) {
        final selectedCount = state.selectedCount;

        return Scaffold(
          appBar: AppBar(title: Text(s.reviewTitle)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const _Intro(),
              const SizedBox(height: 24),
              _Field(
                label: s.reviewDiscipline,
                child: TextField(
                  controller: _nameController,
                  onChanged: _bloc.changeDisciplineName,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  maxLength: 80,
                  style: context.typography.body,
                  decoration: InputDecoration(
                    counterText: '',
                    errorText: state.showErrors && state.isNameMissing
                        ? s.reviewDisciplineRequired
                        : null,
                    helperText: state.existingDiscipline == null
                        ? null
                        : s.reviewDisciplineExisting,
                    helperMaxLines: 3,
                  ),
                ),
              ),
              Text(
                s.reviewSelectedCount(selectedCount, state.items.length),
                style: context.typography.subtitle,
              ),
              const SizedBox(height: 12),
              for (final (index, item) in state.items.indexed)
                Padding(
                  key: ValueKey(index),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SuggestionTile(
                    item: item,
                    onToggle: () => _bloc.toggle(index),
                    onEdit: () => _edit(index, item.activity),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: BottomActionBar(
            label: s.reviewSave(selectedCount),
            onPressed: state.isSaving || selectedCount == 0 ? null : _bloc.save,
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.fact_check_outlined, size: 20, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              S.of(context).reviewIntro,
              style: context.typography.body,
            ),
          ),
        ],
      ),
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

class _SuggestionTile extends StatelessWidget {
  final ReviewItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  const _SuggestionTile({
    required this.item,
    required this.onToggle,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final colors = context.colors;
    final typography = context.typography;
    final locale = Localizations.localeOf(context).toString();
    final activity = item.activity;
    final otherDates = activity.otherDates;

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
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: item.isSelected,
                onChanged: (_) => onToggle(),
                semanticLabel: s.reviewInclude(activity.title),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.title,
                        style: typography.body.copyWith(
                          fontWeight: FontWeight.w500,
                          color: item.isSelected
                              ? colors.textPrimary
                              : colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            activity.type.icon,
                            size: 16,
                            color: colors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${activity.type.label(s)} · '
                              '${DateFormat.yMMMEd(locale).format(activity.date)}',
                              style: typography.caption,
                            ),
                          ),
                        ],
                      ),
                      if (otherDates.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 16,
                              color: colors.warning,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                s.reviewOtherDates(
                                  otherDates
                                      .map(DateFormat.Md(locale).format)
                                      .join(', '),
                                ),
                                style: typography.caption.copyWith(
                                  color: colors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: onEdit,
                tooltip: s.reviewEdit(activity.title),
                icon: Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

/// Pops with the corrected activity, or null when dismissed.
class _EditSheet extends StatefulWidget {
  final SuggestedActivity activity;

  const _EditSheet({required this.activity});

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late var _type = widget.activity.type;
  late var _date = widget.activity.date;
  late final _titleController = TextEditingController(
    text: widget.activity.title,
  );
  var _showErrors = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showActivityDatePicker(context, current: _date);
    if (!mounted || date == null) return;
    setState(() => _date = date);
  }

  void _done() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _showErrors = true);
      return;
    }
    // Checked by the student, so the syllabus's other dates no longer need a
    // warning.
    Navigator.of(
      context,
    ).pop(SuggestedActivity(type: _type, title: title, date: _date));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final locale = Localizations.localeOf(context).toString();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16,
      ).copyWith(bottom: 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.reviewEditTitle, style: context.typography.title),
          const SizedBox(height: 24),
          _Field(
            label: s.activityFormType,
            child: ActivityTypeChips(
              selected: _type,
              onSelected: (type) => setState(() => _type = type),
            ),
          ),
          _Field(
            label: s.activityFormName,
            child: TextField(
              controller: _titleController,
              onChanged: (_) {
                if (_showErrors) setState(() {});
              },
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 80,
              style: context.typography.body,
              decoration: InputDecoration(
                counterText: '',
                errorText: _showErrors && _titleController.text.trim().isEmpty
                    ? s.activityFormNameRequired
                    : null,
              ),
            ),
          ),
          _Field(
            label: s.activityFormDate,
            child: DateField(
              text: DateFormat.yMMMMEEEEd(locale).format(_date),
              onTap: _pickDate,
              errorText: null,
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _done,
              child: Text(s.reviewEditDone),
            ),
          ),
        ],
      ),
    );
  }
}
