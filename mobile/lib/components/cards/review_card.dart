import 'package:flutter/material.dart';
import 'dart:ui';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';
import '../../domain/models/review_model.dart';
import '../subscription/subscription_cta.dart';
import 'app_card.dart';

/// ReviewCard component (Organism)
/// Composition: Card + Rating + Badge + Text (truncatable) + Metadata + Actions
///
/// Props:
/// - review: ReviewModel (required)
/// - isLocked: bool (subscription overlay)
/// - onUnlock: VoidCallback?
/// - onExpand: VoidCallback?
///
/// States: Truncated, Expanded, Locked (subscription overlay)
///
/// Customization:
/// - All styling uses design tokens
class ReviewCard extends StatefulWidget {
  final ReviewModel review;
  final bool isLocked;
  final VoidCallback? onUnlock;
  final VoidCallback? onExpand;
  final VoidCallback? onTap;

  const ReviewCard({
    super.key,
    required this.review,
    this.isLocked = false,
    this.onUnlock,
    this.onExpand,
    this.onTap,
  });

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard> {
  bool _isExpanded = false;
  static const int _maxCollapsedLength = 150;

  bool get _shouldTruncate {
    return widget.review.comments != null &&
        widget.review.comments!.length > _maxCollapsedLength;
  }

  String get _displayText {
    if (widget.review.comments == null) return '';
    if (!_shouldTruncate || _isExpanded) {
      return widget.review.comments!;
    }
    return '${widget.review.comments!.substring(0, _maxCollapsedLength)}...';
  }

  Widget _buildRating() {
    return Row(
      children: List.generate(5, (index) {
        return Icon(
          index < widget.review.rating ? Icons.star : Icons.star_border,
          size: 20,
          color: AppColors.warning500,
        );
      }),
    );
  }

  Widget _buildStatusBadge() {
    Color badgeColor;
    String badgeText;

    switch (widget.review.status) {
      case 'published':
        badgeColor = AppColors.success500;
        badgeText = 'Published';
        break;
      case 'pending':
        badgeColor = AppColors.warning500;
        badgeText = 'Pending';
        break;
      case 'rejected':
        badgeColor = AppColors.error500;
        badgeText = 'Rejected';
        break;
      default:
        badgeColor = AppColors.neutral500;
        badgeText = widget.review.status;
    }

    return Container(
      padding: AppSpacing.symmetric(
        horizontal: AppSpacing.spacing2,
        vertical: AppSpacing.spacing1,
      ),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.1),
        borderRadius: AppRadius.all(AppRadius.small),
      ),
      child: Text(
        badgeText,
        style: AppTypography.caption(
          color: badgeColor,
          fontWeight: AppTypography.medium,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: CardVariant.elevated,
      onTap: widget.onTap,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Rating + Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildRating(),
                  _buildStatusBadge(),
                ],
              ),

              const SizedBox(height: AppSpacing.spacing4),

              // Review Type
              Text(
                widget.review.reviewType.toUpperCase(),
                style: AppTypography.caption(
                  color: AppColors.primary500,
                  fontWeight: AppTypography.semiBold,
                ),
              ),

              const SizedBox(height: AppSpacing.spacing2),

              // Review Text
              if (widget.review.comments != null) ...[
                Text(
                  _displayText,
                  style: AppTypography.bodyM(),
                ),
                if (_shouldTruncate) ...[
                  const SizedBox(height: AppSpacing.spacing2),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                      widget.onExpand?.call();
                    },
                    child: Text(
                      _isExpanded ? 'Read less' : 'Read more',
                      style: AppTypography.caption(
                        color: AppColors.primary500,
                        fontWeight: AppTypography.medium,
                      ),
                    ),
                  ),
                ],
              ],

              // Pros/Cons
              if (widget.review.pros != null) ...[
                const SizedBox(height: AppSpacing.spacing4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.thumb_up,
                      size: 16,
                      color: AppColors.success500,
                    ),
                    const SizedBox(width: AppSpacing.spacing2),
                    Expanded(
                      child: Text(
                        widget.review.pros!,
                        style: AppTypography.caption(),
                      ),
                    ),
                  ],
                ),
              ],
              if (widget.review.cons != null) ...[
                const SizedBox(height: AppSpacing.spacing2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.thumb_down,
                      size: 16,
                      color: AppColors.error500,
                    ),
                    const SizedBox(width: AppSpacing.spacing2),
                    Expanded(
                      child: Text(
                        widget.review.cons!,
                        style: AppTypography.caption(),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: AppSpacing.spacing4),

              // Metadata
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 14,
                    color: AppColors.neutral500,
                  ),
                  const SizedBox(width: AppSpacing.spacing1),
                  Text(
                    widget.review.userType,
                    style: AppTypography.caption(),
                  ),
                  const SizedBox(width: AppSpacing.spacing4),
                  const Icon(
                    Icons.access_time,
                    size: 14,
                    color: AppColors.neutral500,
                  ),
                  const SizedBox(width: AppSpacing.spacing1),
                  Text(
                    _formatDate(widget.review.createdAt),
                    style: AppTypography.caption(),
                  ),
                ],
              ),
            ],
          ),

          // Locked Overlay
          if (widget.isLocked)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: AppRadius.all(AppRadius.large),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    color: AppColors.neutral0.withValues(alpha: 0.7),
                    child: Center(
                      child: SubscriptionCTA(
                        title: 'Subscribe to view full review',
                        onSubscribe: widget.onUnlock,
                        onViewPlans: widget.onUnlock,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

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
}

/// Example usage widget
class ReviewCardExample extends StatelessWidget {
  const ReviewCardExample({super.key});

  @override
  Widget build(BuildContext context) {
    final exampleReview = ReviewModel(
      id: '1',
      schoolId: '1',
      userType: 'Student',
      reviewType: 'school',
      rating: 4,
      comments:
          'This is a very long review comment that will be truncated when it exceeds the maximum length. It contains detailed information about the school experience, facilities, teachers, and overall atmosphere. The review provides valuable insights for prospective students and parents.',
      status: 'published',
      pros: 'Great facilities, experienced teachers',
      cons: 'Expensive tuition fees',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Review Card Example')),
      body: SingleChildScrollView(
        padding: AppSpacing.all(AppSpacing.spacing4),
        child: Column(
          children: [
            ReviewCard(
              review: exampleReview,
              onTap: () {
                debugPrint('Review tapped');
              },
            ),
            const SizedBox(height: AppSpacing.spacing4),
            ReviewCard(
              review: exampleReview,
              isLocked: true,
              onUnlock: () {
                debugPrint('Unlock tapped');
              },
            ),
          ],
        ),
      ),
    );
  }
}
