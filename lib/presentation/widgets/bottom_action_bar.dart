import 'package:flutter/material.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

typedef BottomSecondaryAction = ({
  IconData icon,
  String label,
  VoidCallback? onPressed,
});

/// Keeps a screen's main action within reach of the thumb, and above the
/// keyboard. Goes in [Scaffold.bottomNavigationBar], so snackbars show above it
/// instead of covering the buttons.
class BottomActionBar extends StatelessWidget {
  final String label;

  /// The action is disabled when null.
  final VoidCallback? onPressed;

  /// Beside the label.
  final IconData? icon;

  /// Shown above the button.
  final String? message;

  /// An outlined button before the main one.
  final BottomSecondaryAction? secondary;

  const BottomActionBar({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.message,
    this.secondary,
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
          padding: const EdgeInsets.all(16)
              .copyWith(bottom: 16 + MediaQuery.viewInsetsOf(context).bottom),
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
              _Buttons(
                main: ElevatedButton.icon(
                  onPressed: onPressed,
                  icon: icon == null ? null : Icon(icon),
                  label: Text(label, textAlign: TextAlign.center),
                ),
                secondary: switch (secondary) {
                  null => null,
                  final secondary => OutlinedButton.icon(
                    onPressed: secondary.onPressed,
                    icon: Icon(secondary.icon),
                    label: Text(secondary.label, textAlign: TextAlign.center),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _Buttons extends StatelessWidget {
  final Widget main;
  final Widget? secondary;

  const _Buttons({required this.main, required this.secondary});

  @override
  Widget build(BuildContext context) {
    final secondary = this.secondary;
    if (secondary == null) {
      return SizedBox(width: double.infinity, child: main);
    }
    // With a large font, side by side they would break the words.
    if (MediaQuery.textScalerOf(context).scale(10) > 13) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [main, const SizedBox(height: 8), secondary],
      );
    }
    return Row(
      children: [
        Expanded(child: secondary),
        const SizedBox(width: 12),
        Expanded(child: main),
      ],
    );
  }
}
