import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/typography.dart';

/// Bottom navigation item model
class BottomNavItem {
  final String label;
  final IconData icon;
  final IconData? selectedIcon;

  const BottomNavItem({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });
}

/// Bottom navigation component following design system
/// 
/// Props:
/// - items: List<BottomNavItem> (required)
/// - currentIndex: int (required)
/// - onTap: ValueChanged<int>? (required)
/// - badgeCounts: Map<int, int>? (optional badge counts)
/// 
/// Customization:
/// - All styling uses design tokens
/// - Supports badges for notifications
class AppBottomNav extends StatelessWidget {
  final List<BottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Map<int, int>? badgeCounts;

  const AppBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.badgeCounts,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary500,
      unselectedItemColor: AppColors.neutral500,
      selectedLabelStyle: AppTypography.bodyM(
        fontWeight: AppTypography.semiBold,
      ),
      unselectedLabelStyle: AppTypography.bodyM(),
      items: items.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final badgeCount = badgeCounts?[index];

        return BottomNavigationBarItem(
          icon: badgeCount != null && badgeCount > 0
              ? Badge(
                  label: Text(
                    badgeCount > 99 ? '99+' : badgeCount.toString(),
                    style: AppTypography.caption(),
                  ),
                  child: Icon(item.icon),
                )
              : Icon(item.icon),
          activeIcon: Icon(item.selectedIcon ?? item.icon),
          label: item.label,
        );
      }).toList(),
    );
  }
}

/// Example usage widget
class AppBottomNavExample extends StatefulWidget {
  const AppBottomNavExample({super.key});

  @override
  State<AppBottomNavExample> createState() => _AppBottomNavExampleState();
}

class _AppBottomNavExampleState extends State<AppBottomNavExample> {
  int _currentIndex = 0;

  final List<BottomNavItem> _items = const [
    BottomNavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    BottomNavItem(
      label: 'Search',
      icon: Icons.search_outlined,
      selectedIcon: Icons.search,
    ),
    BottomNavItem(
      label: 'Subscriptions',
      icon: Icons.subscriptions_outlined,
      selectedIcon: Icons.subscriptions,
    ),
    BottomNavItem(
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Selected: ${_items[_currentIndex].label}'),
      ),
      bottomNavigationBar: AppBottomNav(
        items: _items,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        badgeCounts: const {
          2: 3, // Subscriptions tab has 3 notifications
        },
      ),
    );
  }
}

