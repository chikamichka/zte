import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../widgets/main_nav_bar.dart';
import 'services_tab_screen.dart';
import 'dashboard_tab_screen.dart';
import 'account_tab_screen.dart';

/// Entry point after login. Hosts the bottom nav with 3 tabs:
/// Services (picker) / Tableau de bord (placeholder for now) / Compte.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});
  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  static const List<Widget> _tabs = [
    ServicesTabScreen(),
    DashboardTabScreen(),
    AccountTabScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: MainNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        t: t,
      ),
    );
  }
}