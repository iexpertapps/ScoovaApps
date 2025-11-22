import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/buttons/icon_button.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../components/loaders/app_skeleton.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../components/badges/app_badge.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/survey_bloc.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class SurveyManagementScreen extends StatefulWidget {
  const SurveyManagementScreen({super.key});

  @override
  State<SurveyManagementScreen> createState() => _SurveyManagementScreenState();
}

class _SurveyManagementScreenState extends State<SurveyManagementScreen> {
  String? _schoolId;

  @override
  void initState() {
    super.initState();
    // Load surveys on init - need schoolId from auth
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSurveys();
    });
  }

  void _loadSurveys() {
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      // Try to get schoolId from user's subscription data
      // School admins should have schoolId in their subscription
      final user = authState.user;
      String? schoolId;

      if (user.subscription != null) {
        schoolId = user.subscription!['school_id'] as String?;
      }

      // If still no schoolId and user is school admin, we need to fetch from profile
      // For now, if schoolId is null, we'll show an error message
      if (schoolId != null && schoolId.isNotEmpty) {
        setState(() {
          _schoolId = schoolId;
        });
        ContextHelper.safeWithBloc<SurveyBloc>(
          context,
          (bloc) => bloc.add(LoadSurveysEvent(schoolId: schoolId!)),
        );
      } else if (user.isSchoolAdmin) {
        // School admin but no schoolId - show error
        setState(() {
          _schoolId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Surveys',
        // Fix: Removed forceHideBackButton - auto-detection handles root routes
        // Surveys is a root route, so back button will be hidden automatically
        actions: [
          AppIconButton(
            icon: Icons.add,
            onPressed: () {
              if (_schoolId != null) {
                context.go('/surveys/create', extra: {'schoolId': _schoolId});
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        'Unable to create survey: School ID not found. Please contact support.'),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: _schoolId == null
          ? Center(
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
                    'Unable to load surveys',
                    style: AppTypography.titleL(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing2),
                  Text(
                    'School ID not found. Please ensure you are logged in as a school administrator.',
                    style: AppTypography.bodyM(color: AppColors.neutral500),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  AppButton(
                    label: 'Retry',
                    variant: ButtonVariant.primary,
                    onPressed: _loadSurveys,
                  ),
                ],
              ),
            )
          : BlocBuilder<SurveyBloc, SurveyState>(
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
                          onPressed: _loadSurveys,
                        ),
                      ],
                    ),
                  );
                } else if (state is SurveysLoaded) {
                  if (state.surveys.isEmpty) {
                    return AppEmptyState(
                      title: 'No surveys yet',
                      description: 'Create your first survey to get started',
                      ctaLabel: 'Create Survey',
                      onCta: () {
                        if (_schoolId != null) {
                          context.go('/surveys/create',
                              extra: {'schoolId': _schoolId});
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Unable to create survey: School ID not found. Please contact support.'),
                            ),
                          );
                        }
                      },
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      if (_schoolId != null) {
                        context
                            .read<SurveyBloc>()
                            .add(LoadSurveysEvent(schoolId: _schoolId!));
                      }
                    },
                    child: ListView.builder(
                      padding: AppSpacing.all(AppSpacing.spacing4),
                      itemCount: state.surveys.length,
                      itemBuilder: (context, index) {
                        final survey = state.surveys[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                              bottom: AppSpacing.spacing4),
                          child: AppCard(
                            variant: CardVariant.elevated,
                            onTap: () {
                              // Navigate to survey invitation screen
                              context.go('/surveys/${survey.id}/invite');
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        survey.title,
                                        style: AppTypography.titleL(),
                                      ),
                                    ),
                                    if (survey.isActive)
                                      const AppBadge(
                                        label: 'Active',
                                        variant: BadgeVariant.success,
                                      )
                                    else
                                      const AppBadge(
                                        label: 'Inactive',
                                        variant: BadgeVariant.warning,
                                      ),
                                  ],
                                ),
                                if (survey.description != null) ...[
                                  const SizedBox(height: AppSpacing.spacing2),
                                  Text(
                                    survey.description!,
                                    style: AppTypography.bodyM(
                                        color: AppColors.neutral500),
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
                                    const SizedBox(width: AppSpacing.spacing4),
                                    const Icon(
                                      Icons.calendar_today,
                                      size: 16,
                                      color: AppColors.neutral500,
                                    ),
                                    const SizedBox(width: AppSpacing.spacing1),
                                    Text(
                                      'Created ${_formatDate(survey.createdAt)}',
                                      style: AppTypography.caption(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }

                return AppEmptyState(
                  title: 'No surveys found',
                  description: 'Create your first survey to get started',
                  ctaLabel: 'Create Survey',
                  onCta: () {
                    if (_schoolId != null) {
                      context.go('/surveys/create',
                          extra: {'schoolId': _schoolId});
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Unable to create survey: School ID not found. Please contact support.'),
                        ),
                      );
                    }
                  },
                );
              },
            ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'today';
    } else if (difference.inDays == 1) {
      return 'yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
