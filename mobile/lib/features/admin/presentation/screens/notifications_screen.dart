import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../notifications/presentation/bloc/notifications_bloc.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Notifications'),
      body: BlocBuilder<NotificationsBloc, NotificationsState>(
        builder: (context, state) {
          if (state is NotificationsLoading) {
            return const Center(child: AppLoader());
          } else if (state is NotificationsError) {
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
                ],
              ),
            );
          } else if (state is NotificationsLoaded) {
            if (state.notifications.isEmpty) {
              return const AppEmptyState(
                title: 'No notifications',
                description: 'You\'re all caught up!',
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                // Reload notifications
              },
              child: ListView.builder(
                padding: AppSpacing.all(AppSpacing.spacing4),
                itemCount: state.notifications.length,
                itemBuilder: (context, index) {
                  final notification = state.notifications[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.spacing4),
                    child: AppCard(
                      variant: CardVariant.elevated,
                      onTap: () {
                        // Handle notification tap
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notification.title,
                            style: AppTypography.titleL(),
                          ),
                          const SizedBox(height: AppSpacing.spacing2),
                          Text(
                            notification.message,
                            style: AppTypography.bodyM(),
                          ),
                          const SizedBox(height: AppSpacing.spacing2),
                          Text(
                            _formatDate(notification.createdAt),
                            style: AppTypography.caption(),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }

          return const AppEmptyState(
            title: 'No notifications',
            description: 'Notifications will appear here',
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

