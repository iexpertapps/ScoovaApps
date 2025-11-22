import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/icon_button.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/cards/review_card.dart';
import '../../../../../components/loaders/app_skeleton.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../core/utils/context_helper.dart';
import '../../../reviews/presentation/bloc/review_bloc.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../../domain/models/review_model.dart';

class SchoolReviewsScreen extends StatefulWidget {
  final String schoolId;

  const SchoolReviewsScreen({
    super.key,
    required this.schoolId,
  });

  @override
  State<SchoolReviewsScreen> createState() => _SchoolReviewsScreenState();
}

class _SchoolReviewsScreenState extends State<SchoolReviewsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load reviews on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<ReviewBloc>(
          context,
          (bloc) => bloc.add(
            LoadReviewsEvent(
              schoolId: widget.schoolId,
              page: 1,
              pageSize: 20,
              status: 'approved', // Only show approved reviews
              refresh: true,
            ),
          ),
        );
      }
    });

    // Setup scroll listener for pagination
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      // Load more when 80% scrolled
      final state = context.read<ReviewBloc>().state;
      if (state is ReviewsLoaded && state.hasMore) {
        context.read<ReviewBloc>().add(const LoadMoreReviewsEvent());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Reviews',
        actions: [
          AppIconButton(
            icon: Icons.add,
            onPressed: () {
              context.push('/schools/${widget.schoolId}/review');
            },
          ),
        ],
      ),
      body: BlocBuilder<ReviewBloc, ReviewState>(
        builder: (context, state) {
          if (state is ReviewLoading) {
            return ListView.builder(
              padding: AppSpacing.all(AppSpacing.spacing4),
              itemCount: 3,
              itemBuilder: (context, index) {
                return const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.spacing4),
                  child: AppCardSkeleton(),
                );
              },
            );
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
                            LoadReviewsEvent(
                              schoolId: widget.schoolId,
                              page: 1,
                              pageSize: 20,
                              status: 'approved',
                              refresh: true,
                            ),
                          );
                    },
                  ),
                ],
              ),
            );
          } else if (state is ReviewsLoaded) {
            if (state.reviews.isEmpty) {
              return AppEmptyState(
                title: 'No reviews yet',
                description: 'Be the first to review this school',
                ctaLabel: 'Write Review',
                onCta: () {
                  context.push('/schools/${widget.schoolId}/review');
                },
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<ReviewBloc>().add(
                      LoadReviewsEvent(
                        schoolId: widget.schoolId,
                        page: 1,
                        pageSize: 20,
                        status: 'approved',
                        refresh: true,
                      ),
                    );
              },
              child: ListView.builder(
                controller: _scrollController,
                padding: AppSpacing.all(AppSpacing.spacing4),
                itemCount: state.reviews.length + (state.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == state.reviews.length) {
                    // Loading more indicator
                    return const Padding(
                      padding: EdgeInsets.all(AppSpacing.spacing4),
                      child: Center(child: AppLoader()),
                    );
                  }

                  final review = state.reviews[index];
                  
                  // Check subscription status from AuthBloc
                  // Per .cursorrules: "Full access requires subscription"
                  final authState = context.read<AuthBloc>().state;
                  final isLocked = authState is! AuthAuthenticated || 
                                  !authState.user.hasActiveSubscription;
                  
                  // Convert Review entity to ReviewModel for ReviewCard
                  final reviewModel = ReviewModel(
                    id: review.id,
                    schoolId: review.schoolId ?? '',
                    personId: review.personId,
                    userType: review.reviewerType,
                    reviewType: review.reviewForm,
                    rating: review.overallRating,
                    comments: review.content,
                    status: review.status,
                    createdAt: review.createdAt,
                    pros: review.pros,
                    cons: review.cons,
                    wouldRecommend: review.wouldRecommend,
                    attendanceYears: review.attendanceYears,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.spacing4),
                    child: ReviewCard(
                      review: reviewModel,
                      isLocked: isLocked,
                      onUnlock: () {
                        // Navigate to subscription screen
                        context.go('/subscription');
                      },
                      onTap: () {
                        // Navigate to review detail if needed
                      },
                    ),
                  );
                },
              ),
            );
          }

          return AppEmptyState(
            title: 'No reviews found',
            description: 'Pull to refresh',
            ctaLabel: 'Load Reviews',
            onCta: () {
              context.read<ReviewBloc>().add(
                    LoadReviewsEvent(
                      schoolId: widget.schoolId,
                      page: 1,
                      pageSize: 20,
                      status: 'approved',
                      refresh: true,
                    ),
                  );
            },
          );
        },
      ),
    );
  }
}

