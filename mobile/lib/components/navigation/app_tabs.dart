import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';

/// Tab component following design system
/// 
/// Props:
/// - tabs: List<String> (required)
/// - selectedIndex: int (required)
/// - onTap: ValueChanged<int>? (required)
/// 
/// Customization:
/// - All styling uses design tokens
/// - Horizontal scrollable tabs with underline indicator
class AppTabs extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const AppTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: const BoxDecoration(
        color: AppColors.neutral0,
        border: Border(
          bottom: BorderSide(color: AppColors.neutral200, width: 1),
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final isSelected = index == selectedIndex;
          return Semantics(
            label: '${tabs[index]} tab',
            button: true,
            selected: isSelected,
            child: GestureDetector(
              onTap: () => onTap(index),
              child: Container(
                padding: AppSpacing.symmetric(horizontal: AppSpacing.spacing4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected ? AppColors.primary500 : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  tabs[index],
                  style: AppTypography.bodyM(
                    color: isSelected ? AppColors.primary500 : AppColors.neutral500,
                    fontWeight: isSelected
                        ? AppTypography.semiBold
                        : AppTypography.regular,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Example usage widget
class AppTabsExample extends StatefulWidget {
  const AppTabsExample({super.key});

  @override
  State<AppTabsExample> createState() => _AppTabsExampleState();
}

class _AppTabsExampleState extends State<AppTabsExample> {
  int _selectedIndex = 0;

  final List<String> _tabs = ['All', 'Schools', 'Reviews', 'People'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tabs Example')),
      body: Column(
        children: [
          AppTabs(
            tabs: _tabs,
            selectedIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
          ),
          Expanded(
            child: Center(
              child: Text('Selected: ${_tabs[_selectedIndex]}'),
            ),
          ),
        ],
      ),
    );
  }
}

