import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/navigation/app_tabs.dart';
import '../../../../../components/navigation/app_bottom_nav.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/admin_bloc.dart';
import '../../domain/entities/moderation_queue.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedTabIndex = 0;
  final List<String> _tabs = ['Reviews', 'Schools', 'Analytics'];
  String? _selectedFilterType;
  String? _selectedFilterStatus;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Admin Dashboard',
        // Fix: Removed forceHideBackButton - auto-detection handles root routes
        // Admin is a root route, so back button will be hidden automatically
      ),
      body: BlocBuilder<AdminBloc, AdminState>(
        builder: (context, state) {
          if (state is AdminLoading && _selectedTabIndex == 0) {
            return const Center(child: AppLoader());
          } else if (state is AdminError) {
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
                      _reloadCurrentTab();
                    },
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              AppTabs(
                tabs: _tabs,
                selectedIndex: _selectedTabIndex,
                onTap: (index) {
                  setState(() {
                    _selectedTabIndex = index;
                    _selectedFilterType = null;
                    _selectedFilterStatus = null;
                  });
                  _reloadCurrentTab();
                },
              ),
              Expanded(
                child: _buildTabContent(_selectedTabIndex),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: AppBottomNav(
        items: const [
          BottomNavItem(
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard,
          ),
          BottomNavItem(
            label: 'Reviews',
            icon: Icons.rate_review_outlined,
            selectedIcon: Icons.rate_review,
          ),
          BottomNavItem(
            label: 'Notifications',
            icon: Icons.notifications_outlined,
            selectedIcon: Icons.notifications,
          ),
        ],
        currentIndex: 0,
        onTap: (index) {
          if (index == 2) {
            context.go('/admin/notifications');
          }
        },
      ),
    );
  }

  void _reloadCurrentTab() {
    switch (_selectedTabIndex) {
      case 0:
        context.read<AdminBloc>().add(
              LoadModerationQueueEvent(
                type: _selectedFilterType,
                status: _selectedFilterStatus ?? 'pending',
              ),
            );
        break;
      case 2:
        context.read<AdminBloc>().add(const LoadAnalyticsEvent());
        break;
    }
  }

  Widget _buildTabContent(int index) {
    switch (index) {
      case 0:
        return _buildReviewsTab();
      case 1:
        return _buildSchoolsTab();
      case 2:
        return _buildAnalyticsTab();
      default:
        return const Center(child: Text('Unknown tab'));
    }
  }

  Widget _buildReviewsTab() {
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load moderation queue on tab selection
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<AdminBloc>(
          context,
          (bloc) => bloc.add(
            LoadModerationQueueEvent(
              type: _selectedFilterType,
              status: _selectedFilterStatus ?? 'pending',
            ),
          ),
        );
      }
    });

    return BlocBuilder<AdminBloc, AdminState>(
      builder: (context, state) {
        if (state is AdminLoading) {
          return const Center(child: AppLoader());
        } else if (state is AdminError) {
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
                    context.read<AdminBloc>().add(
                          LoadModerationQueueEvent(
                            type: _selectedFilterType,
                            status: _selectedFilterStatus ?? 'pending',
                          ),
                        );
                  },
                ),
              ],
            ),
          );
        } else if (state is ModerationQueueLoaded) {
          // Calculate statistics
          final pendingCount = state.items.where((i) => i.isPending).length;
          final reviewsCount =
              state.items.where((i) => i.type == 'review').length;
          final repliesCount =
              state.items.where((i) => i.type == 'reply').length;
          final claimsCount =
              state.items.where((i) => i.type == 'school_claim').length;

          return RefreshIndicator(
            onRefresh: () async {
              context.read<AdminBloc>().add(
                    LoadModerationQueueEvent(
                      type: _selectedFilterType,
                      status: _selectedFilterStatus ?? 'pending',
                    ),
                  );
            },
            child: SingleChildScrollView(
              padding: AppSpacing.allDirectional(AppSpacing.space_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Statistics Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Pending',
                          pendingCount.toString(),
                          Icons.pending_actions,
                          AppColors.warning500,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.spacing4),
                      Expanded(
                        child: _buildStatCard(
                          'Reviews',
                          reviewsCount.toString(),
                          Icons.rate_review,
                          AppColors.primary500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Replies',
                          repliesCount.toString(),
                          Icons.reply,
                          AppColors.info500,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.spacing4),
                      Expanded(
                        child: _buildStatCard(
                          'Claims',
                          claimsCount.toString(),
                          Icons.business,
                          AppColors.success500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Filters
                  const SectionHeader(title: 'Filters'),
                  const SizedBox(height: AppSpacing.spacing4),
                  Wrap(
                    spacing: AppSpacing.spacing2,
                    runSpacing: AppSpacing.spacing2,
                    children: [
                      _buildFilterChip('Type', 'review', _selectedFilterType,
                          (value) {
                        setState(() {
                          _selectedFilterType =
                              _selectedFilterType == value ? null : value;
                        });
                        _reloadCurrentTab();
                      }),
                      _buildFilterChip('Type', 'reply', _selectedFilterType,
                          (value) {
                        setState(() {
                          _selectedFilterType =
                              _selectedFilterType == value ? null : value;
                        });
                        _reloadCurrentTab();
                      }),
                      _buildFilterChip(
                          'Status', 'pending', _selectedFilterStatus, (value) {
                        setState(() {
                          _selectedFilterStatus =
                              _selectedFilterStatus == value ? null : value;
                        });
                        _reloadCurrentTab();
                      }),
                      _buildFilterChip(
                          'Status', 'approved', _selectedFilterStatus, (value) {
                        setState(() {
                          _selectedFilterStatus =
                              _selectedFilterStatus == value ? null : value;
                        });
                        _reloadCurrentTab();
                      }),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Moderation Queue List
                  const SectionHeader(title: 'Moderation Queue'),
                  const SizedBox(height: AppSpacing.spacing4),
                  if (state.items.isEmpty)
                    const AppEmptyState(
                      title: 'No items found',
                      description: 'All items have been moderated',
                    )
                  else
                    ...state.items.map((item) => Padding(
                          padding: const EdgeInsets.only(
                              bottom: AppSpacing.spacing4),
                          child: _buildModerationItemCard(item),
                        )),
                ],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: AppSpacing.all(AppSpacing.spacing4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(title: 'Pending Reviews'),
              const SizedBox(height: AppSpacing.spacing4),
              Text(
                'Loading moderation queue...',
                style: AppTypography.bodyM(color: AppColors.neutral500),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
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

  Widget _buildFilterChip(
      String label, String value, String? selected, Function(String) onTap) {
    final isSelected = selected == value;
    return FilterChip(
      label: Text('$label: $value'),
      selected: isSelected,
      onSelected: (_) => onTap(value),
      selectedColor: AppColors.primary100,
      checkmarkColor: AppColors.primary500,
    );
  }

  Widget _buildModerationItemCard(ModerationQueueItem item) {
    final title = item.resourceData['title'] as String? ??
        item.resourceData['content'] as String? ??
        '${item.type.capitalize()} #${item.id}';
    final description = item.resourceData['content'] as String? ??
        item.resourceData['description'] as String? ??
        '';
    final timeAgo = _formatTimeAgo(item.createdAt);

    return AppCard(
      variant: CardVariant.elevated,
      child: Semantics(
        label: 'View ${item.type} moderation details',
        button: true,
        child: InkWell(
          onTap: () {
            if (item.type == 'review') {
              context.go('/admin/reviews/${item.resourceId}/moderate');
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.spacing2,
                      vertical: AppSpacing.spacing1,
                    ),
                    decoration: BoxDecoration(
                      color: _getTypeColor(item.type).withOpacity(0.1),
                      borderRadius: AppRadius.all(AppRadius.radius_4),
                    ),
                    child: Text(
                      item.type.toUpperCase(),
                      style: AppTypography.caption(
                        color: _getTypeColor(item.type),
                        fontWeight: AppTypography.semiBold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.spacing2,
                      vertical: AppSpacing.spacing1,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(item.status).withOpacity(0.1),
                      borderRadius: AppRadius.all(AppRadius.radius_4),
                    ),
                    child: Text(
                      item.status.toUpperCase(),
                      style: AppTypography.caption(
                        color: _getStatusColor(item.status),
                        fontWeight: AppTypography.semiBold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacing4),
              Text(
                title,
                style: AppTypography.titleL(),
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.spacing2),
                Text(
                  description,
                  style: AppTypography.bodyM(),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: AppSpacing.spacing2),
              Text(
                'Submitted $timeAgo',
                style: AppTypography.caption(color: AppColors.neutral500),
              ),
              const SizedBox(height: AppSpacing.spacing4),
              Row(
                children: [
                  AppButton(
                    label: 'View Details',
                    variant: ButtonVariant.secondary,
                    size: ButtonSize.small,
                    onPressed: () {
                      if (item.type == 'review') {
                        context
                            .go('/admin/reviews/${item.resourceId}/moderate');
                      }
                    },
                  ),
                  const SizedBox(width: AppSpacing.spacing2),
                  if (item.isPending)
                    AppButton(
                      label: 'Quick Approve',
                      variant: ButtonVariant.primary,
                      size: ButtonSize.small,
                      onPressed: () {
                        context.read<AdminBloc>().add(
                              ModerateItemEvent(
                                itemId: item.id,
                                action: 'approve',
                              ),
                            );
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'review':
        return AppColors.primary500;
      case 'reply':
        return AppColors.info500;
      case 'school_claim':
        return AppColors.success500;
      default:
        return AppColors.neutral500;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning500;
      case 'approved':
        return AppColors.success500;
      case 'rejected':
        return AppColors.error500;
      default:
        return AppColors.neutral500;
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  Widget _buildSchoolsTab() {
    return SingleChildScrollView(
      padding: AppSpacing.all(AppSpacing.spacing4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(title: 'School Management'),
          const SizedBox(height: AppSpacing.spacing4),
          AppCard(
            variant: CardVariant.elevated,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'School Claims',
                  style: AppTypography.titleL(),
                ),
                const SizedBox(height: AppSpacing.spacing2),
                Text(
                  'Manage school claim requests and profile updates',
                  style: AppTypography.bodyM(color: AppColors.neutral500),
                ),
                const SizedBox(height: AppSpacing.spacing4),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'View Claims',
                        variant: ButtonVariant.primary,
                        onPressed: () {
                          context.go('/admin/claims');
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.spacing4),
                    Expanded(
                      child: AppButton(
                        label: 'Create School',
                        variant: ButtonVariant.secondary,
                        onPressed: () {
                          context.go('/admin/schools/create');
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.spacing4),
                AppCard(
                  variant: CardVariant.elevated,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'People Management',
                        style: AppTypography.titleL(),
                      ),
                      const SizedBox(height: AppSpacing.spacing2),
                      Text(
                        'Create and manage people profiles',
                        style: AppTypography.bodyM(color: AppColors.neutral500),
                      ),
                      const SizedBox(height: AppSpacing.spacing4),
                      AppButton(
                        label: 'Create Person',
                        variant: ButtonVariant.primary,
                        onPressed: () {
                          context.go('/admin/people/create');
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load analytics on tab selection
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<AdminBloc>(
          context,
          (bloc) => bloc.add(const LoadAnalyticsEvent()),
        );
      }
    });

    return BlocBuilder<AdminBloc, AdminState>(
      builder: (context, state) {
        if (state is AnalyticsLoaded) {
          final analytics = state.analytics;
          return RefreshIndicator(
            onRefresh: () async {
              context.read<AdminBloc>().add(const LoadAnalyticsEvent());
            },
            child: SingleChildScrollView(
              padding: AppSpacing.allDirectional(AppSpacing.space_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Platform Analytics'),
                  const SizedBox(height: AppSpacing.spacing4),

                  // Statistics Cards
                  _buildAnalyticsStats(analytics),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Subscription Trends Chart
                  const SectionHeader(title: 'Subscription Trends'),
                  const SizedBox(height: AppSpacing.spacing4),
                  _buildSubscriptionTrendsChart(analytics),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Review Volumes Chart
                  const SectionHeader(title: 'Review Volumes'),
                  const SizedBox(height: AppSpacing.spacing4),
                  _buildReviewVolumesChart(analytics),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Reports Section
                  AppCard(
                    variant: CardVariant.elevated,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reports',
                          style: AppTypography.titleL(),
                        ),
                        const SizedBox(height: AppSpacing.spacing2),
                        Text(
                          'Generate and view platform reports',
                          style:
                              AppTypography.bodyM(color: AppColors.neutral500),
                        ),
                        const SizedBox(height: AppSpacing.spacing4),
                        AppButton(
                          label: 'View Reports',
                          variant: ButtonVariant.primary,
                          onPressed: () {
                            context.go('/admin/reports');
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: AppSpacing.all(AppSpacing.spacing4),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(title: 'Analytics'),
              SizedBox(height: AppSpacing.spacing4),
              Center(child: AppLoader()),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnalyticsStats(Analytics analytics) {
    final subscriptionTrends = analytics.subscriptionTrends;
    final reviewVolumes = analytics.reviewVolumes;

    final totalSubscriptions = subscriptionTrends['total'] as int? ?? 0;
    final activeSubscriptions = subscriptionTrends['active'] as int? ?? 0;
    final totalReviews = reviewVolumes['total'] as int? ?? 0;
    final pendingReviews = reviewVolumes['pending'] as int? ?? 0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Subscriptions',
                totalSubscriptions.toString(),
                Icons.subscriptions,
                AppColors.primary500,
              ),
            ),
            const SizedBox(width: AppSpacing.spacing4),
            Expanded(
              child: _buildStatCard(
                'Active Subscriptions',
                activeSubscriptions.toString(),
                Icons.check_circle,
                AppColors.success500,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.spacing4),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Reviews',
                totalReviews.toString(),
                Icons.rate_review,
                AppColors.info500,
              ),
            ),
            const SizedBox(width: AppSpacing.spacing4),
            Expanded(
              child: _buildStatCard(
                'Pending Reviews',
                pendingReviews.toString(),
                Icons.pending,
                AppColors.warning500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSubscriptionTrendsChart(Analytics analytics) {
    final trends = analytics.subscriptionTrends;
    final monthlyData = trends['monthly'] as List<dynamic>? ?? [];

    if (monthlyData.isEmpty) {
      return _buildEmptyChart('No subscription data available');
    }

    final maxValue = monthlyData
        .map((d) => (d as Map<String, dynamic>)['count'] as int? ?? 0)
        .reduce((a, b) => a > b ? a : b);
    final maxY = maxValue > 0 ? (maxValue * 1.2).ceil() : 10;

    return Container(
      height: 250,
      padding: AppSpacing.allDirectional(AppSpacing.space_16),
      decoration: BoxDecoration(
        color: AppColors.neutral0,
        borderRadius: AppRadius.all(AppRadius.radius_8),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY > 0 ? maxY / 5 : 1,
            getDrawingHorizontalLine: (value) {
              return const FlLine(
                color: AppColors.neutral200,
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 &&
                      value.toInt() < monthlyData.length) {
                    final data =
                        monthlyData[value.toInt()] as Map<String, dynamic>;
                    final period = data['period'] as String? ?? '';
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        period.length > 7 ? period.substring(0, 7) : period,
                        style: AppTypography.caption(),
                      ),
                    );
                  }
                  return const Text('');
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: AppTypography.caption(),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: const Border(
              bottom: BorderSide(color: AppColors.neutral200),
              left: BorderSide(color: AppColors.neutral200),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: monthlyData.asMap().entries.map((entry) {
                final data = entry.value as Map<String, dynamic>;
                final count = data['count'] as int? ?? 0;
                return FlSpot(entry.key.toDouble(), count.toDouble());
              }).toList(),
              isCurved: true,
              color: AppColors.primary500,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary50,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewVolumesChart(Analytics analytics) {
    final volumes = analytics.reviewVolumes;
    final dailyData = volumes['daily'] as List<dynamic>? ?? [];

    if (dailyData.isEmpty) {
      return _buildEmptyChart('No review data available');
    }

    final maxValue = dailyData
        .map((d) => (d as Map<String, dynamic>)['count'] as int? ?? 0)
        .reduce((a, b) => a > b ? a : b);
    final maxY = maxValue > 0 ? (maxValue * 1.2).ceil() : 10;

    return Container(
      height: 250,
      padding: AppSpacing.allDirectional(AppSpacing.space_16),
      decoration: BoxDecoration(
        color: AppColors.neutral0,
        borderRadius: AppRadius.all(AppRadius.radius_8),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY.toDouble(),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              tooltipRoundedRadius: 8,
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < dailyData.length) {
                    final data =
                        dailyData[value.toInt()] as Map<String, dynamic>;
                    final period = data['period'] as String? ?? '';
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        period.length > 5 ? period.substring(0, 5) : period,
                        style: AppTypography.caption(),
                      ),
                    );
                  }
                  return const Text('');
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: AppTypography.caption(),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: const Border(
              bottom: BorderSide(color: AppColors.neutral200),
              left: BorderSide(color: AppColors.neutral200),
            ),
          ),
          barGroups: dailyData.asMap().entries.map((entry) {
            final data = entry.value as Map<String, dynamic>;
            final count = data['count'] as int? ?? 0;
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: count.toDouble(),
                  color: AppColors.info500,
                  width: 12,
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppRadius.radius_4)),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildEmptyChart(String message) {
    return Container(
      height: 200,
      padding: AppSpacing.allDirectional(AppSpacing.space_16),
      decoration: BoxDecoration(
        color: AppColors.neutral0,
        borderRadius: AppRadius.all(AppRadius.radius_8),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: Center(
        child: Text(
          message,
          style: AppTypography.bodyM(color: AppColors.neutral500),
        ),
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
