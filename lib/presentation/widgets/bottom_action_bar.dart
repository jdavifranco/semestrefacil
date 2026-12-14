import 'package:flutter/material.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

/// Keeps a screen's main action within reach of the thumb, and above the
/// keyboard. Goes in [Scaffold.bottomNavigationBar], so snackbars show above it
/// instead of covering the button.
class BottomActionBar extends StatelessWidget {
  final String label;

  /// The action is disabled when null.
  final VoidCallback? onPressed;

  /// Shown above the button.
  final String? message;

  const BottomActionBar({
    super.key,
    required this.label,
    required this.onPressed,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final message = this.message;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceColor,
        border: Border(top: BorderSide(color: colors.borderColor)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(
            16,
          ).copyWith(bottom: 16 + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message != null) ...[
                Text(
                  message,
                  textAlign: TextAlign.center,
                  // A long name must not take the room of the screen above.
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.typography.subtitle,
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onPressed,
                  child: Text(label, textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
