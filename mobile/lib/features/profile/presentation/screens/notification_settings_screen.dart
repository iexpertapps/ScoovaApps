import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../components/navigation/app_app_bar.dart';
import '../../../../components/cards/app_card.dart';
import '../../../../components/typography/section_header.dart';
import '../../../../components/loaders/app_loader.dart';
import '../../../../theme/spacing.dart';
import '../../../../theme/typography.dart';
import '../../../../theme/colors.dart';
import '../../../../core/utils/context_helper.dart';
import '../bloc/profile_bloc.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/notification_preferences.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _reviewNotifications = true;
  bool _surveyNotifications = false;
  bool _subscriptionNotifications = true;

  @override
  void initState() {
    super.initState();
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load notification preferences on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<ProfileBloc>(
          context,
          (bloc) => bloc.add(LoadNotificationPreferencesEvent()),
        );
      }
    });
  }

  void _updatePreferences() {
    // Get current user ID from auth state
    final authState = context.read<AuthBloc>().state;
    String userId = '';
    String prefId = '';
    
    if (authState is AuthAuthenticated) {
      userId = authState.user.id;
    }
    
    // Get existing preferences ID if available
    final profileState = context.read<ProfileBloc>().state;
    if (profileState is NotificationPreferencesLoaded) {
      prefId = profileState.preferences.id;
    }
    
    final preferences = NotificationPreferences(
      id: prefId,
      userId: userId,
      pushEnabled: _pushNotifications,
      emailEnabled: _emailNotifications,
      newReviewsEnabled: _reviewNotifications,
      surveyInvitationsEnabled: _surveyNotifications,
      subscriptionUpdatesEnabled: _subscriptionNotifications,
    );
    
    context.read<ProfileBloc>().add(
          UpdateNotificationPreferencesEvent(preferences),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Notification Settings'),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is NotificationPreferencesUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Notification preferences updated')),
            );
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          // Load preferences into state
          if (state is NotificationPreferencesLoaded) {
            _pushNotifications = state.preferences.pushEnabled;
            _emailNotifications = state.preferences.emailEnabled;
            _reviewNotifications = state.preferences.newReviewsEnabled;
            _surveyNotifications = state.preferences.surveyInvitationsEnabled;
            _subscriptionNotifications = state.preferences.subscriptionUpdatesEnabled;
          }

          if (state is ProfileLoading) {
            return const Center(child: AppLoader());
          }

          return SingleChildScrollView(
            padding: AppSpacing.all(AppSpacing.spacing4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader(title: 'Notification Preferences'),
                const SizedBox(height: AppSpacing.spacing4),
                AppCard(
                  variant: CardVariant.elevated,
                  child: Column(
                    children: [
                      _buildSwitchItem(
                        title: 'Push Notifications',
                        subtitle: 'Receive push notifications on your device',
                        value: _pushNotifications,
                        onChanged: (value) {
                          setState(() {
                            _pushNotifications = value;
                          });
                          _updatePreferences();
                        },
                      ),
                      const Divider(height: AppSpacing.spacing6),
                      _buildSwitchItem(
                        title: 'Email Notifications',
                        subtitle: 'Receive notifications via email',
                        value: _emailNotifications,
                        onChanged: (value) {
                          setState(() {
                            _emailNotifications = value;
                          });
                          _updatePreferences();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.spacing6),
                const SectionHeader(title: 'Notification Types'),
                const SizedBox(height: AppSpacing.spacing4),
                AppCard(
                  variant: CardVariant.elevated,
                  child: Column(
                    children: [
                      _buildSwitchItem(
                        title: 'Review Notifications',
                        subtitle: 'Get notified about new reviews',
                        value: _reviewNotifications,
                        onChanged: (value) {
                          setState(() {
                            _reviewNotifications = value;
                          });
                          _updatePreferences();
                        },
                      ),
                      const Divider(height: AppSpacing.spacing6),
                      _buildSwitchItem(
                        title: 'Survey Notifications',
                        subtitle: 'Get notified about surveys',
                        value: _surveyNotifications,
                        onChanged: (value) {
                          setState(() {
                            _surveyNotifications = value;
                          });
                          _updatePreferences();
                        },
                      ),
                      const Divider(height: AppSpacing.spacing6),
                      _buildSwitchItem(
                        title: 'Subscription Notifications',
                        subtitle: 'Get notified about subscription updates',
                        value: _subscriptionNotifications,
                        onChanged: (value) {
                          setState(() {
                            _subscriptionNotifications = value;
                          });
                          _updatePreferences();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSwitchItem({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyM(),
              ),
              const SizedBox(height: AppSpacing.spacing1),
              Text(
                subtitle,
                style: AppTypography.caption(),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.primary500,
        ),
      ],
    );
  }
}

