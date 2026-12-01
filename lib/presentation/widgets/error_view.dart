import 'package:flutter/material.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../generated/l10n.dart';
import 'centered_message.dart';

class ErrorView extends StatelessWidget {
  /// Falls back to a generic localized message when null.
  final String? message;
  final VoidCallback onRetry;

  const ErrorView({super.key, this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return CenteredMessage(
      children: [
        Icon(
          Icons.error_outline_rounded,
          size: 48,
          color: context.colors.error,
        ),
        const SizedBox(height: 16),
        Text(
          message ?? s.somethingWentWrong,
          textAlign: TextAlign.center,
          style: context.typography.body,
        ),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: onRetry, child: Text(s.tryAgain)),
      ],
    );
  }
}
