import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/radius.dart';

/// Skeleton loader component following design system
/// Uses shimmer effect for loading states
///
/// Props:
/// - width: double?
/// - height: double?
/// - borderRadius: double? (default: medium)
///
/// Customization:
/// - All dimensions and radius can be customized
class AppSkeleton extends StatelessWidget {
  final double? width;
  final double? height;
  final double? borderRadius;

  const AppSkeleton({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.neutral200,
      highlightColor: AppColors.neutral100,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.neutral200,
          borderRadius: AppRadius.all(
            borderRadius ?? AppRadius.medium,
          ),
        ),
      ),
    );
  }
}

/// Skeleton for card components
class AppCardSkeleton extends StatelessWidget {
  const AppCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.all(AppSpacing.spacing4),
      decoration: BoxDecoration(
        color: AppColors.neutral0,
        borderRadius: AppRadius.all(AppRadius.large),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            offset: const Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppSkeleton(width: 80, height: 80, borderRadius: 8),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeleton(width: double.infinity, height: 20),
                    SizedBox(height: 8),
                    AppSkeleton(width: 150, height: 16),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          AppSkeleton(width: double.infinity, height: 16),
          SizedBox(height: 8),
          AppSkeleton(width: 200, height: 16),
        ],
      ),
    );
  }
}

/// Skeleton for list items
class AppListSkeleton extends StatelessWidget {
  final int itemCount;

  const AppListSkeleton({
    super.key,
    this.itemCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        itemCount,
        (index) => const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              AppSkeleton(width: 60, height: 60, borderRadius: 9999),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeleton(width: double.infinity, height: 16),
                    SizedBox(height: 8),
                    AppSkeleton(width: 120, height: 14),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Example usage widget
class AppSkeletonExample extends StatelessWidget {
  const AppSkeletonExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skeleton Examples')),
      body: SingleChildScrollView(
        padding: AppSpacing.all(AppSpacing.space_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Basic Skeleton'),
            SizedBox(height: 16),
            AppSkeleton(width: 200, height: 20),
            SizedBox(height: 32),
            Text('Card Skeleton'),
            SizedBox(height: 16),
            AppCardSkeleton(),
            SizedBox(height: 32),
            Text('List Skeleton'),
            SizedBox(height: 16),
            AppListSkeleton(itemCount: 3),
          ],
        ),
      ),
    );
  }
}
