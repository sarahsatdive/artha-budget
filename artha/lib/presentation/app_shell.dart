import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/wallets/wallets_screen.dart';
import '../screens/insights/insights_screen.dart';
import '../screens/simulation/simulation_screen.dart';
import '../widgets/shared_widgets.dart';

/// Root shell holding the 4-tab bottom navigation.
/// Each tab keeps its own scroll state via IndexedStack.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  void _goToTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ArthaColors.surface,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          DashboardScreen(
            onSeeAllWallets: () => _goToTab(1),
            onSeeAllInsights: () => _goToTab(2),
          ),
          const WalletsScreen(),
          const InsightsScreen(),
          const SimulationScreen(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: ArthaBottomNav(currentIndex: _currentIndex, onTap: _goToTab),
      ),
    );
  }
}
