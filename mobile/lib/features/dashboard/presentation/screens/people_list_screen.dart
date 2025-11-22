import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/icon_button.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/cards/people_card.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../bloc/dashboard_bloc.dart';

class PeopleListScreen extends StatelessWidget {
  const PeopleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'People',
        // Back button will auto-detect: shows when navigated from dashboard
        actions: [
          AppIconButton(
            icon: Icons.refresh,
            onPressed: () {
              context.read<DashboardBloc>().add(const LoadDashboardEvent());
            },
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
          } else if (state is DashboardLoaded) {
            final people = [
              ...state.data.featuredPeople,
              ...state.data.recentPeople
            ];
            if (people.isEmpty) {
              return AppEmptyState(
                title: 'No people found',
                description: 'Try refreshing to load people',
                ctaLabel: 'Refresh',
                onCta: () {
                  context
                      .read<DashboardBloc>()
                      .add(const RefreshDashboardEvent());
                },
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                context
                    .read<DashboardBloc>()
                    .add(const RefreshDashboardEvent());
              },
              child: ListView.builder(
                padding: AppSpacing.allDirectional(AppSpacing.space_16),
                itemCount: people.length,
                itemBuilder: (context, index) {
                  final person = people[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.spacing4),
                    child: PeopleCard(
                      name: person.name,
                      role: person.title,
                      imageUrl: person.imageUrl,
                      onTap: () => context.push('/people/${person.id}'),
                    ),
                  );
                },
              ),
            );
          }
          return AppEmptyState(
            title: 'No people found',
            description: 'Pull to refresh',
            ctaLabel: 'Load People',
            onCta: () {
              context.read<DashboardBloc>().add(const LoadDashboardEvent());
            },
          );
        },
      ),
    );
  }
}
