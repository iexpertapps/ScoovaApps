import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../components/badges/app_badge.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/loaders/app_skeleton.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/subscription_bloc.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load plans on init
    // Note: StatelessWidget doesn't have mounted, but safeWithBloc handles context validation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ContextHelper.safeWithBloc<SubscriptionBloc>(
        context,
        (bloc) => bloc.add(const LoadPlansEvent()),
      );
    });

    return Scaffold(
      appBar: const AppAppBar(
        title: 'Subscription',
        // Fix: Removed forceHideBackButton - auto-detection handles root routes
        // Subscription is a root route, so back button will be hidden automatically
      ),
      body: BlocBuilder<SubscriptionBloc, SubscriptionState>(
        builder: (context, state) {
          if (state is SubscriptionLoading) {
            return ListView(
              padding: AppSpacing.all(AppSpacing.spacing4),
              children: const [
                AppCardSkeleton(),
                SizedBox(height: AppSpacing.spacing4),
                AppCardSkeleton(),
              ],
            );
          } else if (state is SubscriptionError) {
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
                          .read<SubscriptionBloc>()
                          .add(const LoadPlansEvent());
                    },
                  ),
                ],
              ),
            );
          } else if (state is PlansLoaded) {
            if (state.plans.isEmpty) {
              return const AppEmptyState(
                title: 'No plans available',
                description: 'Subscription plans will appear here',
              );
            }

            return ListView.builder(
              padding: AppSpacing.all(AppSpacing.spacing4),
              itemCount: state.plans.length,
              itemBuilder: (context, index) {
                final plan = state.plans[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.spacing4),
                  child: AppCard(
                    variant: CardVariant.elevated,
                    onTap: () {
                      context.go('/subscription/${plan.id}/payment');
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              plan.name,
                              style: AppTypography.titleL(),
                            ),
                            if (plan.isPopular == true)
                              const AppBadge(
                                label: 'Popular',
                                variant: BadgeVariant.success,
                              ),
                          ],
                        ),
                        if (plan.features.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.spacing2),
                          Text(
                            plan.features.join(', '),
                            style: AppTypography.bodyM(
                                color: AppColors.neutral500),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.spacing4),
                        Row(
                          children: [
                            Text(
                              '\$${plan.price.toStringAsFixed(2)}',
                              style: AppTypography.displayXL(),
                            ),
                            const SizedBox(width: AppSpacing.spacing2),
                            Text(
                              '/${plan.billingCycle}',
                              style: AppTypography.bodyM(
                                  color: AppColors.neutral500),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.spacing4),
                        AppButton(
                          label: 'Subscribe',
                          variant: ButtonVariant.primary,
                          onPressed: () {
                            context.go('/subscription/${plan.id}/payment');
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else if (state is CurrentSubscriptionLoaded) {
            final subscription = state.subscription;
            if (subscription == null) {
              // No subscription, show plans
              context.read<SubscriptionBloc>().add(const LoadPlansEvent());
              return const Center(child: AppLoader());
            }
            return SingleChildScrollView(
              padding: AppSpacing.all(AppSpacing.spacing4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCard(
                    variant: CardVariant.elevated,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Current Subscription',
                              style: AppTypography.titleL(),
                            ),
                            const AppBadge(
                              label: 'Active',
                              variant: BadgeVariant.success,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.spacing4),
                        Text(
                          subscription.planName,
                          style: AppTypography.bodyM(),
                        ),
                        const SizedBox(height: AppSpacing.spacing2),
                        Text(
                          'Billing: ${subscription.billingCycleDisplay}',
                          style: AppTypography.caption(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  AppButton(
                    label: 'Manage Subscription',
                    variant: ButtonVariant.secondary,
                    onPressed: () {
                      // Navigate to subscription management
                    },
                  ),
                ],
              ),
            );
          } else if (state is SubscriptionSubscribed) {
            // Navigate to success screen
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.go('/subscription/success');
            });
            return const Center(child: AppLoader());
          }

          return AppEmptyState(
            title: 'No subscription plans',
            description: 'Subscription plans will appear here',
            ctaLabel: 'Load Plans',
            onCta: () {
              context.read<SubscriptionBloc>().add(const LoadPlansEvent());
            },
          );
        },
      ),
    );
  }
}
