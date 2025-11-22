import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/buttons/icon_button.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../components/loaders/app_skeleton.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/survey_bloc.dart';

class SurveyResultScreen extends StatelessWidget {
  final String surveyId;

  const SurveyResultScreen({
    super.key,
    required this.surveyId,
  });

  @override
  Widget build(BuildContext context) {
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load survey on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ContextHelper.safeWithBloc<SurveyBloc>(
        context,
        (bloc) => bloc.add(LoadSurveyEvent(surveyId)),
      );
    });

    return Scaffold(
      appBar: AppAppBar(
        title: 'Survey Results',
        actions: [
          AppIconButton(
            icon: Icons.share,
            onPressed: () {
              // Share survey results
            },
          ),
        ],
      ),
      body: BlocBuilder<SurveyBloc, SurveyState>(
        builder: (context, state) {
          if (state is SurveyLoading) {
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
                      context.read<SurveyBloc>().add(LoadSurveyEvent(surveyId));
                    },
                  ),
                ],
              ),
            );
          } else if (state is SurveyLoaded) {
            final survey = state.survey;
            
            return RefreshIndicator(
              onRefresh: () async {
                context.read<SurveyBloc>().add(LoadSurveyEvent(surveyId));
              },
              child: SingleChildScrollView(
                padding: AppSpacing.all(AppSpacing.spacing4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHeader(title: 'Survey Overview'),
                    const SizedBox(height: AppSpacing.spacing4),
                    AppCard(
                      variant: CardVariant.elevated,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            survey.title,
                            style: AppTypography.titleL(),
                          ),
                          if (survey.description != null) ...[
                            const SizedBox(height: AppSpacing.spacing2),
                            Text(
                              survey.description!,
                              style: AppTypography.bodyM(color: AppColors.neutral500),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.spacing4),
                          Row(
                            children: [
                              const Icon(
                                Icons.people,
                                size: 16,
                                color: AppColors.neutral500,
                              ),
                              const SizedBox(width: AppSpacing.spacing1),
                              Text(
                                '${survey.responsesCount} responses',
                                style: AppTypography.caption(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                    const SectionHeader(title: 'Results'),
                    const SizedBox(height: AppSpacing.spacing4),
                    Text(
                      'Results visualization will be implemented here',
                      style: AppTypography.bodyM(color: AppColors.neutral500),
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                    AppButton(
                      label: 'Export Results',
                      variant: ButtonVariant.secondary,
                      onPressed: () {
                        // Export results
                      },
                    ),
                  ],
                ),
              ),
            );
          }

          return AppEmptyState(
            title: 'No results found',
            description: 'Survey results will appear here',
            ctaLabel: 'Load Results',
            onCta: () {
              context.read<SurveyBloc>().add(LoadSurveyEvent(surveyId));
            },
          );
        },
      ),
    );
  }
}

