import 'package:flutter/material.dart';

/// Centers its children, scrolling when they don't fit (small screens or large
/// font scales).
class CenteredMessage extends StatelessWidget {
  final List<Widget> children;

  const CenteredMessage({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}
