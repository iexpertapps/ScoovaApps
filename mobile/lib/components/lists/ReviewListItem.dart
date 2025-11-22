import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../domain/models/review_model.dart';
import '../lists/app_list_item.dart' show AppListItem;
import '../badges/app_badge.dart' show AppBadge, BadgeVariant;

/// Specialized list item for reviews
/// Uses AppListItem internally with review-specific styling
class ReviewListItem extends StatelessWidget {
  final ReviewModel review;
  final VoidCallback? onTap;

  const ReviewListItem({
    super.key,
    required this.review,
    this.onTap,
  });

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()}w ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Widget _buildRating() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < review.rating ? Icons.star : Icons.star_border,
          size: 14,
          color: AppColors.warning500,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppListItem(
      title: review.reviewType.toUpperCase(),
      subtitle: review.comments != null
          ? '${review.comments!.substring(0, review.comments!.length > 50 ? 50 : review.comments!.length)}${review.comments!.length > 50 ? '...' : ''}'
          : 'No comment',
      leading: _buildRating(),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AppBadge(
            label: review.status,
            variant: BadgeVariant.neutral,
          ),
          const SizedBox(height: AppSpacing.spacing1),
          Text(
            _formatDate(review.createdAt),
            style: AppTypography.caption(),
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

