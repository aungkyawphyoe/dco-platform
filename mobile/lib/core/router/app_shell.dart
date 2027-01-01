import '../../features/receipts/presentation/receipt_screen.dart';
import 'routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/onboarding/presentation/widgets/tour_overlay.dart';
import '../../generated/app_localizations.dart';
import '../onboarding/tour_targets.dart';
import '../theme/dco_tokens.dart';
import '../widgets/custom_floating_nav_bar.dart';
import 'app_drawer.dart';

/// Bottom shell. Four tabs in both modes — Driver mode is personal-mode
/// parity (Confirmed Access Decisions 15–24): Garage / Maintenance / Expenses
/// / More, with driver repositories mapping to org endpoints.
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
    final tokens = context.tokens;
    final currentBranch = widget.navigationShell.currentIndex;

    return Scaffold(
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          Positioned.fill(child: widget.navigationShell),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: CustomFloatingNavBar(
                      currentIndex: currentBranch,
                      items: [
                        CustomNavItem(
                          label: s.navGarage,
                          icon: Icons.directions_car_outlined,
                          activeIcon: Icons.directions_car,
                        ),
                        CustomNavItem(
                          label: s.navMaintenance,
                          icon: Icons.build_outlined,
                          activeIcon: Icons.build,
                          tourTarget: TourTarget.maintenance,
                        ),
                        CustomNavItem(
                          label: s.navExpenses,
                          icon: Icons.payments_outlined,
                          activeIcon: Icons.payments,
                          tourTarget: TourTarget.expenses,
                        ),
                        CustomNavItem(
                          label: s.navMore,
                          icon: Icons.more_horiz,
                          activeIcon: Icons.more_horiz,
                          tourTarget: TourTarget.settings,
                        ),
                      ],
                      onTap: (index) {
                        widget.navigationShell.goBranch(
                          index,
                          initialLocation: index == currentBranch,
                        );
                      },
                    ),
                  ),
                  if (receiptScanningEnabled) ...[
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: IconButton.filled(
                        tooltip: s.add,
                        style: IconButton.styleFrom(
                          fixedSize: const Size.square(56),
                          backgroundColor: tokens.button.primary.background,
                          foregroundColor: tokens.button.primary.text,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 30),
                        onPressed: () async {
                          final scan = await showModalBottomSheet<bool>(
                            context: context,
                            showDragHandle: true,
                            builder: (ctx) => SafeArea(
                              child: ListTile(
                                leading: const Icon(
                                  Icons.document_scanner_outlined,
                                ),
                                title: Text(s.receiptScan),
                                onTap: () => Navigator.pop(ctx, true),
                              ),
                            ),
                          );
                          if (scan == true && context.mounted) {
                            context.push(AppRoutes.receiptScan);
                          }
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Positioned.fill(child: TourOverlay(currentBranch: currentBranch)),
        ],
      ),
    );
  }
}
