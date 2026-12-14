import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:semestrefacil/presentation/theme/extensions.dart';

import '../../generated/l10n.dart';

/// The app's frame: the open tab over the bar that switches between the
/// activities, the calendar and the disciplines.
///
/// It has no Scaffold of its own. Each tab keeps its own, so the tab's
/// snackbars still show above its floating button.
class MainScreenNavigation extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainScreenNavigation({super.key, required this.navigationShell});

  /// Stacks the tabs and shows only the open one. The hidden ones stop their
  /// animations and stay out of page transitions. Every tab shows the same
  /// snackbar in its Scaffold, and two of them flying from one page would
  /// collide.
  static Widget buildTabs(
    BuildContext context,
    StatefulNavigationShell navigationShell,
    List<Widget> children,
  ) {
    final openIndex = navigationShell.currentIndex;
    return IndexedStack(
      index: openIndex,
      children: [
        for (final (index, child) in children.indexed)
          HeroMode(
            enabled: index == openIndex,
            child: TickerMode(enabled: index == openIndex, child: child),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isOnFirstTab = navigationShell.currentIndex == 0;

    return PopScope(
      // Back from another tab returns to the activities instead of closing the
      // app, as in Android apps with a bottom bar.
      canPop: isOnFirstTab,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(0);
      },
      child: Column(
        children: [
          Expanded(
            // The bar below already keeps clear of the system's.
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: navigationShell,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: context.colors.borderColor),
              ),
            ),
            // Keeps clear of the system's bar below, but not of the status bar
            // above, as it would outside a Scaffold.
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: NavigationBar(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: navigationShell.goBranch,
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.event_note_outlined),
                    selectedIcon: const Icon(Icons.event_note_rounded),
                    label: s.activitiesTitle,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.calendar_month_outlined),
                    selectedIcon: const Icon(Icons.calendar_month_rounded),
                    label: s.calendarTitle,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.school_outlined),
                    selectedIcon: const Icon(Icons.school_rounded),
                    label: s.disciplinesTitle,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
