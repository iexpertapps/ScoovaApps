import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../components/navigation/app_app_bar.dart';
import '../../../../components/buttons/app_button.dart';
import '../../../../components/buttons/icon_button.dart';
import '../../../../components/cards/app_card.dart';
import '../../../../components/badges/app_badge.dart';
import '../../../../components/typography/section_header.dart';
import '../../../../theme/spacing.dart';
import '../../../../theme/typography.dart';
import '../../../../theme/colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Profile',
        // Fix: Removed forceHideBackButton - auto-detection handles root routes
        // Profile is a root route, so back button will be hidden automatically
        actions: [
          AppIconButton(
            icon: Icons.edit,
            onPressed: () {
              context.go('/profile/edit');
            },
          ),
        ],
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthAuthenticated) {
            final user = state.user;
            return SingleChildScrollView(
              padding: AppSpacing.all(AppSpacing.spacing4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Account Information'),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppCard(
                    variant: CardVariant.elevated,
                    child: Column(
                      children: [
                        _buildProfileItem(
                          icon: Icons.email,
                          label: 'Email',
                          value: user.email,
                        ),
                        const Divider(height: AppSpacing.spacing6),
                        _buildProfileItem(
                          icon: Icons.person,
                          label: 'Name',
                          value: user.fullName ??
                              '${user.firstName} ${user.lastName}',
                        ),
                        const Divider(height: AppSpacing.spacing6),
                        _buildProfileItem(
                          icon: Icons.verified_user,
                          label: 'Role',
                          value: user.role,
                        ),
                        const Divider(height: AppSpacing.spacing6),
                        _buildProfileItem(
                          icon: Icons.card_membership,
                          label: 'Subscription',
                          value: user.subscriptionStatus,
                          badge: AppBadge(
                            label: user.subscriptionStatus,
                            variant: BadgeVariant.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  const SectionHeader(title: 'Settings'),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'Edit Profile',
                    variant: ButtonVariant.secondary,
                    onPressed: () {
                      context.go('/profile/edit');
                    },
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'Settings',
                    variant: ButtonVariant.secondary,
                    onPressed: () {
                      context.go('/profile/settings');
                    },
                  ),
                  const SizedBox(height: AppSpacing.spacing8),
                  AppButton(
                    label: 'Logout',
                    variant: ButtonVariant.primary,
                    onPressed: () {
                      context.read<AuthBloc>().add(LogoutEvent());
                    },
                  ),
                ],
              ),
            );
          }
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.person_off,
                  size: 48,
                  color: AppColors.neutral500,
                ),
                const SizedBox(height: AppSpacing.spacing4),
                Text(
                  'Not authenticated',
                  style: AppTypography.bodyM(),
                ),
                const SizedBox(height: AppSpacing.spacing6),
                AppButton(
                  label: 'Login',
                  variant: ButtonVariant.primary,
                  onPressed: () {
                    context.go('/login');
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileItem({
    required IconData icon,
    required String label,
    required String value,
    Widget? badge,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.neutral500),
        const SizedBox(width: AppSpacing.spacing4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.caption(),
              ),
              const SizedBox(height: AppSpacing.spacing1),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: AppTypography.bodyM(),
                    ),
                  ),
                  if (badge != null) badge,
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
