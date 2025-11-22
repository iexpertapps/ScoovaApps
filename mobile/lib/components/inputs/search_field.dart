import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';

/// Search field component following design system
/// 
/// Props:
/// - hint: String? (default: 'Search')
/// - onChanged: ValueChanged<String>?
/// - onClear: VoidCallback?
/// - onSubmitted: ValueChanged<String>?
/// 
/// Customization:
/// - All styling uses design tokens
class AppSearchField extends StatefulWidget {
  final String? hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;

  const AppSearchField({
    super.key,
    this.hint,
    this.onChanged,
    this.onClear,
    this.onSubmitted,
    this.controller,
  });

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late TextEditingController _controller;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(() {
      setState(() {
        _hasText = _controller.text.isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _handleClear() {
    _controller.clear();
    widget.onClear?.call();
    setState(() {
      _hasText = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral0,
        borderRadius: AppRadius.all(AppRadius.large),
        border: Border.all(color: AppColors.neutral200, width: 1),
      ),
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        style: AppTypography.input(),
        decoration: InputDecoration(
          hintText: widget.hint ?? 'Search',
          hintStyle: AppTypography.input(color: AppColors.neutral500),
          prefixIcon: const Icon(
            Icons.search,
            color: AppColors.neutral500,
            size: 24,
          ),
          suffixIcon: _hasText
              ? IconButton(
                  icon: const Icon(
                    Icons.clear,
                    color: AppColors.neutral500,
                    size: 20,
                  ),
                  onPressed: _handleClear,
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: AppSpacing.symmetric(
            horizontal: AppSpacing.spacing4,
            vertical: AppSpacing.spacing3,
          ),
        ),
      ),
    );
  }
}

/// Example usage widget
class AppSearchFieldExample extends StatelessWidget {
  const AppSearchFieldExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Field Examples')),
      body: SingleChildScrollView(
        padding: AppSpacing.all(AppSpacing.spacing4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSearchField(
              hint: 'Search schools...',
              onChanged: (value) {
                debugPrint('Search: $value');
              },
            ),
            const SizedBox(height: AppSpacing.spacing6),
            AppSearchField(
              hint: 'Search reviews...',
              onSubmitted: (value) {
                debugPrint('Submitted: $value');
              },
            ),
          ],
        ),
      ),
    );
  }
}

