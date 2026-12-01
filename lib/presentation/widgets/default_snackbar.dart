import 'package:flutter/material.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

enum AppSnackBarVariant { info, success, error }

class AppSnackBar {
  AppSnackBar._();

  static void show(
    BuildContext context,
    String message, {
    AppSnackBarVariant variant = AppSnackBarVariant.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          padding: EdgeInsets.zero,
          content: _AppSnackBarContent(message: message, variant: variant),
        ),
      );
  }
}

// ---------------------------------------------------------------------------

class _AppSnackBarContent extends StatelessWidget {
  final String message;
  final AppSnackBarVariant variant;

  const _AppSnackBarContent({required this.message, required this.variant});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (accentColor, icon) = switch (variant) {
      AppSnackBarVariant.error => (colors.error, Icons.error_rounded),
      AppSnackBarVariant.success => (
        colors.success,
        Icons.check_circle_rounded,
      ),
      AppSnackBarVariant.info => (colors.primary, Icons.info_rounded),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.borderColor),
        boxShadow: [
          BoxShadow(
            color: colors.shadowColor,
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: accentColor, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: context.typography.body)),
        ],
      ),
    );
  }
}
