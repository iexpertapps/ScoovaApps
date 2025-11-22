/// TabsWidget component - alias for app_tabs.dart
/// Maintains compatibility with requested naming convention
library;
import 'package:flutter/material.dart';
import 'app_tabs.dart';

/// TabsWidget that wraps AppTabs for naming compatibility
class TabsWidget extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabChanged;

  const TabsWidget({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppTabs(
      tabs: tabs,
      selectedIndex: selectedIndex,
      onTap: onTabChanged,
    );
  }
}

