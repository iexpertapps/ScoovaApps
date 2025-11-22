import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/review_bloc.dart';
import '../../domain/entities/review.dart';

class UnlockReviewSelectionScreen extends StatefulWidget {
  final String? schoolId;
  final String? personId;

  const UnlockReviewSelectionScreen({
    super.key,
    this.schoolId,
    this.personId,
  });

  @override
  State<UnlockReviewSelectionScreen> createState() =>
      _UnlockReviewSelectionScreenState();
}

class _UnlockReviewSelectionScreenState
    extends State<UnlockReviewSelectionScreen> {
  String? _selectedReviewId;

  @override
  void initState() {
    super.initState();
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load available reviews to unlock
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<ReviewBloc>(
          context,
          (bloc) => bloc.add(
            LoadReviewsEvent(
              schoolId: widget.schoolId,
              personId: widget.personId,
              status: 'approved', // Only show approved reviews
              page: 1,
              pageSize: 50, // Load more reviews for selection
            ),
          ),
        );
      }
    });
  }

  void _handleUnlock() {
    if (_selectedReviewId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a review to unlock'),
          backgroundColor: AppColors.error500,
        ),
      );
      return;
    }

    context.read<ReviewBloc>().add(UnlockReviewEvent(_selectedReviewId!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Unlock One Review'),
      body: BlocConsumer<ReviewBloc, ReviewState>(
        listener: (context, state) {
          if (state is ReviewUnlocked) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Review unlocked! You can now view the full content for 24 hours.'),
                backgroundColor: AppColors.success500,
              ),
            );
            // Navigate back and then to the school/person profile where the review is
            if (context.mounted) {
              context.pop(); // Close unlock screen
              // Navigate to school or person profile to view the unlocked review
              if (state.review.schoolId != null) {
                context.push('/schools/${state.review.schoolId}/reviews');
              } else if (state.review.personId != null) {
                context.push('/people/${state.review.personId}/reviews');
              } else {
                context.pop(); // Just go back if no valid navigation
              }
            }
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
          if (state is ReviewLoading || state is ReviewUnlocking) {
            return const Center(child: AppLoader());
          }

          if (state is ReviewError) {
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
                    state.message,
                    style: AppTypography.bodyM(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  AppButton(
                    label: 'Retry',
                    variant: ButtonVariant.primary,
                    onPressed: () {
                      context.read<ReviewBloc>().add(
                            LoadReviewsEvent(
                              schoolId: widget.schoolId,
                              personId: widget.personId,
                              status: 'approved',
                            ),
                          );
                    },
                  ),
                ],
              ),
            );
          }

          if (state is ReviewsLoaded) {
            final reviews = state.reviews;

            if (reviews.isEmpty) {
              return const Center(
                child: EmptyState(
                  title: 'No Reviews Available',
                  message:
                      'There are no reviews available to unlock at this time.',
                  illustration: Icon(
                    Icons.reviews_outlined,
                    size: 64,
                    color: AppColors.neutral500,
                  ),
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: AppSpacing.allDirectional(AppSpacing.space_16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: AppSpacing.allDirectional(AppSpacing.space_16),
                          decoration: BoxDecoration(
                            color: AppColors.primary50,
                            borderRadius: AppRadius.all(AppRadius.radius_8),
                            border: Border.all(color: AppColors.primary100),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline,
                                    color: AppColors.primary700,
                                    size: 20,
                                  ),
                                  const SizedBox(width: AppSpacing.spacing2),
                                  Text(
                                    'Unlock One Review',
                                    style: AppTypography.titleL(
                                      color: AppColors.primary700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.spacing2),
                              Text(
                                'As a thank you for submitting your review, you can unlock one full review for 24 hours. Select a review below to unlock it.',
                                style: AppTypography.bodyM(
                                  color: AppColors.primary700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.spacing6),
                        Text(
                          'Select a Review to Unlock',
                          style: AppTypography.titleL(),
                        ),
                        const SizedBox(height: AppSpacing.spacing4),
                        ...reviews.map((review) => Padding(
                              padding: AppSpacing.onlyDirectional(
                                  bottom: AppSpacing.space_16),
                              child: Semantics(
                                label: 'Select review to unlock',
                                button: true,
                                selected: _selectedReviewId == review.id,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedReviewId = review.id;
                                    });
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: _selectedReviewId == review.id
                                            ? AppColors.primary500
                                            : AppColors.neutral200,
                                        width: _selectedReviewId == review.id
                                            ? 2
                                            : 1,
                                      ),
                                      borderRadius:
                                          AppRadius.all(AppRadius.radius_8),
                                    ),
                                    child: _buildReviewPreview(review),
                                  ),
                                ),
                              ),
                            )),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: AppSpacing.allDirectional(AppSpacing.space_16),
                  decoration: const BoxDecoration(
                    color: AppColors.neutral0,
                    border: Border(
                      top: BorderSide(color: AppColors.neutral200, width: 1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppButton(
                        label: 'Unlock Selected Review',
                        variant: ButtonVariant.primary,
                        isLoading: state is ReviewUnlocking,
                        onPressed:
                            state is ReviewUnlocking ? null : _handleUnlock,
                      ),
                      const SizedBox(height: AppSpacing.spacing2),
                      AppButton(
                        label: 'Skip',
                        variant: ButtonVariant.text,
                        onPressed: () => context.pop(),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return const Center(child: AppLoader());
        },
      ),
    );
  }

  Widget _buildReviewPreview(Review review) {
    return Container(
      padding: AppSpacing.allDirectional(AppSpacing.space_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < review.overallRating
                        ? Icons.star
                        : Icons.star_border,
                    size: 20,
                    color: AppColors.warning500,
                  );
                }),
              ),
              Text(
                review.reviewerTypeFormatted,
                style: AppTypography.caption(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing2),
          if (review.title.isNotEmpty) ...[
            Text(
              review.title,
              style: AppTypography.titleL(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.spacing2),
          ],
          Text(
            review.content.length > 150
                ? '${review.content.substring(0, 150)}...'
                : review.content,
            style: AppTypography.bodyM(),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
