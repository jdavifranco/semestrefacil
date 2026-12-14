import 'package:flutter/material.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../domain/disciplines/models/discipline.dart';
import '../../generated/l10n.dart';

/// What the student filled in the sheet.
typedef DisciplineInput = ({String name, int colorIndex});

/// Opens the sheet to create a discipline, or to edit [discipline]. Pops with
/// what was filled in, or null when dismissed.
///
/// [disciplines] are the ones the student already has, so a name is never
/// used twice.
Future<DisciplineInput?> showDisciplineSheet(
  BuildContext context, {
  Discipline? discipline,
  required List<Discipline> disciplines,
}) {
  return showModalBottomSheet<DisciplineInput>(
    context: context,
    // Over the bottom bar too, which would otherwise stay usable beside it.
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) =>
        _DisciplineSheet(discipline: discipline, disciplines: disciplines),
  );
}

/// What the screen reader calls each color, in the palette's order.
const _colorNames = ['green', 'blue', 'red', 'purple', 'amber', 'teal'];

class _DisciplineSheet extends StatefulWidget {
  final Discipline? discipline;
  final List<Discipline> disciplines;

  const _DisciplineSheet({required this.discipline, required this.disciplines});

  @override
  State<_DisciplineSheet> createState() => _DisciplineSheetState();
}

class _DisciplineSheetState extends State<_DisciplineSheet> {
  late final _nameController = TextEditingController(
    text: widget.discipline?.name,
  );
  late var _colorIndex =
      (widget.discipline?.colorIndex ?? nextColorIndex(widget.disciplines)) %
      Discipline.colorCount;
  var _showErrors = false;

  bool get _isEditing => widget.discipline != null;

  String get _name => _nameController.text.trim();

  bool get _isNameInUse => widget.disciplines.any(
    (other) => other.id != widget.discipline?.id && other.isNamed(_name),
  );

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _done() {
    if (_name.isEmpty || _isNameInUse) {
      setState(() => _showErrors = true);
      return;
    }
    Navigator.of(context).pop((name: _name, colorIndex: _colorIndex));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final typography = context.typography;
    // A name in use is flagged as soon as it is typed; a missing one only
    // after trying to save.
    final nameError = _isNameInUse
        ? s.disciplineNameInUse
        : _showErrors && _name.isEmpty
        ? s.disciplineNameRequired
        : null;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isEditing ? s.disciplineSheetEditTitle : s.disciplinesAdd,
            style: typography.title,
          ),
          const SizedBox(height: 24),
          _Label(s.disciplineName),
          TextField(
            controller: _nameController,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _done(),
            autofocus: !_isEditing,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            maxLength: 80,
            style: typography.body,
            decoration: InputDecoration(
              hintText: s.disciplineNameHint,
              counterText: '',
              errorText: nameError,
              errorMaxLines: 3,
            ),
          ),
          const SizedBox(height: 24),
          _Label(s.disciplineColor),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var index = 0; index < Discipline.colorCount; index++)
                _ColorOption(
                  index: index,
                  isSelected: index == _colorIndex,
                  onTap: () => setState(() => _colorIndex = index),
                ),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _done,
              child: Text(_isEditing ? s.disciplineSave : s.disciplineCreate),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: context.typography.body.copyWith(fontWeight: FontWeight.w500),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _ColorOption extends StatelessWidget {
  final int index;
  final bool isSelected;
  final VoidCallback onTap;

  const _ColorOption({
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = colors.disciplineColor(index);

    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      label: S.of(context).disciplineColorName(_colorNames[index]),
      // Replaces the circle's own semantics, so the tap has to be given back.
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: Container(
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: isSelected
                ? Icon(Icons.check_rounded, size: 20, color: colors.onPrimary)
                : null,
          ),
        ),
      ),
    );
  }
}
