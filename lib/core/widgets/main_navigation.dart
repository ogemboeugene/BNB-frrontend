import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';

/// Main navigation wrapper with bottom navigation bar
class MainNavigation extends StatefulWidget {
  final Widget child;

  const MainNavigation({super.key, required this.child});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<NavigationItem> _navigationItems = [
    NavigationItem(
      path: '/home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      label: 'Home',
    ),
    NavigationItem(
      path: '/bnbs',
      icon: Icons.apartment_outlined,
      activeIcon: Icons.apartment,
      label: 'Properties',
    ),
    NavigationItem(
      path: '/map',
      icon: Icons.map_outlined,
      activeIcon: Icons.map,
      label: 'Map',
    ),
    NavigationItem(
      path: '/bills',
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long,
      label: 'Bills',
    ),
    NavigationItem(
      path: '/complaints',
      icon: Icons.support_agent_outlined,
      activeIcon: Icons.support_agent,
      label: 'Support',
    ),
    // NavigationItem(
    //   path: '/profile',
    //   icon: Icons.person_outline,
    //   activeIcon: Icons.person,
    //   label: 'Profile',
    // ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white70,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          items: _navigationItems.map((item) {
            final isSelected = _navigationItems.indexOf(item) == _selectedIndex;
            return BottomNavigationBarItem(
              icon: Icon(
                isSelected ? item.activeIcon : item.icon,
                size: 24,
              ),
              label: item.label,
            );
          }).toList(),
        ),
      ),
      floatingActionButton: _selectedIndex == 1 // Properties tab
          ? FloatingActionButton(
              onPressed: () => context.go('/add-bnb'),
              backgroundColor: AppColors.secondary,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  void _onItemTapped(int index) {
    if (index != _selectedIndex) {
      setState(() {
        _selectedIndex = index;
      });
      context.go(_navigationItems[index].path);
    }
  }
}

/// Navigation item model
class NavigationItem {
  final String path;
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const NavigationItem({
    required this.path,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
