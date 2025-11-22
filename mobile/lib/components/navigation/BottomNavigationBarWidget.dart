/// BottomNavigationBarWidget component - alias for app_bottom_nav.dart
/// Maintains compatibility with requested naming convention
library;
import 'package:flutter/material.dart';
import 'app_bottom_nav.dart';

/// BottomNavigationBarWidget that wraps AppBottomNav for naming compatibility
class BottomNavigationBarWidget extends StatelessWidget {
  final List<BottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Map<int, int>? badgeCounts;

  const BottomNavigationBarWidget({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.badgeCounts,
  });

  @override
  Widget build(BuildContext context) {
    return AppBottomNav(
      items: items,
      currentIndex: currentIndex,
      onTap: onTap,
      badgeCounts: badgeCounts,
    );
  }
}

