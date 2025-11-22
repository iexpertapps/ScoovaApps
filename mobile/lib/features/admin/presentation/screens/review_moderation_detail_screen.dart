import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../../../../../core/utils/context_helper.dart';
import '../../../reviews/presentation/bloc/review_bloc.dart';
import '../../../reviews/domain/entities/review.dart';

class ReviewModerationDetailScreen extends StatefulWidget {
  final String reviewId;

  const ReviewModerationDetailScreen({
    super.key,
    required this.reviewId,
  });

  @override
  State<ReviewModerationDetailScreen> createState() =>
      _ReviewModerationDetailScreenState();
}

class _ReviewModerationDetailScreenState
    extends State<ReviewModerationDetailScreen> {
  final _moderationNotesController = TextEditingController();
  final _rejectionReasonController = TextEditingController();
  bool _showRejectDialog = false;

  @override
  void initState() {
    super.initState();
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<ReviewBloc>(
          context,
          (bloc) => bloc.add(LoadReviewDetailEvent(widget.reviewId)),
        );
      }
    });
  }

  @override
  void dispose() {
    _moderationNotesController.dispose();
    _rejectionReasonController.dispose();
    super.dispose();
  }

  void _handleApprove() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve Review'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Are you sure you want to approve this review?'),
            const SizedBox(height: AppSpacing.spacing4),
            AppTextField(
              label: 'Moderation Notes (Optional)',
              controller: _moderationNotesController,
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ReviewBloc>().add(
                    ModerateReviewEvent(
                      reviewId: widget.reviewId,
                      action: 'approve',
                      moderationNotes:
                          _moderationNotesController.text.trim().isNotEmpty
                              ? _moderationNotesController.text.trim()
                              : null,
                    ),
                  );
            },
            child: const Text(
              'Approve',
              style: TextStyle(color: AppColors.success500),
            ),
          ),
        ],
      ),
    );
  }

  void _handleReject() {
    setState(() {
      _showRejectDialog = true;
    });
  }

  void _confirmReject() {
    if (_rejectionReasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rejection reason is required'),
          backgroundColor: AppColors.error500,
        ),
      );
      return;
    }

    context.read<ReviewBloc>().add(
          ModerateReviewEvent(
            reviewId: widget.reviewId,
            action: 'reject',
            rejectionReason: _rejectionReasonController.text.trim(),
          ),
        );

    setState(() {
      _showRejectDialog = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Review Moderation'),
      body: BlocConsumer<ReviewBloc, ReviewState>(
        listener: (context, state) {
          if (state is ReviewModerated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Review moderated successfully'),
                backgroundColor: AppColors.success500,
              ),
            );
            context.pop();
          } else if (state is ReviewError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error500,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ReviewLoading) {
            return const Center(child: AppLoader());
          } else if (state is ReviewError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error500,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Text(
                    'Error: ${state.message}',
                    style: AppTypography.bodyM(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  AppButton(
                    label: 'Retry',
                    variant: ButtonVariant.primary,
                    onPressed: () {
                      context.read<ReviewBloc>().add(
                            LoadReviewDetailEvent(widget.reviewId),
                          );
                    },
                  ),
                ],
              ),
            );
          } else if (state is ReviewDetailLoaded) {
            final review = state.review;

            return SingleChildScrollView(
              padding: AppSpacing.allDirectional(AppSpacing.space_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Status Badge
                  _buildStatusBadge(review.status),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Review Details
                  const SectionHeader(title: 'Review Details'),
                  const SizedBox(height: AppSpacing.spacing4),
                  _buildReviewDetails(review),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Ratings (if long form)
                  if (review.reviewForm == 'long') ...[
                    const SectionHeader(title: 'Ratings'),
                    const SizedBox(height: AppSpacing.spacing4),
                    _buildRatings(review),
                    const SizedBox(height: AppSpacing.spacing6),
                  ],

                  // Additional Info
                  if (review.pros != null ||
                      review.cons != null ||
                      review.wouldRecommend != null) ...[
                    const SectionHeader(title: 'Additional Information'),
                    const SizedBox(height: AppSpacing.spacing4),
                    _buildAdditionalInfo(review),
                    const SizedBox(height: AppSpacing.spacing6),
                  ],

                  // Metadata
                  const SectionHeader(title: 'Metadata'),
                  const SizedBox(height: AppSpacing.spacing4),
                  _buildMetadata(review),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Moderation Actions
                  if (review.isPending) ...[
                    const SectionHeader(title: 'Moderation Actions'),
                    const SizedBox(height: AppSpacing.spacing4),
                    _buildModerationActions(),
                  ],

                  // Reject Dialog
                  if (_showRejectDialog) ...[
                    const SizedBox(height: AppSpacing.spacing6),
                    AppCard(
                      variant: CardVariant.elevated,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Rejection Reason *',
                            style: AppTypography.bodyM(
                              fontWeight: AppTypography.semiBold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.spacing2),
                          AppTextField(
                            label: 'Enter rejection reason',
                            controller: _rejectionReasonController,
                            maxLines: 4,
                          ),
                          const SizedBox(height: AppSpacing.spacing4),
                          Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  label: 'Cancel',
                                  variant: ButtonVariant.secondary,
                                  onPressed: () {
                                    setState(() {
                                      _showRejectDialog = false;
                                      _rejectionReasonController.clear();
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: AppSpacing.spacing4),
                              Expanded(
                                child: AppButton(
                                  label: 'Confirm Reject',
                                  variant: ButtonVariant.primary,
                                  onPressed: _confirmReject,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          }

          return const Center(child: AppLoader());
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;

    switch (status.toLowerCase()) {
      case 'approved':
        color = AppColors.success500;
        label = 'Approved';
        break;
      case 'rejected':
        color = AppColors.error500;
        label = 'Rejected';
        break;
      case 'pending':
        color = AppColors.warning500;
        label = 'Pending Moderation';
        break;
      default:
        color = AppColors.neutral500;
        label = status;
    }

    return Container(
      padding: AppSpacing.symmetric(
        horizontal: AppSpacing.spacing4,
        vertical: AppSpacing.spacing2,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: AppRadius.all(AppRadius.radius_8),
        border: Border.all(color: color),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.bodyM(
          color: color,
          fontWeight: AppTypography.semiBold,
        ),
      ),
    );
  }

  Widget _buildReviewDetails(Review review) {
    return AppCard(
      variant: CardVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            review.title,
            style: AppTypography.titleL(),
          ),
          const SizedBox(height: AppSpacing.spacing4),
          Text(
            review.content,
            style: AppTypography.bodyM(),
          ),
          const SizedBox(height: AppSpacing.spacing4),
          Row(
            children: [
              const Icon(
                Icons.star,
                color: AppColors.warning500,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.spacing2),
              Text(
                '${review.overallRating}/5',
                style: AppTypography.bodyM(
                  fontWeight: AppTypography.semiBold,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing4),
              Container(
                padding: AppSpacing.symmetric(
                  horizontal: AppSpacing.spacing2,
                  vertical: AppSpacing.spacing1,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary100,
                  borderRadius: AppRadius.all(AppRadius.radius_4),
                ),
                child: Text(
                  review.reviewerTypeFormatted,
                  style: AppTypography.caption(
                    color: AppColors.primary600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.spacing2),
              Container(
                padding: AppSpacing.symmetric(
                  horizontal: AppSpacing.spacing2,
                  vertical: AppSpacing.spacing1,
                ),
                decoration: BoxDecoration(
                  color: AppColors.neutral100,
                  borderRadius: AppRadius.all(AppRadius.radius_4),
                ),
                child: Text(
                  review.reviewForm.toUpperCase(),
                  style: AppTypography.caption(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRatings(Review review) {
    return AppCard(
      variant: CardVariant.elevated,
      child: Column(
        children: [
          if (review.academicsRating != null)
            _buildRatingRow('Academics', review.academicsRating!),
          if (review.facilitiesRating != null)
            _buildRatingRow('Facilities', review.facilitiesRating!),
          if (review.staffRating != null)
            _buildRatingRow('Staff', review.staffRating!),
          if (review.valueRating != null)
            _buildRatingRow('Value', review.valueRating!),
        ],
      ),
    );
  }

  Widget _buildRatingRow(String label, int rating) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.spacing3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodyM(),
          ),
          Row(
            children: List.generate(5, (index) {
              return Icon(
                index < rating ? Icons.star : Icons.star_border,
                size: 20,
                color: AppColors.warning500,
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalInfo(Review review) {
    return AppCard(
      variant: CardVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (review.pros != null) ...[
            Text(
              'Pros',
              style: AppTypography.bodyM(
                fontWeight: AppTypography.semiBold,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing2),
            Text(
              review.pros!,
              style: AppTypography.bodyM(),
            ),
            const SizedBox(height: AppSpacing.spacing4),
          ],
          if (review.cons != null) ...[
            Text(
              'Cons',
              style: AppTypography.bodyM(
                fontWeight: AppTypography.semiBold,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing2),
            Text(
              review.cons!,
              style: AppTypography.bodyM(),
            ),
            const SizedBox(height: AppSpacing.spacing4),
          ],
          if (review.wouldRecommend != null) ...[
            Row(
              children: [
                Icon(
                  review.wouldRecommend! ? Icons.check_circle : Icons.cancel,
                  color: review.wouldRecommend!
                      ? AppColors.success500
                      : AppColors.error500,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.spacing2),
                Text(
                  'Would Recommend: ${review.wouldRecommend! ? "Yes" : "No"}',
                  style: AppTypography.bodyM(),
                ),
              ],
            ),
          ],
          if (review.attendanceYears != null) ...[
            const SizedBox(height: AppSpacing.spacing2),
            Text(
              'Attendance Years: ${review.attendanceYears}',
              style: AppTypography.bodyM(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetadata(Review review) {
    return AppCard(
      variant: CardVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMetadataRow('Review ID', review.id),
          _buildMetadataRow('Type',
              review.isSchoolReview ? 'School Review' : 'Person Review'),
          if (review.schoolId != null)
            _buildMetadataRow('School ID', review.schoolId!),
          if (review.personId != null)
            _buildMetadataRow('Person ID', review.personId!),
          _buildMetadataRow('Submitted',
              DateFormat('MMM d, yyyy HH:mm').format(review.createdAt)),
          if (review.moderatedAt != null)
            _buildMetadataRow('Moderated',
                DateFormat('MMM d, yyyy HH:mm').format(review.moderatedAt!)),
          _buildMetadataRow('Anonymous', review.isAnonymous ? 'Yes' : 'No'),
        ],
      ),
    );
  }

  Widget _buildMetadataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.spacing2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppTypography.bodyM(
                color: AppColors.neutral500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.bodyM(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModerationActions() {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: 'Approve',
            variant: ButtonVariant.primary,
            icon: const Icon(Icons.check_circle_outline, size: 20),
            onPressed: _handleApprove,
          ),
        ),
        const SizedBox(width: AppSpacing.spacing4),
        Expanded(
          child: AppButton(
            label: 'Reject',
            variant: ButtonVariant.secondary,
            icon: const Icon(Icons.cancel_outlined, size: 20),
            onPressed: _handleReject,
          ),
        ),
      ],
    );
  }
}
