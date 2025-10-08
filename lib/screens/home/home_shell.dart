// HomeShell provides the main app structure with BottomNavigationBar.
// Contains 5 tabs: VIN Input, History, Profile, Guide, Settings.
// Uses GoRouter's ShellRoute for nested navigation.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';

class HomeShell extends StatefulWidget {
  final Widget child;

  const HomeShell({super.key, required this.child});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;
  late List<_NavItem> _navItems;

  List<_NavItem> _buildNavItems(BuildContext context) {
    return [
      _NavItem(
        icon: Icons.directions_car_outlined,
        activeIcon: Icons.directions_car,
        label: AppLocalizations.of(context)!.appTitle,
        route: '/vin-input',
      ),
      _NavItem(
        icon: Icons.history_outlined,
        activeIcon: Icons.history,
        label: AppLocalizations.of(context)!.history,
        route: '/history',
      ),
      _NavItem(
        icon: Icons.person_outline,
        activeIcon: Icons.person,
        label: AppLocalizations.of(context)!.profile,
        route: '/profile',
      ),
      _NavItem(
        icon: Icons.menu_book_outlined,
        activeIcon: Icons.menu_book,
        label: AppLocalizations.of(context)!.guide,
        route: '/guide',
      ),
      _NavItem(
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings,
        label: AppLocalizations.of(context)!.settings,
        route: '/settings',
      ),
    ];
  }

  void _onItemTapped(int index) {
    if (index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
      context.go(_navItems[index].route);
    }
  }



  @override
  Widget build(BuildContext context) {
    _navItems = _buildNavItems(context);

    // Update current index based on current route
    final currentRoute = GoRouterState.of(context).uri.path;
    final routeIndex = _navItems.indexWhere(
      (item) => item.route == currentRoute,
    );
    if (routeIndex != -1 && routeIndex != _currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _currentIndex = routeIndex;
          });
        }
      });
    }


    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onItemTapped,
        destinations: _navItems.map((item) {
          return NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.activeIcon),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }


}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;

  _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
  });
}
