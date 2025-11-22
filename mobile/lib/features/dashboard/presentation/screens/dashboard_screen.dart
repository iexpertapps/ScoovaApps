import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/icon_button.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/dashboard_bloc.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load dashboard data after the first frame to ensure bloc is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<DashboardBloc>(
          context,
          (bloc) => bloc.add(const LoadDashboardEvent()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Scoova',
        // Fix: Removed forceHideBackButton - auto-detection handles root routes
        // Dashboard is a root route, so back button will be hidden automatically
        actions: [
          AppIconButton(
            icon: Icons.notifications_outlined,
            onPressed: () => context.go('/admin/notifications'),
          ),
          AppIconButton(
            icon: Icons.person_outline,
            onPressed: () => context.go('/profile'),
          ),
        ],
      ),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(child: AppLoader());
          } else if (state is DashboardError) {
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
                      context
                          .read<DashboardBloc>()
                          .add(const LoadDashboardEvent());
                    },
                  ),
                ],
              ),
            );
          } else if (state is DashboardLoaded || state is DashboardRefreshing) {
            final data = state is DashboardLoaded
                ? state.data
                : (state as DashboardRefreshing).data;

            return RefreshIndicator(
              onRefresh: () async {
                context
                    .read<DashboardBloc>()
                    .add(const RefreshDashboardEvent());
              },
              child: SingleChildScrollView(
                padding: AppSpacing.allDirectional(AppSpacing.space_16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Quick Actions Grid
                    Text(
                      'Quick Actions',
                      style: AppTypography.titleL(),
                    ),
                    const SizedBox(height: AppSpacing.spacing4),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: AppSpacing.spacing4,
                      mainAxisSpacing: AppSpacing.spacing4,
                      children: [
                        _buildDashboardCard(
                          context,
                          title: 'Schools',
                          icon: Icons.school,
                          color: AppColors.primary500,
                          onTap: () => context.push('/schools'),
                        ),
                        _buildDashboardCard(
                          context,
                          title: 'People',
                          icon: Icons.people,
                          color: AppColors.success500,
                          onTap: () => context.push('/people'),
                        ),
                        _buildDashboardCard(
                          context,
                          title: 'Surveys',
                          icon: Icons.assignment,
                          color: AppColors.warning500,
                          onTap: () => context.push('/surveys'),
                        ),
                        _buildDashboardCard(
                          context,
                          title: 'Subscription',
                          icon: Icons.card_membership,
                          color: AppColors.primary700,
                          onTap: () => context.push('/subscription'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                    // Stats Section
                    Text(
                      'Overview',
                      style: AppTypography.titleL(),
                    ),
                    const SizedBox(height: AppSpacing.spacing4),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Featured Schools',
                            '${data.featuredSchools.length}',
                            Icons.school,
                            AppColors.primary500,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.spacing4),
                        Expanded(
                          child: _buildStatCard(
                            'Featured People',
                            '${data.featuredPeople.length}',
                            Icons.people,
                            AppColors.success500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }

          return AppEmptyState(
            title: 'Welcome to Scoova',
            description: 'Pull to refresh or tap below to get started',
            ctaLabel: 'Load Dashboard',
            onCta: () {
              context.read<DashboardBloc>().add(const LoadDashboardEvent());
            },
          );
        },
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AppCard(
      variant: CardVariant.elevated,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: color),
          const SizedBox(height: AppSpacing.spacing4),
          Text(
            title,
            style: AppTypography.titleL(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return AppCard(
      variant: CardVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: AppSpacing.spacing2),
          Text(
            value,
            style: AppTypography.displayXL(),
          ),
          const SizedBox(height: AppSpacing.spacing1),
          Text(
            label,
            style: AppTypography.caption(),
          ),
        ],
      ),
    );
  }
}
