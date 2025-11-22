import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/icon_button.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/radius.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/school_admin_bloc.dart';

class SchoolAdminDashboardScreen extends StatelessWidget {
  final String? schoolId;

  const SchoolAdminDashboardScreen({super.key, this.schoolId});

  @override
  Widget build(BuildContext context) {
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load dashboard data on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ContextHelper.safeWithBloc<SchoolAdminBloc>(
        context,
        (bloc) => bloc.add(
          LoadSchoolAdminDashboardEvent(schoolId: schoolId),
        ),
      );
    });

    return Scaffold(
      appBar: AppAppBar(
        title: 'School Admin',
        actions: [
          AppIconButton(
            icon: Icons.refresh,
            onPressed: () {
              context.read<SchoolAdminBloc>().add(
                    RefreshSchoolAdminDashboardEvent(schoolId: schoolId),
                  );
            },
          ),
        ],
      ),
      body: BlocBuilder<SchoolAdminBloc, SchoolAdminState>(
        builder: (context, state) {
          if (state is SchoolAdminLoading) {
            return const Center(child: AppLoader());
          } else if (state is SchoolAdminError) {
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
                      context.read<SchoolAdminBloc>().add(
                            LoadSchoolAdminDashboardEvent(schoolId: schoolId),
                          );
                    },
                  ),
                ],
              ),
            );
          } else if (state is SchoolAdminDashboardLoaded) {
            final data = state.data;

            return RefreshIndicator(
              onRefresh: () async {
                context.read<SchoolAdminBloc>().add(
                      RefreshSchoolAdminDashboardEvent(schoolId: schoolId),
                    );
              },
              child: SingleChildScrollView(
                padding: AppSpacing.allDirectional(AppSpacing.space_16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // School Name Header
                    Text(
                      data.schoolName,
                      style: AppTypography.displayXL(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.spacing6),

                    // Stats Cards
                    _buildStatsSection(data),
                    const SizedBox(height: AppSpacing.spacing6),

                    // Quick Actions
                    const SectionHeader(title: 'Quick Actions'),
                    const SizedBox(height: AppSpacing.spacing4),
                    _buildQuickActionsGrid(context, data),
                    const SizedBox(height: AppSpacing.spacing6),

                    // Recent Reviews
                    const SectionHeader(title: 'Recent Reviews'),
                    const SizedBox(height: AppSpacing.spacing4),
                    _buildRecentReviews(context, data),
                  ],
                ),
              ),
            );
          }

          return const Center(child: AppLoader());
        },
      ),
    );
  }

  Widget _buildStatsSection(data) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: AppSpacing.spacing4,
      mainAxisSpacing: AppSpacing.spacing4,
      childAspectRatio: 1.2,
      children: [
        _buildStatCard(
          title: 'Followers',
          value: data.followersCount.toString(),
          icon: Icons.people_outline,
          color: AppColors.primary500,
        ),
        _buildStatCard(
          title: 'Reviews',
          value: data.reviewsCount.toString(),
          icon: Icons.rate_review_outlined,
          color: AppColors.warning500,
        ),
        _buildStatCard(
          title: 'Surveys',
          value: data.surveysCount.toString(),
          icon: Icons.assignment_outlined,
          color: AppColors.success500,
        ),
        _buildStatCard(
          title: 'Avg Score',
          value: data.averageScore != null
              ? data.averageScore!.toStringAsFixed(1)
              : 'N/A',
          icon: Icons.star_outline,
          color: AppColors.info500,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return AppCard(
      variant: CardVariant.elevated,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: AppSpacing.spacing2),
          Text(
            value,
            style: AppTypography.titleL(color: color),
          ),
          const SizedBox(height: AppSpacing.spacing1),
          Text(
            title,
            style: AppTypography.caption(),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid(context, data) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: AppSpacing.spacing4,
      mainAxisSpacing: AppSpacing.spacing4,
      childAspectRatio: 1.5,
      children: data.quickActions.map((action) {
        return AppCard(
          variant: CardVariant.elevated,
          onTap: () => context.go(action.route),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getIconForAction(action.icon),
                size: 32,
                color: AppColors.primary500,
              ),
              const SizedBox(height: AppSpacing.spacing2),
              Text(
                action.title,
                style: AppTypography.bodyM(
                  fontWeight: AppTypography.semiBold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.spacing1),
              Text(
                action.description,
                style: AppTypography.caption(),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  IconData _getIconForAction(String iconName) {
    switch (iconName) {
      case 'edit':
        return Icons.edit_outlined;
      case 'reviews':
        return Icons.rate_review_outlined;
      case 'survey':
        return Icons.assignment_outlined;
      case 'analytics':
        return Icons.analytics_outlined;
      default:
        return Icons.dashboard_outlined;
    }
  }

  Widget _buildRecentReviews(context, data) {
    if (data.recentReviews.isEmpty) {
      return const AppEmptyState(
        title: 'No reviews yet',
        description: 'Reviews will appear here once they are submitted',
      );
    }

    return Column(
      children: [
        ...data.recentReviews.take(5).map((review) {
          return Padding(
            padding: AppSpacing.onlyDirectional(bottom: AppSpacing.space_16),
            child: AppCard(
              variant: CardVariant.elevated,
              onTap: () {
                context.push('/schools/${data.schoolId}/reviews/${review.id}');
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          review.title,
                          style: AppTypography.titleL(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < review.overallRating
                                ? Icons.star
                                : Icons.star_border,
                            size: 16,
                            color: AppColors.warning500,
                          );
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.spacing2),
                  if (review.preview != null) ...[
                    Text(
                      review.preview!,
                      style: AppTypography.bodyM(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                  ],
                  Row(
                    children: [
                      Container(
                        padding: AppSpacing.symmetric(
                          horizontal: AppSpacing.spacing2,
                          vertical: AppSpacing.spacing1,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(review.status)
                              .withValues(alpha: 0.1),
                          borderRadius: AppRadius.all(AppRadius.radius_4),
                        ),
                        child: Text(
                          review.status.toUpperCase(),
                          style: AppTypography.caption(
                            color: _getStatusColor(review.status),
                            fontWeight: AppTypography.medium,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.spacing2),
                      Text(
                        review.reviewerType,
                        style: AppTypography.caption(),
                      ),
                      const Spacer(),
                      if (review.hasReply)
                        const Icon(
                          Icons.reply,
                          size: 16,
                          color: AppColors.success500,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
        if (data.recentReviews.length > 5)
          Padding(
            padding: AppSpacing.onlyDirectional(top: AppSpacing.space_16),
            child: AppButton(
              label: 'View All Reviews',
              variant: ButtonVariant.secondary,
              onPressed: () {
                context.push('/schools/${data.schoolId}/reviews/manage');
              },
            ),
          ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppColors.success500;
      case 'pending':
        return AppColors.warning500;
      case 'rejected':
        return AppColors.error500;
      default:
        return AppColors.neutral500;
    }
  }
}
