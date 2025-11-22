/// CardSkeleton component - alias for AppCardSkeleton in app_skeleton.dart
/// Maintains compatibility with requested naming convention
library;
import 'package:flutter/material.dart';
import 'app_skeleton.dart';

/// CardSkeleton widget that wraps AppCardSkeleton for naming compatibility
class CardSkeleton extends StatelessWidget {
  const CardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCardSkeleton();
  }
}

