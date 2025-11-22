import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/cards/people_card.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/people_bloc.dart';

class PeopleProfileScreen extends StatelessWidget {
  final String personId;
  
  const PeopleProfileScreen({super.key, required this.personId});

  @override
  Widget build(BuildContext context) {
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load people profile on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ContextHelper.safeWithBloc<PeopleBloc>(
        context,
        (bloc) => bloc.add(LoadPersonProfileEvent(personId)),
      );
    });

    return Scaffold(
      appBar: const AppAppBar(title: 'Person Profile'),
      body: BlocBuilder<PeopleBloc, PeopleState>(
        builder: (context, state) {
          if (state is PeopleLoading) {
            return const Center(child: AppLoader());
          } else if (state is PeopleError) {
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
                      context.read<PeopleBloc>().add(LoadPersonProfileEvent(personId));
                    },
                  ),
                ],
              ),
            );
          } else if (state is PersonLoaded) {
            final person = state.person;
            return SingleChildScrollView(
              padding: AppSpacing.allDirectional(AppSpacing.space_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PeopleCard(
                    name: person.name,
                    role: person.title,
                    imageUrl: person.imageUrl,
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  if (person.averageRating != null) ...[
                    const SectionHeader(title: 'Rating'),
                    const SizedBox(height: AppSpacing.spacing4),
                    Row(
                      children: [
                        ...List.generate(5, (index) {
                          return Icon(
                            index < person.averageRating!.round()
                                ? Icons.star
                                : Icons.star_border,
                            size: 24,
                            color: AppColors.warning500,
                          );
                        }),
                        const SizedBox(width: AppSpacing.spacing2),
                        Text(
                          person.averageRating!.toStringAsFixed(1),
                          style: AppTypography.titleL(),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                  ],
                  const SectionHeader(
                    title: 'Actions',
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'View Reviews',
                    variant: ButtonVariant.primary,
                    onPressed: () {
                      context.push('/people/$personId/reviews');
                    },
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'Write Review',
                    variant: ButtonVariant.secondary,
                    onPressed: () {
                      // Navigate to review submission for person
                      // Note: People reviews can only use short form (per .cursorrules)
                      context.push('/people/$personId/review');
                    },
                  ),
                ],
              ),
            );
          }
          return const Center(child: AppLoader());
        },
      ),
    );
  }
}

