import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/onboarding/presentation/widgets/tour_overlay.dart';
import '../../generated/app_localizations.dart';
import '../onboarding/tour_targets.dart';
import 'app_drawer.dart';

/// Four shared destinations for Personal and Driver mode.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final currentBranch = widget.navigationShell.currentIndex;

    return Scaffold(
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: MediaQuery.removePadding(
                  context: context,
                  removeBottom: true,
                  child: widget.navigationShell,
                ),
              ),
              NavigationBar(
                selectedIndex: currentBranch,
                destinations: [
                  NavigationDestination(
                    label: s.navGarage,
                    icon: const Icon(Icons.directions_car_outlined),
                    selectedIcon: const Icon(Icons.directions_car),
                  ),
                  TourAnchor(
                    target: TourTarget.maintenance,
                    child: NavigationDestination(
                      label: s.navMaintenance,
                      icon: const Icon(Icons.build_outlined),
                      selectedIcon: const Icon(Icons.build),
                    ),
                  ),
                  TourAnchor(
                    target: TourTarget.expenses,
                    child: NavigationDestination(
                      label: s.navExpenses,
                      icon: const Icon(Icons.payments_outlined),
                      selectedIcon: const Icon(Icons.payments),
                    ),
                  ),
                  TourAnchor(
                    target: TourTarget.settings,
                    child: NavigationDestination(
                      label: s.navMore,
                      icon: const Icon(Icons.more_horiz),
                    ),
                  ),
                ],
                onDestinationSelected: (index) {
                  widget.navigationShell.goBranch(
                    index,
                    initialLocation: index == currentBranch,
                  );
                },
              ),
            ],
          ),
          Positioned.fill(child: TourOverlay(currentBranch: currentBranch)),
        ],
      ),
    );
  }
}
