/// Badge component - alias for app_badge.dart
/// Maintains compatibility with requested naming convention
library;
import 'package:flutter/material.dart';
import '../badges/app_badge.dart';

/// Badge widget that wraps AppBadge for naming compatibility
class Badge extends StatelessWidget {
  final String label;
  final BadgeVariant variant;

  const Badge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.primary,
  });

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      label: label,
      variant: variant,
    );
  }
}

