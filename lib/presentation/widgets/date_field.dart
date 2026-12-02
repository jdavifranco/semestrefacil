import 'package:flutter/material.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../generated/l10n.dart';

/// Looks like a text field and opens a date picker when tapped.
class DateField extends StatelessWidget {
  /// The chosen date, or null when there is none yet.
  final String? text;
  final VoidCallback onTap;
  final String? errorText;

  const DateField({
    super.key,
    required this.text,
    required this.onTap,
    required this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: InputDecoration(
            errorText: errorText,
            suffixIcon: Icon(
              Icons.calendar_today_rounded,
              size: 20,
              color: colors.textSecondary,
            ),
          ),
          child: Text(
            text ?? S.of(context).activityFormDateHint,
            style: context.typography.body.copyWith(
              color: text == null ? colors.textSecondary : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
