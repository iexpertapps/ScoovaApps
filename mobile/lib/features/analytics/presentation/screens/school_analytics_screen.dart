import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/analytics_bloc.dart';
import '../../domain/entities/school_analytics.dart';

class SchoolAnalyticsScreen extends StatefulWidget {
  final String schoolId;

  const SchoolAnalyticsScreen({super.key, required this.schoolId});

  @override
  State<SchoolAnalyticsScreen> createState() => _SchoolAnalyticsScreenState();
}

class _SchoolAnalyticsScreenState extends State<SchoolAnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<AnalyticsBloc>(
          context,
          (bloc) => bloc.add(LoadSchoolAnalyticsEvent(widget.schoolId)),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Analytics'),
      body: BlocBuilder<AnalyticsBloc, AnalyticsState>(
        builder: (context, state) {
          if (state is AnalyticsLoading) {
            return const Center(child: AppLoader());
          } else if (state is AnalyticsError) {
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
                      context.read<AnalyticsBloc>().add(
                            LoadSchoolAnalyticsEvent(widget.schoolId),
                          );
                    },
                  ),
                ],
              ),
            );
          } else if (state is AnalyticsLoaded) {
            final analytics = state.analytics;

            return RefreshIndicator(
              onRefresh: () async {
                context.read<AnalyticsBloc>().add(
                      LoadSchoolAnalyticsEvent(widget.schoolId),
                    );
              },
              child: SingleChildScrollView(
                padding: AppSpacing.allDirectional(AppSpacing.space_16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Overview Stats
                    _buildOverviewStats(analytics),
                    const SizedBox(height: AppSpacing.spacing6),

                    // Review Trends Chart
                    const SectionHeader(title: 'Review Trends'),
                    const SizedBox(height: AppSpacing.spacing4),
                    _buildReviewTrendsChart(analytics),
                    const SizedBox(height: AppSpacing.spacing6),

                    // Rating Distribution
                    const SectionHeader(title: 'Rating Distribution'),
                    const SizedBox(height: AppSpacing.spacing4),
                    _buildRatingDistributionChart(analytics),
                    const SizedBox(height: AppSpacing.spacing6),

                    // Status Breakdown
                    const SectionHeader(title: 'Review Status'),
                    const SizedBox(height: AppSpacing.spacing4),
                    _buildStatusBreakdown(analytics),
                    const SizedBox(height: AppSpacing.spacing6),

                    // Engagement Metrics
                    const SectionHeader(title: 'Engagement'),
                    const SizedBox(height: AppSpacing.spacing4),
                    _buildEngagementMetrics(analytics),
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

  Widget _buildOverviewStats(SchoolAnalytics analytics) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: AppSpacing.spacing4,
      mainAxisSpacing: AppSpacing.spacing4,
      childAspectRatio: 1.3,
      children: [
        _buildStatCard(
          title: 'Total Reviews',
          value: analytics.totalReviews.toString(),
          icon: Icons.rate_review,
          color: AppColors.primary500,
        ),
        _buildStatCard(
          title: 'Followers',
          value: analytics.totalFollowers.toString(),
          icon: Icons.people,
          color: AppColors.info500,
        ),
        _buildStatCard(
          title: 'Avg Rating',
          value: analytics.averageRating != null
              ? analytics.averageRating!.toStringAsFixed(1)
              : 'N/A',
          icon: Icons.star,
          color: AppColors.warning500,
        ),
        _buildStatCard(
          title: 'Growth',
          value: '${analytics.reviewGrowth.toStringAsFixed(1)}%',
          icon: analytics.reviewGrowth >= 0
              ? Icons.trending_up
              : Icons.trending_down,
          color: analytics.reviewGrowth >= 0
              ? AppColors.success500
              : AppColors.error500,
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
    return Container(
      padding: AppSpacing.allDirectional(AppSpacing.space_16),
      decoration: BoxDecoration(
        color: AppColors.neutral0,
                  borderRadius: AppRadius.all(AppRadius.radius_8),
        border: Border.all(color: AppColors.neutral200),
      ),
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

  Widget _buildReviewTrendsChart(SchoolAnalytics analytics) {
    if (analytics.reviewTrends.isEmpty) {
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
            'No review data available',
            style: AppTypography.bodyM(color: AppColors.neutral500),
          ),
        ),
      );
    }

    final maxCount = analytics.reviewTrends
        .map((t) => t.count)
        .reduce((a, b) => a > b ? a : b);
    final maxY = maxCount > 0 ? (maxCount * 1.2).ceil() : 10;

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
                      value.toInt() < analytics.reviewTrends.length) {
                    final trend = analytics.reviewTrends[value.toInt()];
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        trend.period.split(' ')[0],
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
            border: Border.all(color: AppColors.neutral200),
          ),
          minX: 0,
          maxX: (analytics.reviewTrends.length - 1).toDouble(),
          minY: 0,
          maxY: maxY.toDouble(),
          lineBarsData: [
            LineChartBarData(
              spots: analytics.reviewTrends.asMap().entries.map((entry) {
                return FlSpot(
                    entry.key.toDouble(), entry.value.count.toDouble());
              }).toList(),
              isCurved: true,
              color: AppColors.primary500,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary500.withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingDistributionChart(SchoolAnalytics analytics) {
    if (analytics.ratingDistribution.isEmpty) {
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
            'No rating data available',
            style: AppTypography.bodyM(color: AppColors.neutral500),
          ),
        ),
      );
    }

    final maxCount = analytics.ratingDistribution
        .map((r) => r.count)
        .reduce((a, b) => a > b ? a : b);
    final maxY = maxCount > 0 ? (maxCount * 1.2).ceil() : 10;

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
                  if (value.toInt() >= 1 && value.toInt() <= 5) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ...List.generate(
                              value.toInt(),
                              (_) => const Icon(
                                    Icons.star,
                                    size: 12,
                                    color: AppColors.warning500,
                                  )),
                        ],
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
            border: Border.all(color: AppColors.neutral200),
          ),
          barGroups: analytics.ratingDistribution.map((dist) {
            return BarChartGroupData(
              x: dist.rating,
              barRods: [
                BarChartRodData(
                  toY: dist.count.toDouble(),
                  color: _getRatingColor(dist.rating),
                  width: 20,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Color _getRatingColor(int rating) {
    switch (rating) {
      case 5:
        return AppColors.success500;
      case 4:
        return AppColors.primary500;
      case 3:
        return AppColors.warning500;
      case 2:
        return AppColors.warning500;
      case 1:
        return AppColors.error500;
      default:
        return AppColors.neutral500;
    }
  }

  Widget _buildStatusBreakdown(SchoolAnalytics analytics) {
    final breakdown = analytics.statusBreakdown;
    final total = breakdown.total;

    if (total == 0) {
      return Container(
        padding: AppSpacing.allDirectional(AppSpacing.space_16),
        decoration: BoxDecoration(
          color: AppColors.neutral0,
                  borderRadius: AppRadius.all(AppRadius.radius_8),
          border: Border.all(color: AppColors.neutral200),
        ),
        child: Center(
          child: Text(
            'No review status data',
            style: AppTypography.bodyM(color: AppColors.neutral500),
          ),
        ),
      );
    }

    return Container(
      height: 250,
      padding: AppSpacing.allDirectional(AppSpacing.space_16),
      decoration: BoxDecoration(
        color: AppColors.neutral0,
                  borderRadius: AppRadius.all(AppRadius.radius_8),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 60,
          sections: [
            PieChartSectionData(
              value: breakdown.approved.toDouble(),
              title:
                  '${((breakdown.approved / total) * 100).toStringAsFixed(0)}%',
              color: AppColors.success500,
              radius: 50,
            ),
            PieChartSectionData(
              value: breakdown.pending.toDouble(),
              title:
                  '${((breakdown.pending / total) * 100).toStringAsFixed(0)}%',
              color: AppColors.warning500,
              radius: 50,
            ),
            PieChartSectionData(
              value: breakdown.rejected.toDouble(),
              title:
                  '${((breakdown.rejected / total) * 100).toStringAsFixed(0)}%',
              color: AppColors.error500,
              radius: 50,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEngagementMetrics(SchoolAnalytics analytics) {
    final engagement = analytics.engagement;

    return Column(
      children: [
        _buildEngagementCard('Total Views', engagement.totalViews.toString()),
        const SizedBox(height: AppSpacing.spacing2),
        _buildEngagementCard(
            'Profile Views', engagement.profileViews.toString()),
        const SizedBox(height: AppSpacing.spacing2),
        _buildEngagementCard('Review Views', engagement.reviewViews.toString()),
        const SizedBox(height: AppSpacing.spacing2),
        _buildEngagementCard(
          'Engagement Rate',
          '${engagement.engagementRate.toStringAsFixed(1)}%',
        ),
      ],
    );
  }

  Widget _buildEngagementCard(String label, String value) {
    return Container(
      padding: AppSpacing.allDirectional(AppSpacing.space_16),
      decoration: BoxDecoration(
        color: AppColors.neutral0,
                  borderRadius: AppRadius.all(AppRadius.radius_8),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodyM(),
          ),
          Text(
            value,
            style: AppTypography.bodyM(
              fontWeight: AppTypography.semiBold,
              color: AppColors.primary600,
            ),
          ),
        ],
      ),
    );
  }
}
