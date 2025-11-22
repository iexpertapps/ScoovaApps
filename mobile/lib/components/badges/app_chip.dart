import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';

/// Chip variant enum
enum ChipVariant {
  filter,
  tag,
  status,
}

/// Chip component following design system
/// 
/// Props:
/// - label: String (required)
/// - variant: ChipVariant (default: filter)
/// - selected: bool (for filter variant)
/// - onTap: VoidCallback?
/// 
/// Customization:
/// - All styling uses design tokens
class AppChip extends StatelessWidget {
  final String label;
  final ChipVariant variant;
  final bool selected;
  final VoidCallback? onTap;

  const AppChip({
    super.key,
    required this.label,
    this.variant = ChipVariant.filter,
    this.selected = false,
    this.onTap,
  });

  Color _getBackgroundColor() {
    if (variant == ChipVariant.filter) {
      return selected ? AppColors.primary500 : AppColors.primary50;
    }
    return AppColors.neutral100;
  }

  Color _getTextColor() {
    if (variant == ChipVariant.filter) {
      return selected ? AppColors.neutral0 : AppColors.primary700;
    }
    return AppColors.neutral800;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: onTap != null,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
        padding: AppSpacing.symmetric(
          horizontal: AppSpacing.spacing2,
          vertical: AppSpacing.spacing1,
        ),
        decoration: BoxDecoration(
          color: _getBackgroundColor(),
          borderRadius: AppRadius.all(AppRadius.full),
        ),
        child: Text(
          label,
          style: AppTypography.caption(
            color: _getTextColor(),
            fontWeight: selected ? AppTypography.medium : AppTypography.regular,
          ),
        ),
      ),
      ),
    );
  }
}

/// Example usage widget
class AppChipExample extends StatefulWidget {
  const AppChipExample({super.key});

  @override
  State<AppChipExample> createState() => _AppChipExampleState();
}

class _AppChipExampleState extends State<AppChipExample> {
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chip Examples')),
      body: SingleChildScrollView(
        padding: AppSpacing.all(AppSpacing.spacing4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter Chips'),
            const SizedBox(height: AppSpacing.spacing4),
            Wrap(
              spacing: AppSpacing.spacing2,
              runSpacing: AppSpacing.spacing2,
              children: [
                AppChip(
                  label: 'IB Program',
                  variant: ChipVariant.filter,
                  selected: _selected,
                  onTap: () {
                    setState(() {
                      _selected = !_selected;
                    });
                  },
                ),
                const AppChip(
                  label: 'A-Levels',
                  variant: ChipVariant.filter,
                  selected: false,
                  onTap: null,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.spacing8),
            const Text('Tag Chips'),
            const SizedBox(height: AppSpacing.spacing4),
            const Wrap(
              spacing: AppSpacing.spacing2,
              runSpacing: AppSpacing.spacing2,
              children: [
                AppChip(label: 'Library', variant: ChipVariant.tag),
                AppChip(label: 'Sports Hall', variant: ChipVariant.tag),
                AppChip(label: 'Science Lab', variant: ChipVariant.tag),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

