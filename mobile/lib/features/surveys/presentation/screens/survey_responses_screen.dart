import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/survey_bloc.dart';
import '../../domain/entities/survey.dart';

class SurveyResponsesScreen extends StatefulWidget {
  final String surveyId;
  final String? surveyTitle;

  const SurveyResponsesScreen({
    super.key,
    required this.surveyId,
    this.surveyTitle,
  });

  @override
  State<SurveyResponsesScreen> createState() => _SurveyResponsesScreenState();
}

class _SurveyResponsesScreenState extends State<SurveyResponsesScreen> {
  @override
  void initState() {
    super.initState();
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<SurveyBloc>(
          context,
          (bloc) => bloc.add(LoadSurveyResponsesEvent(widget.surveyId)),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: widget.surveyTitle ?? 'Survey Responses',
      ),
      body: BlocBuilder<SurveyBloc, SurveyState>(
        builder: (context, state) {
          if (state is SurveyLoading) {
            return const Center(child: AppLoader());
          } else if (state is SurveyError) {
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
                      context.read<SurveyBloc>().add(
                            LoadSurveyResponsesEvent(widget.surveyId),
                          );
                    },
                  ),
                ],
              ),
            );
          } else if (state is SurveyResponsesLoaded) {
            final responses = state.responses;

            if (responses.isEmpty) {
              return const AppEmptyState(
                title: 'No Responses',
                description:
                    'No responses have been submitted for this survey yet.',
                illustration: Icon(
                  Icons.assignment_outlined,
                  size: 64,
                  color: AppColors.neutral500,
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<SurveyBloc>().add(
                      LoadSurveyResponsesEvent(widget.surveyId),
                    );
              },
              child: SingleChildScrollView(
                padding: AppSpacing.allDirectional(AppSpacing.space_16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Summary Stats
                    _buildSummaryStats(responses),
                    const SizedBox(height: AppSpacing.spacing6),

                    // Responses List
                    const SectionHeader(title: 'All Responses'),
                    const SizedBox(height: AppSpacing.spacing4),
                    ...responses.asMap().entries.map((entry) {
                      final index = entry.key;
                      final response = entry.value;
                      return Padding(
                        padding:
                            const EdgeInsets.only(bottom: AppSpacing.spacing4),
                        child: _buildResponseCard(response, index + 1),
                      );
                    }),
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

  Widget _buildSummaryStats(List<SurveyResponse> responses) {
    final totalResponses = responses.length;
    final responsesWithEmail = responses.where((r) => r.email != null).length;
    final anonymousResponses = totalResponses - responsesWithEmail;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: AppSpacing.spacing4,
      mainAxisSpacing: AppSpacing.spacing4,
      childAspectRatio: 1.2,
      children: [
        _buildStatCard(
          title: 'Total',
          value: totalResponses.toString(),
          icon: Icons.assignment,
          color: AppColors.primary500,
        ),
        _buildStatCard(
          title: 'With Email',
          value: responsesWithEmail.toString(),
          icon: Icons.email,
          color: AppColors.info500,
        ),
        _buildStatCard(
          title: 'Anonymous',
          value: anonymousResponses.toString(),
          icon: Icons.person_off,
          color: AppColors.neutral500,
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
          Icon(icon, size: 28, color: color),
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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildResponseCard(SurveyResponse response, int index) {
    return AppCard(
      variant: CardVariant.elevated,
      child: ExpansionTile(
        title: Text(
          'Response #$index',
          style: AppTypography.bodyM(
            fontWeight: AppTypography.semiBold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.spacing2),
            if (response.email != null)
              Text(
                'Email: ${response.email}',
                style: AppTypography.caption(),
              ),
            Text(
              'Submitted: ${_formatDate(response.submittedAt)}',
              style: AppTypography.caption(),
            ),
          ],
        ),
        children: [
          Padding(
            padding: AppSpacing.allDirectional(AppSpacing.space_16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: response.responses.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.spacing3),
                  child: _buildResponseItem(entry.key, entry.value),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponseItem(String questionId, dynamic answer) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Question ID: $questionId',
          style: AppTypography.bodyM(
            fontWeight: AppTypography.semiBold,
            color: AppColors.neutral800,
          ),
        ),
        const SizedBox(height: AppSpacing.spacing1),
        _buildAnswerWidget(answer),
      ],
    );
  }

  Widget _buildAnswerWidget(dynamic answer) {
    if (answer is String) {
      return Container(
        padding: AppSpacing.allDirectional(AppSpacing.space_12),
        decoration: BoxDecoration(
          color: AppColors.neutral100,
          borderRadius: AppRadius.all(AppRadius.radius_4),
        ),
        child: Text(
          answer,
          style: AppTypography.bodyM(),
        ),
      );
    } else if (answer is num) {
      return Container(
        padding: AppSpacing.allDirectional(AppSpacing.space_12),
        decoration: BoxDecoration(
          color: AppColors.neutral100,
          borderRadius: AppRadius.all(AppRadius.radius_4),
        ),
        child: Text(
          answer.toString(),
          style: AppTypography.bodyM(),
        ),
      );
    } else if (answer is bool) {
      return Container(
        padding: AppSpacing.allDirectional(AppSpacing.space_12),
        decoration: BoxDecoration(
          color: answer ? AppColors.primary100 : AppColors.neutral100,
          borderRadius: AppRadius.all(AppRadius.radius_4),
        ),
        child: Row(
          children: [
            Icon(
              answer ? Icons.check_circle : Icons.cancel,
              color: answer ? AppColors.success500 : AppColors.error500,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.spacing2),
            Text(
              answer ? 'Yes' : 'No',
              style: AppTypography.bodyM(
                color: answer ? AppColors.success500 : AppColors.error500,
              ),
            ),
          ],
        ),
      );
    } else if (answer is List) {
      return Container(
        padding: AppSpacing.allDirectional(AppSpacing.space_12),
        decoration: BoxDecoration(
          color: AppColors.neutral100,
          borderRadius: AppRadius.all(AppRadius.radius_4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: answer.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.spacing1),
              child: Text(
                '• ${item.toString()}',
                style: AppTypography.bodyM(),
              ),
            );
          }).toList(),
        ),
      );
    } else {
      return Container(
        padding: AppSpacing.allDirectional(AppSpacing.space_12),
        decoration: BoxDecoration(
          color: AppColors.neutral100,
          borderRadius: AppRadius.all(AppRadius.radius_4),
        ),
        child: Text(
          answer.toString(),
          style: AppTypography.bodyM(),
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM d, yyyy').format(date);
    }
  }
}
